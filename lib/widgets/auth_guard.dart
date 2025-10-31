// lib/widgets/auth_guard.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'auth_provider.dart';
import 'getin_select.dart';

/// Wraps any widget and automatically redirects to login if user logs out
class AuthGuard extends ConsumerWidget {
  final Widget child;

  const AuthGuard({super.key, required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isAuthenticated = ref.watch(authStatProvider);

    // ✅ If not authenticated, redirect to login
    if (!isAuthenticated) {
      Future.microtask(() {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const GetInSelect()),
          (route) => false, // Remove all previous routes
        );
      });
    }

    // ✅ If authenticated, show the child widget
    return child;
  }
}
