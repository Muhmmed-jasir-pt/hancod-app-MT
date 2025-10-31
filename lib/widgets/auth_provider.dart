import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// ✅ Live auth stream with built-in account deletion check
final authStateProvider = StreamProvider<User?>((ref) async* {
  final auth = FirebaseAuth.instance;

  // Listen to Firebase Auth changes
  await for (final user in auth.authStateChanges()) {
    if (user == null) {
      print('❌ No user logged in');
      yield null;
      continue;
    }

    print('👤 User logged in: ${user.uid}');
    yield user;

    // 🔁 Keep verifying user existence every 10 seconds
    while (true) {
      await Future.delayed(const Duration(seconds: 10));
      try {
        await user.reload(); // refresh user data
      } catch (e) {
        print('⚠️ User deleted from Firebase, signing out...');
        await auth.signOut();
        yield null;
        break;
      }

      // If user got signed out remotely somehow
      if (auth.currentUser == null) {
        yield null;
        break;
      }
    }
  }
});

/// Derived provider → returns true if user is logged in
final authStatProvider = Provider<bool>((ref) {
  final authState = ref.watch(authStateProvider);
  return authState.value != null;
});

/// Expose the current Firebase user directly
final currentUserProvider = Provider<User?>((ref) {
  final authState = ref.watch(authStateProvider);
  return authState.value;
});
