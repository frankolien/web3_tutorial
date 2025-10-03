import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/firebase_service.dart';
import 'auth_provider.dart';

// User progress provider
final userProgressProvider = StreamProvider<Map<String, dynamic>>((ref) {
  final currentUser = FirebaseService.currentUser;
  
  if (currentUser == null) {
    return Stream.value({});
  }

  return FirebaseService.userProgress
      .doc(currentUser.uid)
      .snapshots()
      .map((doc) {
        if (doc.exists) {
          return doc.data() as Map<String, dynamic>;
        }
        return {};
      });
});

// User XP provider
final userXPProvider = Provider<int>((ref) {
  final userModel = ref.watch(userModelProvider);
  return userModel.when(
    data: (user) => user?.xp ?? 0,
    loading: () => 0,
    error: (_, __) => 0,
  );
});

// User level provider
final userLevelProvider = Provider<int>((ref) {
  final userModel = ref.watch(userModelProvider);
  return userModel.when(
    data: (user) => user?.level ?? 1,
    loading: () => 1,
    error: (_, __) => 1,
  );
});

// User streak provider
final userStreakProvider = Provider<int>((ref) {
  final userModel = ref.watch(userModelProvider);
  return userModel.when(
    data: (user) => user?.streak ?? 0,
    loading: () => 0,
    error: (_, __) => 0,
  );
});

// Completed lessons provider
final completedLessonsProvider = Provider<List<String>>((ref) {
  final userModel = ref.watch(userModelProvider);
  return userModel.when(
    data: (user) => user?.completedLessons ?? [],
    loading: () => [],
    error: (_, __) => [],
  );
});

// Completed challenges provider
final completedChallengesProvider = Provider<List<String>>((ref) {
  final userModel = ref.watch(userModelProvider);
  return userModel.when(
    data: (user) => user?.completedChallenges ?? [],
    loading: () => [],
    error: (_, __) => [],
  );
});

// User service provider
final userServiceProvider = Provider<UserService>((ref) {
  return UserService();
});

class UserService {
  // Update user XP
  Future<void> updateXP(int xp) async {
    final currentUser = FirebaseService.currentUser;
    if (currentUser == null) return;

    final userDoc = FirebaseService.users.doc(currentUser.uid);
    final docSnapshot = await userDoc.get();

    if (docSnapshot.exists) {
      final data = docSnapshot.data() as Map<String, dynamic>;
      final currentXP = data['xp'] ?? 0;
      final newXP = currentXP + xp;
      final newLevel = _calculateLevel(newXP);

      await userDoc.update({
        'xp': newXP,
        'level': newLevel,
        'lastActive': DateTime.now(),
      });
    }
  }

  // Update user streak
  Future<void> updateStreak() async {
    final currentUser = FirebaseService.currentUser;
    if (currentUser == null) return;

    final userDoc = FirebaseService.users.doc(currentUser.uid);
    final docSnapshot = await userDoc.get();

    if (docSnapshot.exists) {
      final data = docSnapshot.data() as Map<String, dynamic>;
      final lastActive = (data['lastActive'] as Timestamp).toDate();
      final now = DateTime.now();
      final daysDifference = now.difference(lastActive).inDays;

      int newStreak = data['streak'] ?? 0;

      if (daysDifference == 1) {
        // Consecutive day
        newStreak += 1;
      } else if (daysDifference > 1) {
        // Streak broken
        newStreak = 1;
      }
      // If daysDifference == 0, it's the same day, keep current streak

      await userDoc.update({
        'streak': newStreak,
        'lastActive': now,
      });
    }
  }

  // Mark lesson as completed
  Future<void> completeLesson(String lessonId) async {
    final currentUser = FirebaseService.currentUser;
    if (currentUser == null) return;

    final userDoc = FirebaseService.users.doc(currentUser.uid);
    final docSnapshot = await userDoc.get();

    if (docSnapshot.exists) {
      final data = docSnapshot.data() as Map<String, dynamic>;
      final completedLessons = List<String>.from(data['completedLessons'] ?? []);
      
      if (!completedLessons.contains(lessonId)) {
        completedLessons.add(lessonId);
        
        await userDoc.update({
          'completedLessons': completedLessons,
          'lastActive': DateTime.now(),
        });

        // Award XP for completing lesson
        await updateXP(50);
      }
    }
  }

  // Mark challenge as completed
  Future<void> completeChallenge(String challengeId) async {
    final currentUser = FirebaseService.currentUser;
    if (currentUser == null) return;

    final userDoc = FirebaseService.users.doc(currentUser.uid);
    final docSnapshot = await userDoc.get();

    if (docSnapshot.exists) {
      final data = docSnapshot.data() as Map<String, dynamic>;
      final completedChallenges = List<String>.from(data['completedChallenges'] ?? []);
      
      if (!completedChallenges.contains(challengeId)) {
        completedChallenges.add(challengeId);
        
        await userDoc.update({
          'completedChallenges': completedChallenges,
          'lastActive': DateTime.now(),
        });

        // Award XP for completing challenge
        await updateXP(100);
      }
    }
  }

  // Update user preferences
  Future<void> updatePreferences(Map<String, dynamic> preferences) async {
    final currentUser = FirebaseService.currentUser;
    if (currentUser == null) return;

    await FirebaseService.users.doc(currentUser.uid).update({
      'preferences': preferences,
      'lastActive': DateTime.now(),
    });
  }

  // Calculate level based on XP
  int _calculateLevel(int xp) {
    // Level formula: every 1000 XP = 1 level
    return (xp / 1000).floor() + 1;
  }

  // Get user statistics
  Future<Map<String, dynamic>> getUserStats() async {
    final currentUser = FirebaseService.currentUser;
    if (currentUser == null) return {};

    final userDoc = await FirebaseService.users.doc(currentUser.uid).get();
    if (!userDoc.exists) return {};

    final data = userDoc.data() as Map<String, dynamic>;
    return {
      'xp': data['xp'] ?? 0,
      'level': data['level'] ?? 1,
      'streak': data['streak'] ?? 0,
      'completedLessons': (data['completedLessons'] as List).length,
      'completedChallenges': (data['completedChallenges'] as List).length,
    };
  }
}
