import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/homepage_model.dart';
import '../services/lesson_service.dart';
import '../services/progress_service.dart';
import 'auth_provider.dart';

/// Provider for real-time user progress
final userProgressProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  return await ProgressService.getUserProgress();
});

/// Provider for homepage data
final homepageDataProvider = Provider<HomepageData>((ref) {
  final userModel = ref.watch(userModelProvider);
  final progressAsync = ref.watch(userProgressProvider);
  
  return userModel.when(
    data: (user) {
      return progressAsync.when(
        data: (progress) => HomepageData(
          user: user,
          progressStats: ProgressStats.fromProgressData(progress),
          availableLessons: _getAvailableLessons(),
          todaysChallenges: _getTodaysChallenges(),
          currentStreak: progress['streak'] ?? 0,
          lastUpdated: DateTime.now(),
        ),
        loading: () => HomepageData.initial(),
        error: (_, __) => HomepageData.initial(),
      );
    },
    loading: () => HomepageData.initial(),
    error: (_, __) => HomepageData.initial(),
  );
});

/// Provider for progress statistics
final progressStatsProvider = Provider<ProgressStats>((ref) {
  final homepageData = ref.watch(homepageDataProvider);
  return homepageData.progressStats;
});

/// Provider for available lessons
final availableLessonsProvider = Provider<List<Lesson>>((ref) {
  final homepageData = ref.watch(homepageDataProvider);
  return homepageData.availableLessons;
});

/// Provider for today's challenges
final todaysChallengesProvider = Provider<List<Challenge>>((ref) {
  final homepageData = ref.watch(homepageDataProvider);
  return homepageData.todaysChallenges;
});

/// Provider for current streak
final currentStreakProvider = Provider<int>((ref) {
  final homepageData = ref.watch(homepageDataProvider);
  return homepageData.currentStreak;
});

/// Provider for user level and title
final userLevelProvider = Provider<String>((ref) {
  final progressAsync = ref.watch(userProgressProvider);
  return progressAsync.when(
    data: (progress) {
      final level = progress['level'] ?? 1;
      return 'Level $level • ${ProgressService.getLevelTitle(level)}';
    },
    loading: () => 'Level 1 • Rust Rookie',
    error: (_, __) => 'Level 1 • Rust Rookie',
  );
});

/// Provider for user display name
final userDisplayNameProvider = Provider<String>((ref) {
  return ProgressService.getUserDisplayName();
});

/// Provider for task completion status
final taskCompletionProvider = FutureProvider<bool>((ref) async {
  return await ProgressService.hasCompletedTaskToday();
});

/// Provider for current date
final currentDateProvider = Provider<String>((ref) {
  final now = DateTime.now();
  final weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
  
  final weekday = weekdays[now.weekday - 1];
  final month = months[now.month - 1];
  final day = now.day;
  
  return '$weekday, $month $day';
});

/// Business logic methods
class HomepageService {
  /// Complete a lesson and update progress
  static Future<void> completeLesson(String lessonId) async {
    // TODO: Implement lesson completion logic
    // This would typically:
    // 1. Mark lesson as completed in database
    // 2. Award XP to user
    // 3. Update user progress
    // 4. Refresh homepage data
  }

  /// Start a challenge
  static Future<void> startChallenge(String challengeId) async {
    // TODO: Implement challenge start logic
    // This would typically:
    // 1. Navigate to challenge screen
    // 2. Initialize challenge state
    // 3. Start timer if applicable
  }

  /// Complete today's task
  static Future<void> completeTodaysTask() async {
    await ProgressService.completeTodaysTask();
  }

  /// Get user's current level title
  static String getLevelTitle(int level) {
    if (level < 5) return 'Rust Rookie';
    if (level < 10) return 'Solana Student';
    if (level < 15) return 'Blockchain Builder';
    if (level < 20) return 'DeFi Developer';
    return 'Web3 Wizard';
  }

  /// Get difficulty color
  static String getDifficultyColor(String difficulty) {
    switch (difficulty.toLowerCase()) {
      case 'beginner':
        return '#10B981';
      case 'intermediate':
        return '#F59E0B';
      case 'advanced':
        return '#EF4444';
      default:
        return '#10B981';
    }
  }
}

/// Helper functions for data
List<Lesson> _getAvailableLessons() {
  final lessonDocuments = LessonService.getSampleLessons();
  
  return lessonDocuments.map((doc) => Lesson(
    id: doc.id,
    title: doc.title,
    description: doc.description,
    xpReward: doc.xpReward,
    durationMinutes: doc.durationMinutes,
    difficulty: doc.difficulty,
    difficultyColor: doc.difficultyColor,
  )).toList();
}

List<Challenge> _getTodaysChallenges() {
  return [
    const Challenge(
      id: 'hello-solana-world',
      title: 'Hello Solana World',
      description: 'Write your first Solana program and deploy it to the blockchain',
      difficulty: 'Beginner',
      difficultyColor: '#10B981',
      xpReward: 100,
    ),
    const Challenge(
      id: 'token-transfer',
      title: 'Token Transfer Challenge',
      description: 'Create a program that transfers tokens between accounts',
      difficulty: 'Intermediate',
      difficultyColor: '#F59E0B',
      xpReward: 150,
    ),
  ];
}
