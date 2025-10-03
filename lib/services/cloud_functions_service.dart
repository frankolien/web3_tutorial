import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/firestore_schema.dart';

/// Service for calling Cloud Functions
class CloudFunctionsService {
  static final FirebaseFunctions _functions = FirebaseFunctions.instance;

  /// Request email OTP
  static Future<void> requestEmailOtp(String email) async {
    try {
      final callable = _functions.httpsCallable('requestEmailOtp');
      final result = await callable.call({
        'email': email,
      });
      
      if (result.data['success'] != true) {
        throw Exception(result.data['error'] ?? 'Failed to send OTP');
      }
    } catch (e) {
      throw Exception('Failed to request OTP: $e');
    }
  }

  /// Verify email OTP
  static Future<UserCredential> verifyEmailOtp(String email, String otp) async {
    try {
      final callable = _functions.httpsCallable('verifyEmailOtp');
      final result = await callable.call({
        'email': email,
        'otp': otp,
      });
      
      if (result.data['success'] != true) {
        throw Exception(result.data['error'] ?? 'Invalid OTP');
      }

      // Sign in with the custom token
      final customToken = result.data['customToken'] as String;
      final credential = await FirebaseAuth.instance.signInWithCustomToken(customToken);
      return credential;
    } catch (e) {
      throw Exception('Failed to verify OTP: $e');
    }
  }

  /// Start IDE job
  static Future<String> startIdeJob({
    required String lessonId,
    required String code,
    required String language,
  }) async {
    try {
      final callable = _functions.httpsCallable('startIdeJob');
      final result = await callable.call({
        'lessonId': lessonId,
        'code': code,
        'language': language,
      });
      
      if (result.data['success'] != true) {
        throw Exception(result.data['error'] ?? 'Failed to start IDE job');
      }

      return result.data['jobId'] as String;
    } catch (e) {
      throw Exception('Failed to start IDE job: $e');
    }
  }

  /// Get IDE job status
  static Future<IdeJobDocument> getIdeJobStatus(String jobId) async {
    try {
      final callable = _functions.httpsCallable('getIdeJobStatus');
      final result = await callable.call({
        'jobId': jobId,
      });
      
      if (result.data['success'] != true) {
        throw Exception(result.data['error'] ?? 'Failed to get job status');
      }

      // Parse the job document from the result
      // Note: This would need to be converted to IdeJobDocument
      // For now, return a mock response
      throw UnimplementedError('Need to implement IdeJobDocument parsing');
    } catch (e) {
      throw Exception('Failed to get job status: $e');
    }
  }

  /// Submit quiz answers
  static Future<Map<String, dynamic>> submitQuiz({
    required String quizId,
    required Map<String, dynamic> answers,
  }) async {
    try {
      final callable = _functions.httpsCallable('submitQuiz');
      final result = await callable.call({
        'quizId': quizId,
        'answers': answers,
      });
      
      if (result.data['success'] != true) {
        throw Exception(result.data['error'] ?? 'Failed to submit quiz');
      }

      return {
        'score': result.data['score'] as int,
        'xpEarned': result.data['xpEarned'] as int,
        'passed': result.data['passed'] as bool,
      };
    } catch (e) {
      throw Exception('Failed to submit quiz: $e');
    }
  }

  /// Award XP (for admin or special events)
  static Future<void> awardXp({
    required int amount,
    required String reason,
  }) async {
    try {
      final callable = _functions.httpsCallable('awardXp');
      final result = await callable.call({
        'amount': amount,
        'reason': reason,
      });
      
      if (result.data['success'] != true) {
        throw Exception(result.data['error'] ?? 'Failed to award XP');
      }
    } catch (e) {
      throw Exception('Failed to award XP: $e');
    }
  }

  /// Get leaderboards
  static Future<List<Map<String, dynamic>>> getLeaderboards({
    int limit = 50,
    String period = 'week', // 'day', 'week', 'month', 'all'
  }) async {
    try {
      final callable = _functions.httpsCallable('getLeaderboards');
      final result = await callable.call({
        'limit': limit,
        'period': period,
      });
      
      if (result.data['success'] != true) {
        throw Exception(result.data['error'] ?? 'Failed to get leaderboards');
      }

      return List<Map<String, dynamic>>.from(result.data['leaderboard']);
    } catch (e) {
      throw Exception('Failed to get leaderboards: $e');
    }
  }

  /// Check user's IDE credits
  static Future<int> checkIdeCredits() async {
    try {
      final callable = _functions.httpsCallable('checkIdeCredits');
      final result = await callable.call();
      
      if (result.data['success'] != true) {
        throw Exception(result.data['error'] ?? 'Failed to check credits');
      }

      return result.data['credits'] as int;
    } catch (e) {
      throw Exception('Failed to check IDE credits: $e');
    }
  }

  /// Purchase IDE credits (for future paid tiers)
  static Future<void> purchaseIdeCredits({
    required int credits,
    required String paymentMethodId,
  }) async {
    try {
      final callable = _functions.httpsCallable('purchaseIdeCredits');
      final result = await callable.call({
        'credits': credits,
        'paymentMethodId': paymentMethodId,
      });
      
      if (result.data['success'] != true) {
        throw Exception(result.data['error'] ?? 'Failed to purchase credits');
      }
    } catch (e) {
      throw Exception('Failed to purchase IDE credits: $e');
    }
  }

  /// Report suspicious activity (for security monitoring)
  static Future<void> reportSuspiciousActivity({
    required String activity,
    required Map<String, dynamic> metadata,
  }) async {
    try {
      final callable = _functions.httpsCallable('reportSuspiciousActivity');
      await callable.call({
        'activity': activity,
        'metadata': metadata,
        'timestamp': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      // Don't throw for reporting - it's not critical
      print('Failed to report suspicious activity: $e');
    }
  }
}
