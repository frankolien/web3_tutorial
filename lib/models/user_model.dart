import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String email;
  final String? displayName;
  final String? photoURL;
  final int xp;
  final int level;
  final int streak;
  final DateTime createdAt;
  final DateTime lastActive;
  final List<String> completedLessons;
  final List<String> completedChallenges;
  final Map<String, dynamic> preferences;

  const UserModel({
    required this.uid,
    required this.email,
    this.displayName,
    this.photoURL,
    this.xp = 0,
    this.level = 1,
    this.streak = 0,
    required this.createdAt,
    required this.lastActive,
    this.completedLessons = const [],
    this.completedChallenges = const [],
    this.preferences = const {},
  });

  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return UserModel(
      uid: doc.id,
      email: data['email'] ?? '',
      displayName: data['displayName'],
      photoURL: data['photoURL'],
      xp: data['xp'] ?? 0,
      level: data['level'] ?? 1,
      streak: data['streak'] ?? 0,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      lastActive: (data['lastActive'] as Timestamp).toDate(),
      completedLessons: List<String>.from(data['completedLessons'] ?? []),
      completedChallenges: List<String>.from(data['completedChallenges'] ?? []),
      preferences: Map<String, dynamic>.from(data['preferences'] ?? {}),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'email': email,
      'displayName': displayName,
      'photoURL': photoURL,
      'xp': xp,
      'level': level,
      'streak': streak,
      'createdAt': Timestamp.fromDate(createdAt),
      'lastActive': Timestamp.fromDate(lastActive),
      'completedLessons': completedLessons,
      'completedChallenges': completedChallenges,
      'preferences': preferences,
    };
  }

  UserModel copyWith({
    String? uid,
    String? email,
    String? displayName,
    String? photoURL,
    int? xp,
    int? level,
    int? streak,
    DateTime? createdAt,
    DateTime? lastActive,
    List<String>? completedLessons,
    List<String>? completedChallenges,
    Map<String, dynamic>? preferences,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      photoURL: photoURL ?? this.photoURL,
      xp: xp ?? this.xp,
      level: level ?? this.level,
      streak: streak ?? this.streak,
      createdAt: createdAt ?? this.createdAt,
      lastActive: lastActive ?? this.lastActive,
      completedLessons: completedLessons ?? this.completedLessons,
      completedChallenges: completedChallenges ?? this.completedChallenges,
      preferences: preferences ?? this.preferences,
    );
  }
}
