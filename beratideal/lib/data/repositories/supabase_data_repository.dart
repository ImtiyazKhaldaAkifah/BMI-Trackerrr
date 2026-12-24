import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/user_profile.dart';
import '../models/weight_entry.dart';
import 'profile_repository.dart';
import 'weight_repository.dart';

class SupabaseDataRepository {
  SupabaseDataRepository({
    required SupabaseClient client,
    required String userId,
  }) : _client = client,
       _userId = userId;

  final SupabaseClient _client;
  final String _userId;

  Future<void> synchronize({
    required ProfileRepository profiles,
    required WeightRepository weights,
  }) async {
    final remoteProfile = await _client
        .from('profiles')
        .select()
        .eq('user_id', _userId)
        .maybeSingle();

    if (remoteProfile != null) {
      await profiles.save(_profileFromRow(remoteProfile));
    } else {
      final localProfile = profiles.get();
      if (localProfile != null) await saveProfile(localProfile);
    }

    final remoteRows = await _client
        .from('weight_entries')
        .select()
        .eq('user_id', _userId)
        .order('entry_date');
    final entriesByDate = <String, WeightEntry>{};
    for (final row in remoteRows) {
      final entry = _weightFromRow(row);
      entriesByDate[_dateKey(entry.date)] = entry;
    }

    for (final entry in weights.getAll()) {
      final key = _dateKey(entry.date);
      if (!entriesByDate.containsKey(key)) {
        await saveWeightEntry(entry);
        entriesByDate[key] = entry;
      }
    }
    await weights.replaceAll(entriesByDate.values);
  }

  Future<void> saveProfile(UserProfile profile) async {
    await _client.from('profiles').upsert({
      'user_id': _userId,
      'name': profile.name,
      'gender': profile.gender,
      'age': profile.age,
      'height_cm': profile.heightCm,
      'initial_weight_kg': profile.initialWeightKg,
      'created_at': profile.createdAt.toUtc().toIso8601String(),
    }, onConflict: 'user_id');
  }

  Future<void> saveWeightEntry(WeightEntry entry) async {
    await _client.from('weight_entries').upsert({
      'id': entry.id,
      'user_id': _userId,
      'entry_date': _dateKey(entry.date),
      'weight_kg': entry.weightKg,
      'note': entry.note,
    }, onConflict: 'user_id,entry_date');
  }

  Future<void> deleteWeightEntry(String id) async {
    await _client
        .from('weight_entries')
        .delete()
        .eq('user_id', _userId)
        .eq('id', id);
  }

  Future<void> clearUserData() async {
    await _client.from('weight_entries').delete().eq('user_id', _userId);
    await _client.from('profiles').delete().eq('user_id', _userId);
  }

  UserProfile _profileFromRow(Map<String, dynamic> row) => UserProfile(
    name: row['name'] as String,
    gender: row['gender'] as String,
    age: (row['age'] as num).toInt(),
    heightCm: (row['height_cm'] as num).toDouble(),
    initialWeightKg: (row['initial_weight_kg'] as num).toDouble(),
    createdAt: DateTime.parse(row['created_at'] as String),
  );

  WeightEntry _weightFromRow(Map<String, dynamic> row) => WeightEntry(
    id: row['id'].toString(),
    date: DateTime.parse(row['entry_date'] as String),
    weightKg: (row['weight_kg'] as num).toDouble(),
    note: row['note'] as String?,
  );

  String _dateKey(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';
}
