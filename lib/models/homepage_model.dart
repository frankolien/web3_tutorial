import 'package:web3_tutorial/models/user_model.dart';

/// Model for progress statistics
class ProgressStats {
  final int xp;
  final int lessonsCompleted;
  final int challengesCompleted;

  const ProgressStats({
    required this.xp,
    required this.lessonsCompleted,
    required this.challengesCompleted,
  });

  factory ProgressStats.fromUserModel(UserModel? user) {
    return ProgressStats(
      xp: user?.xp ?? 120,
      lessonsCompleted: user?.completedLessons.length ?? 2,
      challengesCompleted: user?.completedChallenges.length ?? 1,
    );
  }

  factory ProgressStats.fromProgressData(Map<String, dynamic> progress) {
    final stats = progress['stats'] as Map<String, dynamic>? ?? {};
    return ProgressStats(
      xp: progress['xp'] ?? 0,
      lessonsCompleted: stats['lessonsCompleted'] ?? 0,
      challengesCompleted: stats['challengesCompleted'] ?? 0,
    );
  }

  ProgressStats copyWith({
    int? xp,
    int? lessonsCompleted,
    int? challengesCompleted,
  }) {
    return ProgressStats(
      xp: xp ?? this.xp,
      lessonsCompleted: lessonsCompleted ?? this.lessonsCompleted,
      challengesCompleted: challengesCompleted ?? this.challengesCompleted,
    );
  }
}

/// Model for lesson data
class Lesson {
  final String id;
  final String title;
  final String description;
  final int xpReward;
  final int durationMinutes;
  final String difficulty;
  final String difficultyColor;
  final bool isCompleted;
  final String? imageUrl;

  const Lesson({
    required this.id,
    required this.title,
    required this.description,
    required this.xpReward,
    required this.durationMinutes,
    required this.difficulty,
    required this.difficultyColor,
    this.isCompleted = false,
    this.imageUrl,
  });

  factory Lesson.fromJson(Map<String, dynamic> json) {
    return Lesson(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      xpReward: json['xpReward'] as int,
      durationMinutes: json['durationMinutes'] as int,
      difficulty: json['difficulty'] as String,
      difficultyColor: json['difficultyColor'] as String,
      isCompleted: json['isCompleted'] as bool? ?? false,
      imageUrl: json['imageUrl'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'xpReward': xpReward,
      'durationMinutes': durationMinutes,
      'difficulty': difficulty,
      'difficultyColor': difficultyColor,
      'isCompleted': isCompleted,
      'imageUrl': imageUrl,
    };
  }

  Lesson copyWith({
    String? id,
    String? title,
    String? description,
    int? xpReward,
    int? durationMinutes,
    String? difficulty,
    String? difficultyColor,
    bool? isCompleted,
    String? imageUrl,
  }) {
    return Lesson(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      xpReward: xpReward ?? this.xpReward,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      difficulty: difficulty ?? this.difficulty,
      difficultyColor: difficultyColor ?? this.difficultyColor,
      isCompleted: isCompleted ?? this.isCompleted,
      imageUrl: imageUrl ?? this.imageUrl,
    );
  }
}

/// Model for challenge data
class Challenge {
  final String id;
  final String title;
  final String description;
  final String difficulty;
  final String difficultyColor;
  final bool isCompleted;
  final int xpReward;
  final String? imageUrl;

  const Challenge({
    required this.id,
    required this.title,
    required this.description,
    required this.difficulty,
    required this.difficultyColor,
    this.isCompleted = false,
    required this.xpReward,
    this.imageUrl,
  });

  factory Challenge.fromJson(Map<String, dynamic> json) {
    return Challenge(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      difficulty: json['difficulty'] as String,
      difficultyColor: json['difficultyColor'] as String,
      isCompleted: json['isCompleted'] as bool? ?? false,
      xpReward: json['xpReward'] as int,
      imageUrl: json['imageUrl'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'difficulty': difficulty,
      'difficultyColor': difficultyColor,
      'isCompleted': isCompleted,
      'xpReward': xpReward,
      'imageUrl': imageUrl,
    };
  }

  Challenge copyWith({
    String? id,
    String? title,
    String? description,
    String? difficulty,
    String? difficultyColor,
    bool? isCompleted,
    int? xpReward,
    String? imageUrl,
  }) {
    return Challenge(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      difficulty: difficulty ?? this.difficulty,
      difficultyColor: difficultyColor ?? this.difficultyColor,
      isCompleted: isCompleted ?? this.isCompleted,
      xpReward: xpReward ?? this.xpReward,
      imageUrl: imageUrl ?? this.imageUrl,
    );
  }
}

/// Model for homepage data
class HomepageData {
  final UserModel? user;
  final ProgressStats progressStats;
  final List<Lesson> availableLessons;
  final List<Challenge> todaysChallenges;
  final int currentStreak;
  final DateTime lastUpdated;

  const HomepageData({
    required this.user,
    required this.progressStats,
    required this.availableLessons,
    required this.todaysChallenges,
    required this.currentStreak,
    required this.lastUpdated,
  });

  factory HomepageData.initial() {
    return HomepageData(
      user: null,
      progressStats: const ProgressStats(
        xp: 0,
        lessonsCompleted: 0,
        challengesCompleted: 0,
      ),
      availableLessons: _getInitialLessons(),
      todaysChallenges: _getInitialChallenges(),
      currentStreak: 0,
      lastUpdated: DateTime.now(),
    );
  }

  static List<Lesson> _getInitialLessons() {
    return [
      const Lesson(
        id: 'accounts-types',
        title: 'Accounts Types',
        description: 'Understand the account model and program execution on Solana',
        xpReward: 50,
        durationMinutes: 15,
        difficulty: 'Beginner',
        difficultyColor: '#10B981',
      ),
    ];
  }

  static List<Challenge> _getInitialChallenges() {
    return [
      const Challenge(
        id: 'hello-solana-world',
        title: 'Hello Solana World',
        description: 'Write your first Solana program and deploy it to the blockchain',
        difficulty: 'Beginner',
        difficultyColor: '#10B981',
        xpReward: 100,
      ),
    ];
  }

  HomepageData copyWith({
    UserModel? user,
    ProgressStats? progressStats,
    List<Lesson>? availableLessons,
    List<Challenge>? todaysChallenges,
    int? currentStreak,
    DateTime? lastUpdated,
  }) {
    return HomepageData(
      user: user ?? this.user,
      progressStats: progressStats ?? this.progressStats,
      availableLessons: availableLessons ?? this.availableLessons,
      todaysChallenges: todaysChallenges ?? this.todaysChallenges,
      currentStreak: currentStreak ?? this.currentStreak,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }
}
