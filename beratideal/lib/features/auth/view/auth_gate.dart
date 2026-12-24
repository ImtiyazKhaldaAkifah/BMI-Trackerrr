import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({
    required this.authenticatedBuilder,
    required this.unauthenticatedBuilder,
    super.key,
  });

  final Widget Function(BuildContext context, String userId)
  authenticatedBuilder;
  final WidgetBuilder unauthenticatedBuilder;

  @override
  Widget build(BuildContext context) {
    final client = Supabase.instance.client;
    return StreamBuilder<AuthState>(
      stream: client.auth.onAuthStateChange,
      builder: (context, snapshot) {
        final session = snapshot.data?.session ?? client.auth.currentSession;
        if (session == null) return unauthenticatedBuilder(context);
        return authenticatedBuilder(context, session.user.id);
      },
    );
  }
}
