import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class OTPService {
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  String? _verificationId;
  
  // Temporary storage for OTPs (in production, use a database)
  final Map<String, String> _storedOTPs = {};

  // Send OTP to email (custom 5-digit OTP)
  Future<void> sendOTPToEmail(String email) async {
    try {
      // Generate a 5-digit OTP
      final otp = generateEmailOTP();
      
      // Store OTP temporarily (in a real app, you'd store this in a database)
      _storedOTPs[email] = otp;
      
      // In a real app, you would send this OTP via email service
      // For now, we'll simulate the email sending
      if (kDebugMode) {
        print('OTP sent to email: $email');
        print('Your OTP code is: $otp');
        print('OTP stored in _storedOTPs: ${_storedOTPs[email]}');
        print('All stored OTPs: $_storedOTPs');
        print('(In production, this would be sent via email service)');
      }
      
      // Simulate email sending delay
      await Future.delayed(const Duration(seconds: 1));
      
    } catch (e) {
      if (kDebugMode) {
        print('Error sending OTP to email: $e');
      }
      throw _handleOTPException(e);
    }
  }

  // Send OTP to phone number
  Future<void> sendOTPToPhone(String phoneNumber) async {
    try {
      await _auth.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        verificationCompleted: (PhoneAuthCredential credential) {
          // Auto-verification completed
          if (kDebugMode) {
            print('Phone verification completed automatically');
          }
        },
        verificationFailed: (FirebaseAuthException e) {
          if (kDebugMode) {
            print('Phone verification failed: ${e.message}');
          }
          throw _handleOTPException(e);
        },
        codeSent: (String verificationId, int? resendToken) {
          _verificationId = verificationId;
          if (kDebugMode) {
            print('OTP sent to phone: $phoneNumber');
          }
        },
        codeAutoRetrievalTimeout: (String verificationId) {
          _verificationId = verificationId;
        },
        timeout: const Duration(seconds: 60),
      );
    } catch (e) {
      if (kDebugMode) {
        print('Error sending OTP to phone: $e');
      }
      throw _handleOTPException(e);
    }
  }

  // Verify OTP code
  Future<UserCredential?> verifyOTP(String otpCode, {String? email}) async {
    try {
      if (email != null) {
        // For email verification, we'll use a different approach
        // Since Firebase doesn't have direct email OTP, we'll simulate it
        return await _verifyEmailOTP(otpCode, email);
      } else {
        // For phone verification
        if (_verificationId == null) {
          throw Exception('Verification ID not found. Please request OTP again.');
        }

        final credential = PhoneAuthProvider.credential(
          verificationId: _verificationId!,
          smsCode: otpCode,
        );

        return await _auth.signInWithCredential(credential);
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error verifying OTP: $e');
      }
      throw _handleOTPException(e);
    }
  }

  // Verify email OTP (custom 5-digit OTP)
  Future<UserCredential?> _verifyEmailOTP(String otpCode, String email) async {
    // Check if OTP is valid
    if (otpCode.length != 5 || !RegExp(r'^\d{5}$').hasMatch(otpCode)) {
      throw Exception('Invalid OTP format. Please enter a 5-digit code.');
    }
    
    // Check if OTP matches the stored OTP for this email
    final storedOTP = _storedOTPs[email];
    if (kDebugMode) {
      print('Stored OTP for $email: $storedOTP');
      print('Entered OTP: $otpCode');
      print('All stored OTPs: $_storedOTPs');
    }
    if (storedOTP == null || storedOTP != otpCode) {
      throw Exception('Invalid OTP code. Please try again. Expected: $storedOTP, Got: $otpCode');
    }
    
    // OTP is valid, create or sign in user
    try {
      // Generate a temporary password based on OTP
      final tempPassword = 'temp_${otpCode}_password';
      
      // Try to sign in with email and temp password
      try {
        final credential = await _auth.signInWithEmailAndPassword(
          email: email,
          password: tempPassword,
        );
        
        // Clear the used OTP
        _storedOTPs.remove(email);
        
        return credential;
      } catch (e) {
        // If user doesn't exist, create one
        final credential = await _auth.createUserWithEmailAndPassword(
          email: email,
          password: tempPassword,
        );
        
        // Update the user's display name
        await credential.user?.updateDisplayName('User');
        
        // Clear the used OTP
        _storedOTPs.remove(email);
        
        return credential;
      }
    } catch (e) {
      throw Exception('Authentication failed. Please try again.');
    }
  }

  // Resend OTP
  Future<void> resendOTP({String? phoneNumber, String? email}) async {
    try {
      if (phoneNumber != null) {
        await sendOTPToPhone(phoneNumber);
      } else if (email != null) {
        await sendOTPToEmail(email);
      } else {
        throw Exception('Phone number or email is required');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error resending OTP: $e');
      }
      throw _handleOTPException(e);
    }
  }

  // Generate a random 5-digit OTP for email (simulation)
  String generateEmailOTP() {
    final random = DateTime.now().millisecondsSinceEpoch;
    final otp = (random % 90000 + 10000).toString();
    return otp;
  }

  // Handle OTP-related exceptions
  String _handleOTPException(dynamic e) {
    if (e is FirebaseAuthException) {
      switch (e.code) {
        case 'too-many-requests':
          return 'Too many requests. Please try again later.';
        case 'invalid-phone-number':
          return 'Invalid phone number format.';
        case 'quota-exceeded':
          return 'SMS quota exceeded. Please try again later.';
        case 'network-request-failed':
          return 'Network error. Please check your connection.';
        case 'invalid-verification-code':
          return 'Invalid OTP code. Please try again.';
        case 'invalid-verification-id':
          return 'Invalid verification ID. Please request OTP again.';
        case 'session-expired':
          return 'OTP session expired. Please request a new OTP.';
        case 'unauthorized-domain':
          return 'Domain not authorized. Please add localhost to Firebase Auth settings.';
        case 'operation-not-allowed':
          return 'Email authentication is not enabled. Please enable it in Firebase Console.';
        default:
          return 'OTP error: ${e.message}';
      }
    }
    return e.toString();
  }

  // Clear verification data
  void clearVerificationData() {
    _verificationId = null;
  }

  // Get current verification ID
  String? get verificationId => _verificationId;

  // Check if OTP session is active
  bool get isOTPSessionActive => _verificationId != null;
}
