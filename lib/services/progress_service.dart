import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/firestore_schema.dart';

/// Service for managing real-time user progress and streaks
class ProgressService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Get real-time user progress data
  static Future<Map<String, dynamic>> getUserProgress() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw Exception('User not authenticated');

    try {
      final doc = await _firestore
          .collection(FirestoreSchema.users)
          .doc(user.uid)
          .get();

      if (!doc.exists) {
        // Create new user document with default values
        await _createNewUserDocument(user.uid, user.email ?? '');
        return _getDefaultProgress();
      }

      final data = doc.data() as Map<String, dynamic>;
      final streak = data['streak'] as Map<String, dynamic>? ?? {};
      final stats = data['stats'] as Map<String, dynamic>? ?? {};

      return {
        'xp': data['xp'] ?? 0,
        'level': data['level'] ?? 1,
        'streak': streak['currentStreak'] ?? 0,
        'lastActiveAt': (streak['lastActiveAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
        'completedLessons': List<String>.from(data['completedLessons'] ?? []),
        'completedChallenges': List<String>.from(data['completedChallenges'] ?? []),
        'stats': {
          'lessonsCompleted': stats['lessonsCompleted'] ?? 0,
          'challengesCompleted': stats['challengesCompleted'] ?? 0,
          'totalXpEarned': stats['totalXpEarned'] ?? 0,
          'currentStreak': streak['currentStreak'] ?? 0,
          'longestStreak': streak['longestStreak'] ?? 0,
        },
      };
    } catch (e) {
      throw Exception('Failed to get user progress: $e');
    }
  }

  /// Update user's daily activity and streak
  static Future<void> updateDailyActivity() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      final userDoc = _firestore.collection(FirestoreSchema.users).doc(user.uid);
      final docSnapshot = await userDoc.get();

      if (!docSnapshot.exists) {
        await _createNewUserDocument(user.uid, user.email ?? '');
        return;
      }

      final data = docSnapshot.data() as Map<String, dynamic>;
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      
      final streak = data['streak'] as Map<String, dynamic>? ?? {};
      final lastActiveAt = (streak['lastActiveAt'] as Timestamp?)?.toDate();
      final currentStreak = streak['currentStreak'] ?? 0;
      final longestStreak = streak['longestStreak'] ?? 0;

      int newStreak = currentStreak;
      
      if (lastActiveAt != null) {
        final lastActiveDate = DateTime(lastActiveAt.year, lastActiveAt.month, lastActiveAt.day);
        final daysDifference = today.difference(lastActiveDate).inDays;

        if (daysDifference == 1) {
          // Consecutive day - increment streak
          newStreak = currentStreak + 1;
        } else if (daysDifference > 1) {
          // Streak broken - reset to 1
          newStreak = 1;
        }
        // If daysDifference == 0, it's the same day, keep current streak
      } else {
        // First time - start streak
        newStreak = 1;
      }

      final newLongestStreak = newStreak > longestStreak ? newStreak : longestStreak;

      await userDoc.update({
        'streak.currentStreak': newStreak,
        'streak.longestStreak': newLongestStreak,
        'streak.lastActiveAt': Timestamp.fromDate(now),
        'lastActiveAt': Timestamp.fromDate(now),
      });
    } catch (e) {
      print('Failed to update daily activity: $e');
    }
  }

  /// Complete today's task
  static Future<void> completeTodaysTask() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw Exception('User not authenticated');

    try {
      final userDoc = _firestore.collection(FirestoreSchema.users).doc(user.uid);
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      
      // Check if task was already completed today
      final docSnapshot = await userDoc.get();
      if (docSnapshot.exists) {
        final data = docSnapshot.data() as Map<String, dynamic>;
        final lastTaskCompletion = (data['lastTaskCompletion'] as Timestamp?)?.toDate();
        
        if (lastTaskCompletion != null) {
          final lastCompletionDate = DateTime(
            lastTaskCompletion.year, 
            lastTaskCompletion.month, 
            lastTaskCompletion.day
          );
          
          if (lastCompletionDate.isAtSameMomentAs(today)) {
            throw Exception('Task already completed today');
          }
        }
      }

      // Award XP and update completion
      await userDoc.update({
        'xp': FieldValue.increment(50), // Daily task bonus
        'lastTaskCompletion': Timestamp.fromDate(now),
        'stats.totalXpEarned': FieldValue.increment(50),
      });

      // Check for level up
      await _checkLevelUp(user.uid);
    } catch (e) {
      throw Exception('Failed to complete today\'s task: $e');
    }
  }

  /// Check if user should level up
  static Future<void> _checkLevelUp(String userId) async {
    try {
      final doc = await _firestore.collection(FirestoreSchema.users).doc(userId).get();
      if (!doc.exists) return;

      final data = doc.data() as Map<String, dynamic>;
      final currentXp = data['xp'] ?? 0;
      final currentLevel = data['level'] ?? 1;

      // Calculate required XP for next level
      final nextLevelXp = _calculateXpForLevel(currentLevel + 1);
      
      if (currentXp >= nextLevelXp) {
        await _firestore.collection(FirestoreSchema.users).doc(userId).update({
          'level': currentLevel + 1,
        });
      }
    } catch (e) {
      print('Failed to check level up: $e');
    }
  }

  /// Calculate XP required for a specific level
  static int _calculateXpForLevel(int level) {
    // Exponential growth: level 1 = 0 XP, level 2 = 100 XP, level 3 = 300 XP, etc.
    if (level <= 1) return 0;
    return (level - 1) * 100 + ((level - 2) * (level - 1) * 50);
  }

  /// Create new user document with default values
  static Future<void> _createNewUserDocument(String uid, String email) async {
    final now = DateTime.now();
    await _firestore.collection(FirestoreSchema.users).doc(uid).set({
      'email': email,
      'xp': 0,
      'level': 1,
      'streak': {
        'currentStreak': 0,
        'longestStreak': 0,
        'lastActiveAt': Timestamp.fromDate(now),
      },
      'stats': {
        'lessonsCompleted': 0,
        'challengesCompleted': 0,
        'totalXpEarned': 0,
      },
      'completedLessons': [],
      'completedChallenges': [],
      'badges': [],
      'preferences': {},
      'createdAt': Timestamp.fromDate(now),
      'lastActiveAt': Timestamp.fromDate(now),
    });
  }

  /// Get default progress for new users
  static Map<String, dynamic> _getDefaultProgress() {
    return {
      'xp': 0,
      'level': 1,
      'streak': 0,
      'lastActiveAt': DateTime.now(),
      'completedLessons': [],
      'completedChallenges': [],
      'stats': {
        'lessonsCompleted': 0,
        'challengesCompleted': 0,
        'totalXpEarned': 0,
        'currentStreak': 0,
        'longestStreak': 0,
      },
    };
  }

  /// Get level title based on level
  static String getLevelTitle(int level) {
    if (level < 5) return 'Rust Rookie';
    if (level < 10) return 'Solana Student';
    if (level < 15) return 'Blockchain Builder';
    if (level < 20) return 'DeFi Developer';
    return 'Web3 Wizard';
  }

  /// Get user's display name
  static String getUserDisplayName() {
    final user = FirebaseAuth.instance.currentUser;
    if (user?.displayName != null && user!.displayName!.isNotEmpty) {
      return user.displayName!;
    }
    return 'Cadet'; // Default name for new users
  }

  /// Check if user has completed task today
  static Future<bool> hasCompletedTaskToday() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return false;

    try {
      final doc = await _firestore.collection(FirestoreSchema.users).doc(user.uid).get();
      if (!doc.exists) return false;

      final data = doc.data() as Map<String, dynamic>;
      final lastTaskCompletion = (data['lastTaskCompletion'] as Timestamp?)?.toDate();
      
      if (lastTaskCompletion == null) return false;

      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final lastCompletionDate = DateTime(
        lastTaskCompletion.year, 
        lastTaskCompletion.month, 
        lastTaskCompletion.day
      );

      return lastCompletionDate.isAtSameMomentAs(today);
    } catch (e) {
      return false;
    }
  }
}
