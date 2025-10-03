import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/firestore_schema.dart';
import 'cloud_functions_service.dart';
import 'credit_service.dart';

/// IDE Service for managing code execution jobs
class IdeService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Start a new IDE job
  static Future<String> startJob({
    required String lessonId,
    required String code,
    required String language,
  }) async {
    try {
      // Deduct 1 credit for running code
      final creditDeducted = await CreditService.deductCredits(1);
      if (!creditDeducted) {
        throw Exception('Insufficient credits to run code');
      }

      // Record the transaction
      await CreditService.recordTransaction(
        type: 'usage',
        amount: -1,
        description: 'Code execution for lesson: $lessonId',
        metadata: {
          'lessonId': lessonId,
          'language': language,
          'codeLength': code.length,
        },
      );

      // Call Cloud Function to start the job
      final jobId = await CloudFunctionsService.startIdeJob(
        lessonId: lessonId,
        code: code,
        language: language,
      );

      return jobId;
    } catch (e) {
      throw Exception('Failed to start IDE job: $e');
    }
  }

  /// Listen to job status updates
  static Stream<IdeJobDocument> watchJobStatus(String jobId) {
    return _firestore
        .collection(FirestoreSchema.ideJobs)
        .doc(jobId)
        .snapshots()
        .map((doc) => IdeJobDocument.fromFirestore(doc));
  }

  /// Get job status once
  static Future<IdeJobDocument> getJobStatus(String jobId) async {
    try {
      final doc = await _firestore
          .collection(FirestoreSchema.ideJobs)
          .doc(jobId)
          .get();

      if (!doc.exists) {
        throw Exception('Job not found');
      }

      return IdeJobDocument.fromFirestore(doc);
    } catch (e) {
      throw Exception('Failed to get job status: $e');
    }
  }

  /// Get user's IDE jobs history
  static Future<List<IdeJobDocument>> getUserJobs({
    int limit = 20,
    String? status,
  }) async {
    try {
      Query query = _firestore
          .collection(FirestoreSchema.ideJobs)
          .where('uid', isEqualTo: FirebaseAuth.instance.currentUser?.uid)
          .orderBy('createdAt', descending: true)
          .limit(limit);

      if (status != null) {
        query = query.where('status', isEqualTo: status);
      }

      final snapshot = await query.get();
      return snapshot.docs
          .map((doc) => IdeJobDocument.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw Exception('Failed to get user jobs: $e');
    }
  }

  /// Check if user has IDE credits
  static Future<bool> hasCredits() async {
    try {
      final credits = await CloudFunctionsService.checkIdeCredits();
      return credits > 0;
    } catch (e) {
      return false;
    }
  }

  /// Get user's remaining credits
  static Future<int> getRemainingCredits() async {
    try {
      return await CloudFunctionsService.checkIdeCredits();
    } catch (e) {
      return 0;
    }
  }

  /// Cancel a running job
  static Future<void> cancelJob(String jobId) async {
    try {
      await _firestore
          .collection(FirestoreSchema.ideJobs)
          .doc(jobId)
          .update({
        'status': 'cancelled',
        'finishedAt': Timestamp.now(),
      });
    } catch (e) {
      throw Exception('Failed to cancel job: $e');
    }
  }

  /// Get job logs from Cloud Storage
  static Future<String> getJobLogs(String logsUrl) async {
    try {
      // This would typically fetch from Cloud Storage
      // For now, return a placeholder
      return 'Logs would be fetched from: $logsUrl';
    } catch (e) {
      throw Exception('Failed to get job logs: $e');
    }
  }
}

/// IDE Service Provider
final ideServiceProvider = Provider<IdeService>((ref) => IdeService());

/// IDE Job Status Provider
final ideJobStatusProvider = StreamProvider.family<IdeJobDocument, String>((ref, jobId) {
  return IdeService.watchJobStatus(jobId);
});

/// User IDE Credits Provider
final ideCreditsProvider = FutureProvider<int>((ref) {
  return IdeService.getRemainingCredits();
});

/// User IDE Jobs Provider
final userIdeJobsProvider = FutureProvider.family<List<IdeJobDocument>, int>((ref, limit) {
  return IdeService.getUserJobs(limit: limit);
});
