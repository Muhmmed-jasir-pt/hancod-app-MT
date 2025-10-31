import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'verify_otp_screen.dart'; // Import the new OTP screen

class PhoneOtpAuthentication extends StatefulWidget {
  const PhoneOtpAuthentication({super.key});

  @override
  State<PhoneOtpAuthentication> createState() => _PhoneOtpAuthenticationState();
}

class _PhoneOtpAuthenticationState extends State<PhoneOtpAuthentication> {
  final TextEditingController phoneController = TextEditingController();
  bool isValid = false;
  bool isLoading = false;
  String? verificationId;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  void initState() {
    super.initState();
    phoneController.addListener(_validatePhone);
    _initializeFirebase();
  }

  Future<void> _initializeFirebase() async {
    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp();
      }
    } catch (e) {
      print("Firebase initialization error: $e");
    }
  }

  void _validatePhone() {
    setState(() {
      isValid = phoneController.text.trim().length == 10;
    });
  }

  Future<void> _sendOtp() async {
    if (!isValid || isLoading) return;

    setState(() {
      isLoading = true;
    });

    try {
      final String phoneNumber = "+91${phoneController.text.trim()}";

      await _auth.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        verificationCompleted: (PhoneAuthCredential credential) async {
          await _signInWithCredential(credential);
        },
        verificationFailed: (FirebaseAuthException e) {
          setState(() {
            isLoading = false;
          });
          _showErrorSnackBar("Verification failed: ${e.message}");
        },
        codeSent: (String verificationId, int? resendToken) {
          setState(() {
            isLoading = false;
            this.verificationId = verificationId;
          });

          // Navigate to OTP verification screen
          _navigateToOtpScreen(verificationId, phoneNumber);
        },
        codeAutoRetrievalTimeout: (String verificationId) {
          print("Code auto retrieval timeout");
        },
        timeout: const Duration(seconds: 60),
      );
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      _showErrorSnackBar("Error sending OTP: $e");
    }
  }

  Future<void> _signInWithCredential(PhoneAuthCredential credential) async {
    try {
      final UserCredential userCredential = await _auth.signInWithCredential(
        credential,
      );

      if (userCredential.user != null) {
        // ✅ Store phone user data in Firestore
        await _storePhoneUserData(userCredential.user!);

        _showSuccessSnackBar("Successfully authenticated!");
        print("User: ${userCredential.user!.phoneNumber}");

        // Navigate to home screen
        // Navigator.pushReplacementNamed(context, '/home');
      }
    } catch (e) {
      _showErrorSnackBar("Authentication failed: $e");
    }
  }

  Future<void> _storePhoneUserData(User user) async {
    try {
      final String phoneNumber =
          user.phoneNumber ?? phoneController.text.trim();

      // Create document reference using phone number as document ID
      final userDoc = _firestore
          .collection('users')
          .doc('my_users')
          .collection('phone_auth_users')
          .doc(phoneNumber);

      // Prepare user data
      final userData = {
        'uid': user.uid,
        'phoneNumber': phoneNumber,
        'displayName': user.displayName,
        'photoURL': user.photoURL,
        'authenticationTime': FieldValue.serverTimestamp(),
        'provider': 'phone',
        'lastSignInTime': FieldValue.serverTimestamp(),
        'accountCreated': FieldValue.serverTimestamp(),
        'isEmailVerified': user.emailVerified,
        'phoneNumberFormatted': "+91${phoneController.text.trim()}",
      };

      // Set data (will create or update the document)
      await userDoc.set(userData, SetOptions(merge: true));

      print('Phone user data stored successfully for $phoneNumber');
    } catch (e) {
      print('Error storing phone user data: $e');
      // You might want to show an error snackbar here
    }
  }

  void _navigateToOtpScreen(String verificationId, String phoneNumber) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => VerifyOtpScreen(
          verificationId: verificationId,
          phoneNumber: phoneNumber,
          onVerificationSuccess: (User user) async {
            // ✅ This callback will be called from OTP screen after successful verification
            await _storePhoneUserData(user);
          },
        ),
      ),
    );
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: const Color.fromRGBO(76, 175, 80, 1),
      ),
    );
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  @override
  void dispose() {
    phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // 📱 Phone number input field
        TextField(
          controller: phoneController,
          keyboardType: TextInputType.number,
          cursorColor: const Color(0xFF4FB15E),
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(10),
          ],
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
            letterSpacing: 0.5,
          ),
          decoration: InputDecoration(
            hintText: "Enter phone number",
            hintStyle: const TextStyle(color: Colors.grey, fontSize: 15),
            prefixIcon: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text("🇮🇳", style: TextStyle(fontSize: 20)),
                  const SizedBox(width: 6),
                  const Text(
                    "+91",
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.black87,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    width: 3,
                    height: 22,
                    decoration: BoxDecoration(
                      color: const Color(0xFFBDBDBD),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 10),
                ],
              ),
            ),
            prefixIconConstraints: const BoxConstraints(
              minWidth: 0,
              minHeight: 0,
            ),
            filled: true,
            fillColor: const Color(0xFFF8F8F8),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: const BorderSide(
                color: Color(0xFF4FB15E),
                width: 1.5,
              ),
            ),
          ),
        ),

        const SizedBox(height: 14),

        // ✅ Continue button
        SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton(
            onPressed: isValid && !isLoading ? _sendOtp : null,
            style: ElevatedButton.styleFrom(
              elevation: 0,
              backgroundColor: isValid && !isLoading
                  ? const Color(0xFF4FB15E)
                  : const Color(0xFFE0E0E0),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
            ),
            child: isLoading
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : Text(
                    "Continue",
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: isValid && !isLoading
                          ? Colors.white
                          : Colors.black45,
                    ),
                  ),
          ),
        ),
      ],
    );
  }
}
