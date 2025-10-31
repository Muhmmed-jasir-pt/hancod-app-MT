import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'home_screen.dart';

class VerifyOtpScreen extends StatefulWidget {
  final String verificationId;
  final String phoneNumber;
  final Function(User)? onVerificationSuccess;

  const VerifyOtpScreen({
    super.key,
    required this.verificationId,
    required this.phoneNumber,
    this.onVerificationSuccess,
  });

  @override
  State<VerifyOtpScreen> createState() => _VerifyOtpScreenState();
}

class _VerifyOtpScreenState extends State<VerifyOtpScreen> {
  final TextEditingController otpController = TextEditingController();
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  bool isLoading = false;

  Future<void> _verifyOtp() async {
    if (otpController.text.length != 6 || isLoading) return;

    setState(() {
      isLoading = true;
    });

    try {
      PhoneAuthCredential credential = PhoneAuthProvider.credential(
        verificationId: widget.verificationId,
        smsCode: otpController.text.trim(),
      );

      await _signInWithCredential(credential);
    } catch (e) {
      _showErrorSnackBar("Invalid OTP: $e");
      setState(() {
        isLoading = false;
      });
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

        // Call the callback if provided (for the PhoneOtpAuthentication screen)
        if (widget.onVerificationSuccess != null) {
          await widget.onVerificationSuccess!(userCredential.user!);
        }

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const HomeScreen()),
        );
      }
    } catch (e) {
      _showErrorSnackBar("Authentication failed: $e");
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> _storePhoneUserData(User user) async {
    try {
      final String phoneNumber = user.phoneNumber ?? widget.phoneNumber;
      final String formattedPhoneNumber = widget.phoneNumber;
      final String documentId = phoneNumber.replaceAll(
        RegExp(r'[^0-9]'),
        '',
      ); // Remove non-numeric characters for document ID

      // Create document reference using phone number as document ID
      final userDoc = _firestore
          .collection('users')
          .doc('my_users')
          .collection('phone_auth_users')
          .doc(documentId);

      // Prepare user data
      final userData = {
        'uid': user.uid,
        'phoneNumber': phoneNumber,
        'formattedPhoneNumber': formattedPhoneNumber,
        'displayName': user.displayName ?? 'Phone User',
        'photoURL': user.photoURL,
        'authenticationTime': FieldValue.serverTimestamp(),
        'provider': 'phone',
        'lastSignInTime': FieldValue.serverTimestamp(),
        'accountCreated': FieldValue.serverTimestamp(),
        'isEmailVerified': user.emailVerified,
        'isPhoneVerified': true,
        'metadata': {
          'creationTime': user.metadata.creationTime?.millisecondsSinceEpoch,
          'lastSignInTime':
              user.metadata.lastSignInTime?.millisecondsSinceEpoch,
        },
      };

      // Set data (will create or update the document)
      await userDoc.set(userData, SetOptions(merge: true));

      print('Phone user data stored successfully for $phoneNumber');
    } catch (e) {
      print('Error storing phone user data: $e');
      // Re-throw the error to handle it in the calling function
      throw e;
    }
  }

  Future<void> _resendOtp() async {
    try {
      await _auth.verifyPhoneNumber(
        phoneNumber: widget.phoneNumber,
        verificationCompleted: (PhoneAuthCredential credential) async {
          await _signInWithCredential(credential);
        },
        verificationFailed: (FirebaseAuthException e) {
          _showErrorSnackBar("Resend failed: ${e.message}");
        },
        codeSent: (String verificationId, int? resendToken) {
          _showSuccessSnackBar("OTP resent successfully!");
          // You might want to update the verificationId if needed
        },
        codeAutoRetrievalTimeout: (String verificationId) {
          print("Code auto retrieval timeout");
        },
        timeout: const Duration(seconds: 60),
      );
    } catch (e) {
      _showErrorSnackBar("Error resending OTP: $e");
    }
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),

                // Back Button
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.arrow_back_rounded),
                  color: Colors.grey[700],
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),

                const SizedBox(height: 20),

                // Phone Icon
                Container(
                  width: 70,
                  height: 70,
                  decoration: BoxDecoration(
                    color: const Color(0xFF4FB15E).withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.phone_android_rounded,
                    size: 35,
                    color: Color(0xFF4FB15E),
                  ),
                ),

                const SizedBox(height: 30),

                // Header
                Text(
                  "Enter OTP",
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[800],
                    fontFamily: 'Roboto',
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  "We've sent a 6-digit OTP to ${widget.phoneNumber}",
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey[600],
                    fontFamily: 'Roboto',
                  ),
                ),

                const SizedBox(height: 40),

                // OTP Input Field
                TextField(
                  controller: otpController,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.oneTimeCode],
                  maxLength: 6,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 4,
                    fontFamily: 'Roboto',
                  ),
                  textAlign: TextAlign.center,
                  decoration: InputDecoration(
                    labelText: "Enter 6-digit OTP",
                    labelStyle: TextStyle(
                      fontFamily: 'Roboto',
                      color: Colors.grey[600],
                    ),
                    counterText: "",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(
                        color: Color(0xFF4FB15E),
                        width: 2,
                      ),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 18,
                    ),
                  ),
                  onChanged: (value) {
                    setState(() {}); // Update button state
                    if (value.length == 6) {
                      _verifyOtp();
                    }
                  },
                ),

                const SizedBox(height: 24),

                // Verify Button
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: otpController.text.length == 6 && !isLoading
                        ? _verifyOtp
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF4FB15E),
                      disabledBackgroundColor: Colors.grey[400],
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: isLoading
                        ? const SizedBox(
                            height: 24,
                            width: 24,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
                            ),
                          )
                        : const Text(
                            "Verify OTP",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                              fontFamily: 'Roboto',
                            ),
                          ),
                  ),
                ),

                const SizedBox(height: 20),

                // Resend OTP Section
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "Didn't receive OTP?",
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                        fontFamily: 'Roboto',
                      ),
                    ),
                    const SizedBox(width: 8),
                    TextButton(
                      onPressed: isLoading ? null : _resendOtp,
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(
                        "Resend OTP",
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: isLoading
                              ? Colors.grey
                              : const Color(0xFF4FB15E),
                          fontFamily: 'Roboto',
                        ),
                      ),
                    ),
                  ],
                ),

                // Loading indicator for OTP resend
                if (isLoading)
                  const Padding(
                    padding: EdgeInsets.only(top: 16),
                    child: Center(
                      child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(
                          Color(0xFF4FB15E),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    otpController.dispose();
    super.dispose();
  }
}
