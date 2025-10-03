import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/firestore_schema.dart';
import 'cloud_functions_service.dart';

/// Service for managing XP, levels, and streaks
class XpLevelService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Award XP to user
  static Future<void> awardXp({
    required int amount,
    required String reason,
    String? lessonId,
    String? challengeId,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw Exception('User not authenticated');

    try {
      // Use Cloud Function for server-side XP awarding
      await CloudFunctionsService.awardXp(
        amount: amount,
        reason: reason,
      );
    } catch (e) {
      throw Exception('Failed to award XP: $e');
    }
  }

  /// Update user's last active time and streak
  static Future<void> updateLastActive() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      final userDoc = _firestore.collection(FirestoreSchema.users).doc(user.uid);
      final docSnapshot = await userDoc.get();

      if (docSnapshot.exists) {
        final data = docSnapshot.data() as Map<String, dynamic>;
        final lastActiveAt = (data['lastActiveAt'] as Timestamp).toDate();
        final now = DateTime.now();
        
        // Calculate streak
        final daysDifference = now.difference(lastActiveAt).inDays;
        int currentStreak = data['streak']?['currentStreak'] ?? 0;

        if (daysDifference == 1) {
          // Consecutive day - increment streak
          currentStreak += 1;
        } else if (daysDifference > 1) {
          // Streak broken - reset to 1
          currentStreak = 1;
        }
        // If daysDifference == 0, it's the same day, keep current streak

        await userDoc.update({
          'lastActiveAt': Timestamp.fromDate(now),
          'streak.currentStreak': currentStreak,
          'streak.lastActiveAt': Timestamp.fromDate(now),
        });
      }
    } catch (e) {
      print('Failed to update last active: $e');
    }
  }

  /// Complete a lesson and award XP
  static Future<void> completeLesson({
    required String lessonId,
    required int xpReward,
  }) async {
    await awardXp(
      amount: xpReward,
      reason: 'lesson_completion',
      lessonId: lessonId,
    );
  }

  /// Complete a quiz and award XP based on score
  static Future<void> completeQuiz({
    required String quizId,
    required int score,
    required int maxScore,
  }) async {
    // Award XP based on percentage score
    final percentage = (score / maxScore * 100).round();
    int xpReward;

    if (percentage >= 90) {
      xpReward = 50; // Perfect score
    } else if (percentage >= 70) {
      xpReward = 35; // Good score
    } else if (percentage >= 50) {
      xpReward = 20; // Passing score
    } else {
      xpReward = 5; // Attempt bonus
    }

    await awardXp(
      amount: xpReward,
      reason: 'quiz_completion',
    );
  }

  /// Complete an IDE challenge and award XP
  static Future<void> completeIdeChallenge({
    required String challengeId,
    required bool testsPassed,
    required int score,
  }) async {
    int xpReward;

    if (testsPassed) {
      if (score >= 90) {
        xpReward = 100; // Excellent
      } else if (score >= 70) {
        xpReward = 75; // Good
      } else {
        xpReward = 50; // Passed
      }
    } else {
      xpReward = 10; // Attempt bonus
    }

    await awardXp(
      amount: xpReward,
      reason: 'ide_challenge_completion',
    );
  }

  /// Get user's current level info
  static Future<Map<String, dynamic>> getUserLevelInfo() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw Exception('User not authenticated');

    try {
      final doc = await _firestore
          .collection(FirestoreSchema.users)
          .doc(user.uid)
          .get();

      if (!doc.exists) throw Exception('User document not found');

      final data = doc.data() as Map<String, dynamic>;
      final xp = data['xp'] ?? 0;
      final level = data['level'] ?? 1;
      final streak = data['streak']?['currentStreak'] ?? 0;

      final nextLevelXp = XpLevelSystem.xpForNextLevel(level);
      final currentLevelXp = XpLevelSystem.xpForNextLevel(level - 1);
      final progress = ((xp - currentLevelXp) / (nextLevelXp - currentLevelXp) * 100).clamp(0, 100);

      return {
        'xp': xp,
        'level': level,
        'levelTitle': XpLevelSystem.getLevelTitle(level),
        'streak': streak,
        'streakBonus': XpLevelSystem.calculateStreakBonus(streak),
        'nextLevelXp': nextLevelXp,
        'currentLevelXp': currentLevelXp,
        'progress': progress,
      };
    } catch (e) {
      throw Exception('Failed to get user level info: $e');
    }
  }

  /// Get leaderboard data
  static Future<List<Map<String, dynamic>>> getLeaderboard({
    int limit = 50,
    String period = 'week',
  }) async {
    try {
      return await CloudFunctionsService.getLeaderboards(
        limit: limit,
        period: period,
      );
    } catch (e) {
      throw Exception('Failed to get leaderboard: $e');
    }
  }

  /// Calculate XP requirements for levels
  static Map<String, int> getLevelRequirements() {
    final requirements = <String, int>{};
    
    for (int level = 1; level <= 20; level++) {
      requirements['level_$level'] = XpLevelSystem.xpForNextLevel(level);
    }
    
    return requirements;
  }

  /// Get available badges
  static List<String> getAvailableBadges() {
    return [
      'first_lesson',
      'first_quiz',
      'first_ide_challenge',
      'streak_7',
      'streak_30',
      'level_5',
      'level_10',
      'level_20',
      'perfect_quiz',
      'perfect_ide',
      'early_adopter',
    ];
  }

  /// Check if user should receive a badge
  static Future<List<String>> checkForNewBadges() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return [];

    try {
      final doc = await _firestore
          .collection(FirestoreSchema.users)
          .doc(user.uid)
          .get();

      if (!doc.exists) return [];

      final data = doc.data() as Map<String, dynamic>;
      final currentBadges = List<String>.from(data['badges'] ?? []);
      final level = data['level'] ?? 1;
      final streak = data['streak']?['currentStreak'] ?? 0;

      final newBadges = <String>[];

      // Check for level badges
      if (level >= 5 && !currentBadges.contains('level_5')) {
        newBadges.add('level_5');
      }
      if (level >= 10 && !currentBadges.contains('level_10')) {
        newBadges.add('level_10');
      }
      if (level >= 20 && !currentBadges.contains('level_20')) {
        newBadges.add('level_20');
      }

      // Check for streak badges
      if (streak >= 7 && !currentBadges.contains('streak_7')) {
        newBadges.add('streak_7');
      }
      if (streak >= 30 && !currentBadges.contains('streak_30')) {
        newBadges.add('streak_30');
      }

      // Award new badges
      if (newBadges.isNotEmpty) {
        final updatedBadges = [...currentBadges, ...newBadges];
        await _firestore.collection(FirestoreSchema.users).doc(user.uid).update({
          'badges': updatedBadges,
        });
      }

      return newBadges;
    } catch (e) {
      print('Failed to check for new badges: $e');
      return [];
    }
  }
}
