import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/lesson_factory_model.dart';

/// Service for managing community-sourced lesson submissions
class LessonFactoryService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Submit a new lesson for community review
  static Future<String> submitLesson({
    required String title,
    required String description,
    required String contentMarkdown,
    required String type,
    required String difficulty,
    required List<String> tags,
    String? ideTemplate,
    String? ideTests,
    Map<String, dynamic>? quizData,
    int xpReward = 50,
    int durationMinutes = 15,
  }) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('User must be logged in');

    try {
      final submission = LessonSubmission(
        id: '', // Will be set by Firestore
        authorId: user.uid,
        authorName: user.displayName ?? 'Anonymous',
        authorAvatar: user.photoURL,
        title: title,
        description: description,
        contentMarkdown: contentMarkdown,
        type: type,
        difficulty: difficulty,
        tags: tags,
        ideTemplate: ideTemplate,
        ideTests: ideTests,
        quizData: quizData ?? {},
        status: 'pending_review',
        upvotes: 0,
        downvotes: 0,
        reviewerIds: [],
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        xpReward: xpReward,
        durationMinutes: durationMinutes,
      );

      final docRef = await _firestore
          .collection('lesson_submissions')
          .add(submission.toFirestore());

      return docRef.id;
    } catch (e) {
      throw Exception('Failed to submit lesson: $e');
    }
  }

  /// Get lesson submissions with filtering and pagination
  static Future<List<LessonSubmission>> getSubmissions({
    String? status,
    String? difficulty,
    String? type,
    int limit = 20,
    DocumentSnapshot? lastDoc,
  }) async {
    try {
      Query query = _firestore.collection('lesson_submissions');

      // Apply filters
      if (status != null) {
        query = query.where('status', isEqualTo: status);
      }
      if (difficulty != null) {
        query = query.where('difficulty', isEqualTo: difficulty);
      }
      if (type != null) {
        query = query.where('type', isEqualTo: type);
      }

      final snapshot = await query.get();
      
      List<LessonSubmission> submissions = snapshot.docs
          .map((doc) => LessonSubmission.fromFirestore(doc))
          .toList();
      
      // Sort by createdAt in memory to avoid needing composite index
      submissions.sort((a, b) => b.createdAt.compareTo(a.createdAt));

      // Apply limit
      if (limit > 0 && submissions.length > limit) {
        submissions = submissions.take(limit).toList();
      }

      return submissions;
    } catch (e) {
      throw Exception('Failed to get submissions: $e');
    }
  }

  /// Get a specific lesson submission
  static Future<LessonSubmission?> getSubmission(String submissionId) async {
    try {
      final doc = await _firestore
          .collection('lesson_submissions')
          .doc(submissionId)
          .get();

      if (!doc.exists) return null;
      return LessonSubmission.fromFirestore(doc);
    } catch (e) {
      throw Exception('Failed to get submission: $e');
    }
  }

  /// Vote on a lesson submission
  static Future<void> voteOnSubmission({
    required String submissionId,
    required String voteType, // 'upvote' or 'downvote'
  }) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('User must be logged in');

    try {
      // Check if user already voted
      final existingVote = await _firestore
          .collection('lesson_votes')
          .where('submissionId', isEqualTo: submissionId)
          .where('userId', isEqualTo: user.uid)
          .get();

      if (existingVote.docs.isNotEmpty) {
        // Update existing vote
        final voteDoc = existingVote.docs.first;
        final currentVote = LessonVote.fromFirestore(voteDoc);
        
        if (currentVote.type == voteType) {
          // Same vote - remove it
          await voteDoc.reference.delete();
          await _updateSubmissionVotes(submissionId, currentVote.type, -1);
        } else {
          // Different vote - update it
          await voteDoc.reference.update({
            'type': voteType,
            'createdAt': Timestamp.now(),
          });
          await _updateSubmissionVotes(submissionId, currentVote.type, -1);
          await _updateSubmissionVotes(submissionId, voteType, 1);
        }
      } else {
        // Create new vote
        final vote = LessonVote(
          id: '',
          submissionId: submissionId,
          userId: user.uid,
          type: voteType,
          createdAt: DateTime.now(),
        );

        await _firestore
            .collection('lesson_votes')
            .add(vote.toFirestore());

        await _updateSubmissionVotes(submissionId, voteType, 1);
      }
    } catch (e) {
      throw Exception('Failed to vote on submission: $e');
    }
  }

  /// Update submission vote counts
  static Future<void> _updateSubmissionVotes(
    String submissionId,
    String voteType,
    int change,
  ) async {
    final field = voteType == 'upvote' ? 'upvotes' : 'downvotes';
    await _firestore
        .collection('lesson_submissions')
        .doc(submissionId)
        .update({
      field: FieldValue.increment(change),
      'updatedAt': Timestamp.now(),
    });
  }

  /// Submit a review for a lesson submission (moderators only)
  static Future<void> submitReview({
    required String submissionId,
    required String status, // 'approved', 'rejected', 'needs_revision'
    String? feedback,
    required int rating,
    required List<String> issues,
  }) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('User must be logged in');

    try {
      final review = LessonReview(
        id: '',
        submissionId: submissionId,
        reviewerId: user.uid,
        reviewerName: user.displayName ?? 'Anonymous',
        status: status,
        feedback: feedback,
        rating: rating,
        issues: issues,
        createdAt: DateTime.now(),
      );

      await _firestore
          .collection('lesson_reviews')
          .add(review.toFirestore());

      // Update submission status
      await _firestore
          .collection('lesson_submissions')
          .doc(submissionId)
          .update({
        'status': status,
        'rejectionReason': status == 'rejected' ? feedback : null,
        'reviewerIds': FieldValue.arrayUnion([user.uid]),
        'updatedAt': Timestamp.now(),
      });

      // If approved, convert to official lesson
      if (status == 'approved') {
        await _convertSubmissionToLesson(submissionId);
      }
    } catch (e) {
      throw Exception('Failed to submit review: $e');
    }
  }

  /// Convert approved submission to official lesson
  static Future<void> _convertSubmissionToLesson(String submissionId) async {
    try {
      final submission = await getSubmission(submissionId);
      if (submission == null) throw Exception('Submission not found');

      // Create lesson document
      final lessonData = {
        'title': submission.title,
        'description': submission.description,
        'contentMarkdown': submission.contentMarkdown,
        'type': submission.type,
        'difficulty': submission.difficulty,
        'tags': submission.tags,
        'ideTemplate': submission.ideTemplate,
        'ideTests': submission.ideTests,
        'quizData': submission.quizData,
        'xpReward': submission.xpReward,
        'durationMinutes': submission.durationMinutes,
        'authorId': submission.authorId,
        'authorName': submission.authorName,
        'isCommunityCreated': true,
        'createdAt': Timestamp.now(),
        'updatedAt': Timestamp.now(),
      };

      await _firestore
          .collection('lessons')
          .add(lessonData);

      // Award XP to the author
      await _awardSubmissionXp(submission.authorId, 100);
    } catch (e) {
      throw Exception('Failed to convert submission to lesson: $e');
    }
  }

  /// Award XP to lesson submission author
  static Future<void> _awardSubmissionXp(String authorId, int xp) async {
    try {
      await _firestore
          .collection('users')
          .doc(authorId)
          .update({
        'xp': FieldValue.increment(xp),
        'lastUpdated': Timestamp.now(),
      });
    } catch (e) {
      print('Failed to award XP: $e');
    }
  }

  /// Get user's lesson submissions
  static Future<List<LessonSubmission>> getUserSubmissions(String userId) async {
    try {
      final snapshot = await _firestore
          .collection('lesson_submissions')
          .where('authorId', isEqualTo: userId)
          .get();

      final submissions = snapshot.docs
          .map((doc) => LessonSubmission.fromFirestore(doc))
          .toList();
      
      // Sort by createdAt in memory to avoid needing composite index
      submissions.sort((a, b) => b.createdAt.compareTo(a.createdAt));

      return submissions;
    } catch (e) {
      throw Exception('Failed to get user submissions: $e');
    }
  }

  /// Get trending lesson submissionsxw
  static Future<List<LessonSubmission>> getTrendingSubmissions({
    int limit = 10,
  }) async {
    try {
      final snapshot = await _firestore
          .collection('lesson_submissions')
          .where('status', isEqualTo: 'pending_review')
          .orderBy('upvotes', descending: true)
          .limit(limit)
          .get();

      return snapshot.docs
          .map((doc) => LessonSubmission.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw Exception('Failed to get trending submissions: $e');
    }
  }

  /// Get lesson submission statistics
  static Future<Map<String, dynamic>> getSubmissionStats() async {
    try {
      final snapshot = await _firestore
          .collection('lesson_submissions')
          .get();

      final submissions = snapshot.docs
          .map((doc) => LessonSubmission.fromFirestore(doc))
          .toList();

      final stats = {
        'total': submissions.length,
        'pending': submissions.where((s) => s.status == 'pending_review').length,
        'approved': submissions.where((s) => s.status == 'approved').length,
        'rejected': submissions.where((s) => s.status == 'rejected').length,
        'under_review': submissions.where((s) => s.status == 'under_review').length,
      };

      return stats;
    } catch (e) {
      throw Exception('Failed to get submission stats: $e');
    }
  }

  /// Check if user can submit lessons (level requirement)
  static Future<bool> canUserSubmitLessons(String userId) async {
    try {
      final userDoc = await _firestore
          .collection('users')
          .doc(userId)
          .get();

      if (!userDoc.exists) return false;

      final data = userDoc.data()!;
      final level = data['level'] as int? ?? 1;
      final completedLessons = (data['completedLessons'] as List?)?.length ?? 0;

      // Require level 3+ and 5+ completed lessons
      return level >= 3 && completedLessons >= 5;
    } catch (e) {
      return false;
    }
  }
}
