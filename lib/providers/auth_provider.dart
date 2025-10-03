import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../services/firebase_service.dart';
import '../services/otp_service.dart';
import '../models/user_model.dart';

// Google Sign In provider
final googleSignInProvider = Provider<GoogleSignIn>((ref) {
  return GoogleSignIn(
    scopes: ['email', 'profile'],
  );
});

// OTP Service provider
final otpServiceProvider = Provider<OTPService>((ref) {
  return OTPService();
});

// Auth state provider
final authStateProvider = StreamProvider<User?>((ref) {
  return FirebaseService.authStateChanges;
});

// Current user provider
final currentUserProvider = Provider<User?>((ref) {
  final authState = ref.watch(authStateProvider);
  return authState.when(
    data: (user) => user,
    loading: () => null,
    error: (_, __) => null,
  );
});

// User model provider
final userModelProvider = StreamProvider<UserModel?>((ref) {
  final currentUser = ref.watch(currentUserProvider);
  
  if (currentUser == null) {
    return Stream.value(null);
  }

  return FirebaseService.users
      .doc(currentUser.uid)
      .snapshots()
      .map((doc) {
        if (doc.exists) {
          return UserModel.fromFirestore(doc);
        }
        return null;
      });
});

// Auth service provider
final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService(ref.read(googleSignInProvider), ref.read(otpServiceProvider));
});

class AuthService {
  final GoogleSignIn _googleSignIn;
  final OTPService _otpService;

  AuthService(this._googleSignIn, this._otpService);

  // Sign in with email and password
  Future<UserCredential?> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      return await FirebaseService.auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  // Sign up with email and password
  Future<UserCredential?> signUpWithEmailAndPassword({
    required String email,
    required String password,
    String? displayName,
  }) async {
    try {
      final credential = await FirebaseService.auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (credential.user != null && displayName != null) {
        await credential.user!.updateDisplayName(displayName);
        await _createUserDocument(credential.user!);
      }

      return credential;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  // Sign in with Google
  Future<UserCredential?> signInWithGoogle() async {
    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) return null;

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCredential = await FirebaseService.auth.signInWithCredential(credential);
      
      if (userCredential.user != null) {
        await _createUserDocument(userCredential.user!);
      }

      return userCredential;
    } catch (e) {
      throw Exception('Google sign in failed: $e');
    }
  }

  // Sign in with Twitter/X (placeholder - requires additional setup)
  Future<UserCredential?> signInWithTwitter() async {
    // TODO: Implement Twitter sign in
    throw UnimplementedError('Twitter sign in not implemented yet');
  }

  // Send OTP to email
  Future<void> sendOTP(String email) async {
    try {
      await _otpService.sendOTPToEmail(email);
    } catch (e) {
      if (e is FirebaseAuthException) {
        throw _handleAuthException(e);
      } else {
        throw Exception(e.toString());
      }
    }
  }

  // Verify OTP code
  Future<UserCredential?> verifyOTP(String otpCode, String email) async {
    try {
      return await _otpService.verifyOTP(otpCode, email: email);
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  // Resend OTP
  Future<void> resendOTP(String email) async {
    try {
      await _otpService.resendOTP(email: email);
    } catch (e) {
      if (e is FirebaseAuthException) {
        throw _handleAuthException(e);
      } else {
        throw Exception(e.toString());
      }
    }
  }

  // Sign out
  Future<void> signOut() async {
    await Future.wait([
      FirebaseService.auth.signOut(),
      _googleSignIn.signOut(),
    ]);
  }

  // Create user document in Firestore
  Future<void> _createUserDocument(User user) async {
    final userDoc = FirebaseService.users.doc(user.uid);
    final docSnapshot = await userDoc.get();

    if (!docSnapshot.exists) {
      final userModel = UserModel(
        uid: user.uid,
        email: user.email ?? '',
        displayName: user.displayName,
        photoURL: user.photoURL,
        createdAt: DateTime.now(),
        lastActive: DateTime.now(),
      );

      await userDoc.set(userModel.toFirestore());
    } else {
      // Update last active
      await userDoc.update({
        'lastActive': DateTime.now(),
      });
    }
  }

  // Handle Firebase Auth exceptions
  String _handleAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'No user found with this email address.';
      case 'wrong-password':
        return 'Wrong password provided.';
      case 'email-already-in-use':
        return 'An account already exists with this email address.';
      case 'weak-password':
        return 'Password is too weak.';
      case 'invalid-email':
        return 'Invalid email address.';
      case 'user-disabled':
        return 'This user account has been disabled.';
      case 'too-many-requests':
        return 'Too many requests. Please try again later.';
      default:
        return 'Authentication failed: ${e.message}';
    }
  }
}
