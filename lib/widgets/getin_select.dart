import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'logo.dart';
import 'phone_otp_authentication.dart';
import 'home_screen.dart';

class GetInSelect extends ConsumerStatefulWidget {
  const GetInSelect({super.key});

  @override
  ConsumerState<GetInSelect> createState() => _GetInSelectState();
}

class _GetInSelectState extends ConsumerState<GetInSelect> {
  bool showPhoneBox = false;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  void initState() {
    super.initState();
    _checkAuthState();
  }

  void _checkAuthState() async {
    // Add a small delay to ensure Firebase auth state is updated
    await Future.delayed(const Duration(milliseconds: 500));

    final user = FirebaseAuth.instance.currentUser;
    if (user != null && mounted) {
      Navigator.of(
        context,
      ).pushReplacement(MaterialPageRoute(builder: (_) => const HomeScreen()));
    }
  }

  @override
  Widget build(BuildContext context) {
    // Remove the automatic redirect from build method
    // Let initState handle it with proper timing

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),

              const Center(child: LogoWidget()),

              const Spacer(),

              // Phone auth box with zoom-out + fade-in animation
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 1200),
                switchInCurve: Curves.easeOut,
                switchOutCurve: Curves.easeIn,
                transitionBuilder: (child, animation) {
                  final scaleAnimation = Tween<double>(begin: 1.2, end: 1.0)
                      .animate(
                        CurvedAnimation(
                          parent: animation,
                          curve: Curves.easeOut,
                        ),
                      );

                  final fadeAnimation = CurvedAnimation(
                    parent: animation,
                    curve: Curves.easeIn,
                  );

                  return FadeTransition(
                    opacity: fadeAnimation,
                    child: ScaleTransition(scale: scaleAnimation, child: child),
                  );
                },
                layoutBuilder: (currentChild, previousChildren) {
                  return Stack(
                    alignment: Alignment.topCenter,
                    children: <Widget>[
                      ...previousChildren,
                      if (currentChild != null) currentChild,
                    ],
                  );
                },
                child: showPhoneBox
                    ? const Column(
                        key: ValueKey('phoneWidget'),
                        children: [
                          PhoneOtpAuthentication(),
                          SizedBox(height: 25),
                        ],
                      )
                    : const SizedBox.shrink(key: ValueKey('empty')),
              ),

              // Continue with Google
              SizedBox(
                width: double.infinity,
                height: 58,
                child: ElevatedButton(
                  onPressed: () => _signInWithGoogle(context),
                  style: ElevatedButton.styleFrom(
                    elevation: 0,
                    backgroundColor: const Color(0xFFF5F5F5),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Image.asset(
                        'assets/images/google.png',
                        height: 26,
                        width: 26,
                      ),
                      const SizedBox(width: 12),
                      const Text(
                        "Continue with Google",
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Phone button with smooth fade out animation
              AnimatedSize(
                duration: const Duration(milliseconds: 800),
                curve: Curves.easeInOutCubic,
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 5000),
                  opacity: showPhoneBox ? 0.0 : 1.0,
                  child: showPhoneBox
                      ? const SizedBox.shrink()
                      : SizedBox(
                          width: double.infinity,
                          height: 58,
                          child: ElevatedButton(
                            onPressed: _showPhoneWidget,
                            style: ElevatedButton.styleFrom(
                              elevation: 0,
                              backgroundColor: const Color(0xFF4FB15E),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text(
                              "Continue with Phone",
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                ),
              ),

              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _signInWithGoogle(BuildContext context) async {
    try {
      final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();

      if (googleUser == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Google sign-in cancelled")),
          );
        }
        return;
      }

      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCredential = await FirebaseAuth.instance.signInWithCredential(
        credential,
      );
      final user = userCredential.user;

      if (user != null && mounted) {
        // ✅ Store user details in Firestore
        await _storeGoogleUserData(user, googleUser);

        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Signed in as ${user.email}")));

        // Navigate to home screen after successful login
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const HomeScreen()),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Error during sign-in: $e")));
      }
    }
  }

  Future<void> _storeGoogleUserData(
    User firebaseUser,
    GoogleSignInAccount googleUser,
  ) async {
    try {
      // Create document reference
      final userDoc = _firestore
          .collection('users')
          .doc('my_users')
          .collection('google_auth_users')
          .doc(firebaseUser.email); // Using email as document ID

      // Prepare user data
      final userData = {
        'uid': firebaseUser.uid,
        'email': firebaseUser.email,
        'displayName': firebaseUser.displayName ?? googleUser.displayName,
        'photoURL': firebaseUser.photoURL ?? googleUser.photoUrl,
        'authenticationTime': FieldValue.serverTimestamp(),
        'provider': 'google',
        'lastSignInTime': FieldValue.serverTimestamp(),
        'accountCreated': FieldValue.serverTimestamp(),
      };

      // Set data (will create or update the document)
      await userDoc.set(userData, SetOptions(merge: true));

      print('User data stored successfully for ${firebaseUser.email}');
    } catch (e) {
      print('Error storing user data: $e');
    }
  }

  void _showPhoneWidget() {
    setState(() {
      showPhoneBox = true;
    });
  }
}
