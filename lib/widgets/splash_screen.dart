import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'logo.dart';
import 'getin_select.dart';
import 'home_screen.dart';
import 'auth_provider.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with TickerProviderStateMixin {
  bool _hasHandledNavigation = false;

  @override
  void initState() {
    super.initState();

    // Start checking auth state after a delay
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkAuthState();
    });
  }

  void _checkAuthState() {
    // Use a periodic check to monitor auth state changes
    Future.delayed(const Duration(milliseconds: 500), () {
      if (!mounted || _hasHandledNavigation) return;

      final authState = ref.read(authStateProvider);

      authState.when(
        data: (user) {
          _navigateAfterDelay(user);
        },
        loading: () {
          // If still loading, check again after a short delay
          _checkAuthState();
        },
        error: (error, stack) {
          _navigateAfterDelay(null);
        },
      );
    });
  }

  void _navigateAfterDelay(User? user) {
    if (_hasHandledNavigation) return;
    _hasHandledNavigation = true;

    // Wait 3 seconds total from screen start, then navigate
    final elapsedTime = DateTime.now().difference(_startTime!);
    final remainingDelay = const Duration(seconds: 3) - elapsedTime;

    Future.delayed(
      remainingDelay > Duration.zero ? remainingDelay : Duration.zero,
      () {
        if (!mounted) return;

        if (user != null) {
          print('✅ User logged in, going to HomeScreen');
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => const HomeScreen()),
          );
        } else {
          print('❌ No user logged in, going to GetInSelect');
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => const GetInSelect()),
          );
        }
      },
    );
  }

  DateTime? _startTime;

  @override
  Widget build(BuildContext context) {
    // Start timing when build is first called
    _startTime ??= DateTime.now();

    // Use ref.listen in build method to react to auth state changes
    ref.listen<AsyncValue<User?>>(authStateProvider, (previous, next) {
      if (_hasHandledNavigation) return;

      next.when(
        data: (user) {
          if (!_hasHandledNavigation) {
            _navigateAfterDelay(user);
          }
        },
        loading: () {
          // Still loading, wait for data
        },
        error: (error, stack) {
          if (!_hasHandledNavigation) {
            _navigateAfterDelay(null);
          }
        },
      );
    });

    return const Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(color: Color.fromARGB(255, 200, 246, 202)),
        child: Center(child: LogoWidget()),
      ),
    );
  }
}
