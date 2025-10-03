import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:math';

/// Model for individual lessons with content
class DetailedLessonDocument {
  final String id;
  final String title;
  final String description;
  final String content; // Markdown content
  final String type; // 'read', 'quiz', 'ide'
  final String? ideTemplate; // Starter code for IDE lessons
  final int xpReward;
  final int durationMinutes;
  final String difficulty;
  final String difficultyColor;
  final List<String> prerequisites;
  final List<String> tags;
  final DateTime createdAt;
  final DateTime updatedAt;

  const DetailedLessonDocument({
    required this.id,
    required this.title,
    required this.description,
    required this.content,
    required this.type,
    this.ideTemplate,
    required this.xpReward,
    required this.durationMinutes,
    required this.difficulty,
    required this.difficultyColor,
    this.prerequisites = const [],
    this.tags = const [],
    required this.createdAt,
    required this.updatedAt,
  });

  factory DetailedLessonDocument.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return DetailedLessonDocument(
      id: doc.id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      content: data['content'] ?? '',
      type: data['type'] ?? 'read',
      ideTemplate: data['ideTemplate'],
      xpReward: data['xpReward'] ?? 50,
      durationMinutes: data['durationMinutes'] ?? 15,
      difficulty: data['difficulty'] ?? 'Beginner',
      difficultyColor: data['difficultyColor'] ?? '#10B981',
      prerequisites: List<String>.from(data['prerequisites'] ?? []),
      tags: List<String>.from(data['tags'] ?? []),
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'title': title,
      'description': description,
      'content': content,
      'type': type,
      'ideTemplate': ideTemplate,
      'xpReward': xpReward,
      'durationMinutes': durationMinutes,
      'difficulty': difficulty,
      'difficultyColor': difficultyColor,
      'prerequisites': prerequisites,
      'tags': tags,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  DetailedLessonDocument copyWith({
    String? id,
    String? title,
    String? description,
    String? content,
    String? type,
    String? ideTemplate,
    int? xpReward,
    int? durationMinutes,
    String? difficulty,
    String? difficultyColor,
    List<String>? prerequisites,
    List<String>? tags,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return DetailedLessonDocument(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      content: content ?? this.content,
      type: type ?? this.type,
      ideTemplate: ideTemplate ?? this.ideTemplate,
      xpReward: xpReward ?? this.xpReward,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      difficulty: difficulty ?? this.difficulty,
      difficultyColor: difficultyColor ?? this.difficultyColor,
      prerequisites: prerequisites ?? this.prerequisites,
      tags: tags ?? this.tags,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

/// Model for course learning paths
class CoursePathDocument {
  final String id;
  final String title;
  final String description;
  final int totalLessons;
  final int totalDurationMinutes;
  final String difficulty;
  final String difficultyColor;
  final double progressPercentage;
  final List<String> lessonIds;
  final DateTime createdAt;
  final DateTime updatedAt;

  const CoursePathDocument({
    required this.id,
    required this.title,
    required this.description,
    required this.totalLessons,
    required this.totalDurationMinutes,
    required this.difficulty,
    required this.difficultyColor,
    this.progressPercentage = 0.0,
    this.lessonIds = const [],
    required this.createdAt,
    required this.updatedAt,
  });

  factory CoursePathDocument.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return CoursePathDocument(
      id: doc.id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      totalLessons: data['totalLessons'] ?? 0,
      totalDurationMinutes: data['totalDurationMinutes'] ?? 0,
      difficulty: data['difficulty'] ?? 'Beginner',
      difficultyColor: data['difficultyColor'] ?? '#10B981',
      progressPercentage: (data['progressPercentage'] ?? 0.0).toDouble(),
      lessonIds: List<String>.from(data['lessonIds'] ?? []),
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'title': title,
      'description': description,
      'totalLessons': totalLessons,
      'totalDurationMinutes': totalDurationMinutes,
      'difficulty': difficulty,
      'difficultyColor': difficultyColor,
      'progressPercentage': progressPercentage,
      'lessonIds': lessonIds,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  CoursePathDocument copyWith({
    String? id,
    String? title,
    String? description,
    int? totalLessons,
    int? totalDurationMinutes,
    String? difficulty,
    String? difficultyColor,
    double? progressPercentage,
    List<String>? lessonIds,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return CoursePathDocument(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      totalLessons: totalLessons ?? this.totalLessons,
      totalDurationMinutes: totalDurationMinutes ?? this.totalDurationMinutes,
      difficulty: difficulty ?? this.difficulty,
      difficultyColor: difficultyColor ?? this.difficultyColor,
      progressPercentage: progressPercentage ?? this.progressPercentage,
      lessonIds: lessonIds ?? this.lessonIds,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Get formatted duration string
  String get formattedDuration {
    final hours = totalDurationMinutes ~/ 60;
    final minutes = totalDurationMinutes % 60;
    
    if (hours > 0 && minutes > 0) {
      return '${hours}h ${minutes}min';
    } else if (hours > 0) {
      return '${hours}h';
    } else {
      return '${minutes}min';
    }
  }

  /// Get difficulty color based on difficulty level
  static String getDifficultyColor(String difficulty) {
    switch (difficulty.toLowerCase()) {
      case 'beginner':
        return '#10B981'; // Green
      case 'intermediate':
        return '#8B5CF6'; // Purple
      case 'advanced':
        return '#F59E0B'; // Orange
      case 'expert':
        return '#EF4444'; // Red
      default:
        return '#10B981'; // Default to green
    }
  }
}

/// Firestore schema definitions following the MVP architecture
class FirestoreSchema {
  // Collection names
  static const String users = 'users';
  static const String courses = 'courses';
  static const String lessons = 'lessons';
  static const String quizzes = 'quizzes';
  static const String ideJobs = 'ideJobs';
  static const String emailOtps = 'emailOtps';
  static const String leaderboards = 'leaderboards';
}

/// User document structure
class UserDocument {
  final String uid;
  final String displayName;
  final String email;
  final String provider; // 'google', 'x', 'email'
  final DateTime createdAt;
  final int xp;
  final int level;
  final UserStreak streak;
  final Map<String, CourseProgress> progress;
  final List<String> badges;
  final int ideCredits;
  final DateTime lastActiveAt;
  final Map<String, dynamic> preferences;

  const UserDocument({
    required this.uid,
    required this.displayName,
    required this.email,
    required this.provider,
    required this.createdAt,
    this.xp = 0,
    this.level = 1,
    required this.streak,
    this.progress = const {},
    this.badges = const [],
    this.ideCredits = 10, // Free tier: 10 IDE runs
    required this.lastActiveAt,
    this.preferences = const {},
  });

  factory UserDocument.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return UserDocument(
      uid: doc.id,
      displayName: data['displayName'] ?? '',
      email: data['email'] ?? '',
      provider: data['provider'] ?? 'email',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      xp: data['xp'] ?? 0,
      level: data['level'] ?? 1,
      streak: UserStreak.fromMap(data['streak'] ?? {}),
      progress: (data['progress'] as Map<String, dynamic>? ?? {})
          .map((key, value) => MapEntry(key, CourseProgress.fromMap(value))),
      badges: List<String>.from(data['badges'] ?? []),
      ideCredits: data['ideCredits'] ?? 10,
      lastActiveAt: (data['lastActiveAt'] as Timestamp).toDate(),
      preferences: Map<String, dynamic>.from(data['preferences'] ?? {}),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'displayName': displayName,
      'email': email,
      'provider': provider,
      'createdAt': Timestamp.fromDate(createdAt),
      'xp': xp,
      'level': level,
      'streak': streak.toMap(),
      'progress': progress.map((key, value) => MapEntry(key, value.toMap())),
      'badges': badges,
      'ideCredits': ideCredits,
      'lastActiveAt': Timestamp.fromDate(lastActiveAt),
      'preferences': preferences,
    };
  }
}

/// User streak tracking
class UserStreak {
  final int currentStreak;
  final DateTime lastActiveAt;

  const UserStreak({
    required this.currentStreak,
    required this.lastActiveAt,
  });

  factory UserStreak.fromMap(Map<String, dynamic> data) {
    return UserStreak(
      currentStreak: data['currentStreak'] ?? 0,
      lastActiveAt: (data['lastActiveAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'currentStreak': currentStreak,
      'lastActiveAt': Timestamp.fromDate(lastActiveAt),
    };
  }
}

/// Course progress tracking
class CourseProgress {
  final double percentComplete;
  final String lastLessonId;
  final DateTime? completedAt;

  const CourseProgress({
    required this.percentComplete,
    required this.lastLessonId,
    this.completedAt,
  });

  factory CourseProgress.fromMap(Map<String, dynamic> data) {
    return CourseProgress(
      percentComplete: (data['percentComplete'] ?? 0.0).toDouble(),
      lastLessonId: data['lastLessonId'] ?? '',
      completedAt: data['completedAt'] != null 
          ? (data['completedAt'] as Timestamp).toDate() 
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'percentComplete': percentComplete,
      'lastLessonId': lastLessonId,
      'completedAt': completedAt != null ? Timestamp.fromDate(completedAt!) : null,
    };
  }
}

/// Course document structure
class CourseDocument {
  final String id;
  final String title;
  final String description;
  final String difficulty; // 'beginner', 'intermediate', 'advanced'
  final String coverUrl;
  final List<String> lessonIds;
  final int totalXpReward;
  final DateTime createdAt;
  final DateTime updatedAt;

  const CourseDocument({
    required this.id,
    required this.title,
    required this.description,
    required this.difficulty,
    required this.coverUrl,
    required this.lessonIds,
    required this.totalXpReward,
    required this.createdAt,
    required this.updatedAt,
  });

  factory CourseDocument.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return CourseDocument(
      id: doc.id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      difficulty: data['difficulty'] ?? 'beginner',
      coverUrl: data['coverUrl'] ?? '',
      lessonIds: List<String>.from(data['lessonIds'] ?? []),
      totalXpReward: data['totalXpReward'] ?? 0,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'title': title,
      'description': description,
      'difficulty': difficulty,
      'coverUrl': coverUrl,
      'lessonIds': lessonIds,
      'totalXpReward': totalXpReward,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }
}

/// Lesson document structure
class LessonDocument {
  final String id;
  final String courseId;
  final String title;
  final String contentMarkdown;
  final String type; // 'read', 'quiz', 'ide'
  final String? ideTemplate; // Starter code for IDE lessons
  final String? ideTests; // Test cases for IDE lessons
  final int xpReward;
  final int durationMinutes;
  final String difficulty;
  final DateTime createdAt;
  final DateTime updatedAt;

  const LessonDocument({
    required this.id,
    required this.courseId,
    required this.title,
    required this.contentMarkdown,
    required this.type,
    this.ideTemplate,
    this.ideTests,
    required this.xpReward,
    required this.durationMinutes,
    required this.difficulty,
    required this.createdAt,
    required this.updatedAt,
  });

  factory LessonDocument.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return LessonDocument(
      id: doc.id,
      courseId: data['courseId'] ?? '',
      title: data['title'] ?? '',
      contentMarkdown: data['contentMarkdown'] ?? '',
      type: data['type'] ?? 'read',
      ideTemplate: data['ideTemplate'],
      ideTests: data['ideTests'],
      xpReward: data['xpReward'] ?? 0,
      durationMinutes: data['durationMinutes'] ?? 15,
      difficulty: data['difficulty'] ?? 'beginner',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'courseId': courseId,
      'title': title,
      'contentMarkdown': contentMarkdown,
      'type': type,
      'ideTemplate': ideTemplate,
      'ideTests': ideTests,
      'xpReward': xpReward,
      'durationMinutes': durationMinutes,
      'difficulty': difficulty,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }
}

/// IDE Job document structure
class IdeJobDocument {
  final String id;
  final String uid;
  final String lessonId;
  final String status; // 'pending', 'running', 'success', 'fail'
  final DateTime createdAt;
  final DateTime? startedAt;
  final DateTime? finishedAt;
  final String? logsUrl; // Link to logs in Cloud Storage
  final IdeJobResult? result;

  const IdeJobDocument({
    required this.id,
    required this.uid,
    required this.lessonId,
    required this.status,
    required this.createdAt,
    this.startedAt,
    this.finishedAt,
    this.logsUrl,
    this.result,
  });

  factory IdeJobDocument.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return IdeJobDocument(
      id: doc.id,
      uid: data['uid'] ?? '',
      lessonId: data['lessonId'] ?? '',
      status: data['status'] ?? 'pending',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      startedAt: data['startedAt'] != null 
          ? (data['startedAt'] as Timestamp).toDate() 
          : null,
      finishedAt: data['finishedAt'] != null 
          ? (data['finishedAt'] as Timestamp).toDate() 
          : null,
      logsUrl: data['logsUrl'],
      result: data['result'] != null 
          ? IdeJobResult.fromMap(data['result']) 
          : null,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'uid': uid,
      'lessonId': lessonId,
      'status': status,
      'createdAt': Timestamp.fromDate(createdAt),
      'startedAt': startedAt != null ? Timestamp.fromDate(startedAt!) : null,
      'finishedAt': finishedAt != null ? Timestamp.fromDate(finishedAt!) : null,
      'logsUrl': logsUrl,
      'result': result?.toMap(),
    };
  }
}

/// IDE Job Result
class IdeJobResult {
  final String stdout;
  final String stderr;
  final bool testsPassed;
  final int score;
  final Map<String, dynamic> metadata;

  const IdeJobResult({
    required this.stdout,
    required this.stderr,
    required this.testsPassed,
    required this.score,
    this.metadata = const {},
  });

  factory IdeJobResult.fromMap(Map<String, dynamic> data) {
    return IdeJobResult(
      stdout: data['stdout'] ?? '',
      stderr: data['stderr'] ?? '',
      testsPassed: data['testsPassed'] ?? false,
      score: data['score'] ?? 0,
      metadata: Map<String, dynamic>.from(data['metadata'] ?? {}),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'stdout': stdout,
      'stderr': stderr,
      'testsPassed': testsPassed,
      'score': score,
      'metadata': metadata,
    };
  }
}

/// Email OTP document structure
class EmailOtpDocument {
  final String email;
  final String hashedOtp;
  final DateTime expiresAt;
  final int attempts;
  final DateTime createdAt;

  const EmailOtpDocument({
    required this.email,
    required this.hashedOtp,
    required this.expiresAt,
    this.attempts = 0,
    required this.createdAt,
  });

  factory EmailOtpDocument.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return EmailOtpDocument(
      email: doc.id,
      hashedOtp: data['hashedOtp'] ?? '',
      expiresAt: (data['expiresAt'] as Timestamp).toDate(),
      attempts: data['attempts'] ?? 0,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'hashedOtp': hashedOtp,
      'expiresAt': Timestamp.fromDate(expiresAt),
      'attempts': attempts,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}

/// XP and Level calculation utilities
class XpLevelSystem {
  /// Calculate level from XP using progressive formula
  static int calculateLevel(int xp) {
    if (xp < 100) return 1;
    if (xp < 300) return 2;
    if (xp < 600) return 3;
    if (xp < 1000) return 4;
    if (xp < 1500) return 5;
    if (xp < 2100) return 6;
    if (xp < 2800) return 7;
    if (xp < 3600) return 8;
    if (xp < 4500) return 9;
    if (xp < 5500) return 10;
    
    // For levels above 10, use formula: level = floor(sqrt(xp / 50)) + 5
    return sqrt(xp / 50).floor() + 5;
  }

  /// Calculate XP required for next level
  static int xpForNextLevel(int currentLevel) {
    if (currentLevel < 2) return 100;
    if (currentLevel < 3) return 300;
    if (currentLevel < 4) return 600;
    if (currentLevel < 5) return 1000;
    if (currentLevel < 6) return 1500;
    if (currentLevel < 7) return 2100;
    if (currentLevel < 8) return 2800;
    if (currentLevel < 9) return 3600;
    if (currentLevel < 10) return 4500;
    if (currentLevel < 11) return 5500;
    
    // For levels above 10: xp = 50 * (level - 5)^2
    return 50 * ((currentLevel - 5) * (currentLevel - 5));
  }

  /// Get level title based on level
  static String getLevelTitle(int level) {
    if (level < 3) return 'Rust Rookie';
    if (level < 6) return 'Solana Student';
    if (level < 10) return 'Blockchain Builder';
    if (level < 15) return 'DeFi Developer';
    if (level < 20) return 'Web3 Wizard';
    return 'Solana Master';
  }

  /// Calculate streak bonus XP
  static int calculateStreakBonus(int streak) {
    if (streak < 3) return 0;
    if (streak < 7) return 10;
    if (streak < 14) return 25;
    if (streak < 30) return 50;
    return 100;
  }
}
