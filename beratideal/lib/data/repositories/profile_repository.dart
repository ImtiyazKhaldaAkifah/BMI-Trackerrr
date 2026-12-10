import 'package:hive/hive.dart';

import '../models/user_profile.dart';

class ProfileRepository {
  ProfileRepository(this._box);

  final Box<UserProfile> _box;
  static const String _key = 'me';

  UserProfile? get() => _box.get(_key);

  Future<void> save(UserProfile profile) => _box.put(_key, profile);

  Future<void> clear() async {
    await _box.clear();
  }
}
