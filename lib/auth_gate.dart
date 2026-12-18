import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'pages/login_page.dart';
import 'state/auth_provider.dart';

/// Gerbang autentikasi utama DapurKos.
/// Minggu 1: bypassAuth diset true dari main.dart agar demo fitur inti & offline
/// tidak terhambat login.
/// Minggu 2: ubah menjadi false dan hubungkan ke stream FirebaseAuth.authStateChanges().
class AuthGate extends StatelessWidget {
  final Widget child;
  final bool bypassAuth;

  const AuthGate({
    super.key,
    required this.child,
    this.bypassAuth = true,
  });

  @override
  Widget build(BuildContext context) {
    if (bypassAuth) {
      return child;
    }

    final auth = context.watch<AuthProvider>();
    if (auth.isLoggedIn) {
      return child;
    }

    return const LoginPage();
  }
}