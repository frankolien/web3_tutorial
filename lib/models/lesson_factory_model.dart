import 'package:cloud_firestore/cloud_firestore.dart';

/// Model for community-sourced lesson submissions
class LessonSubmission {
  final String id;
  final String authorId;
  final String authorName;
  final String? authorAvatar;
  final String title;
  final String description;
  final String contentMarkdown;
  final String type; // 'read', 'ide', 'quiz'
  final String difficulty; // 'beginner', 'intermediate', 'advanced'
  final List<String> tags;
  final String? ideTemplate;
  final String? ideTests;
  final Map<String, dynamic> quizData;
  final String status; // 'draft', 'pending_review', 'under_review', 'approved', 'rejected'
  final String? rejectionReason;
  final int upvotes;
  final int downvotes;
  final List<String> reviewerIds;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int xpReward;
  final int durationMinutes;

  const LessonSubmission({
    required this.id,
    required this.authorId,
    required this.authorName,
    this.authorAvatar,
    required this.title,
    required this.description,
    required this.contentMarkdown,
    required this.type,
    required this.difficulty,
    required this.tags,
    this.ideTemplate,
    this.ideTests,
    required this.quizData,
    required this.status,
    this.rejectionReason,
    required this.upvotes,
    required this.downvotes,
    required this.reviewerIds,
    required this.createdAt,
    required this.updatedAt,
    required this.xpReward,
    required this.durationMinutes,
  });

  factory LessonSubmission.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return LessonSubmission(
      id: doc.id,
      authorId: data['authorId'] ?? '',
      authorName: data['authorName'] ?? '',
      authorAvatar: data['authorAvatar'],
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      contentMarkdown: data['contentMarkdown'] ?? '',
      type: data['type'] ?? 'read',
      difficulty: data['difficulty'] ?? 'beginner',
      tags: List<String>.from(data['tags'] ?? []),
      ideTemplate: data['ideTemplate'],
      ideTests: data['ideTests'],
      quizData: Map<String, dynamic>.from(data['quizData'] ?? {}),
      status: data['status'] ?? 'draft',
      rejectionReason: data['rejectionReason'],
      upvotes: data['upvotes'] ?? 0,
      downvotes: data['downvotes'] ?? 0,
      reviewerIds: List<String>.from(data['reviewerIds'] ?? []),
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
      xpReward: data['xpReward'] ?? 50,
      durationMinutes: data['durationMinutes'] ?? 15,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'authorId': authorId,
      'authorName': authorName,
      'authorAvatar': authorAvatar,
      'title': title,
      'description': description,
      'contentMarkdown': contentMarkdown,
      'type': type,
      'difficulty': difficulty,
      'tags': tags,
      'ideTemplate': ideTemplate,
      'ideTests': ideTests,
      'quizData': quizData,
      'status': status,
      'rejectionReason': rejectionReason,
      'upvotes': upvotes,
      'downvotes': downvotes,
      'reviewerIds': reviewerIds,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'xpReward': xpReward,
      'durationMinutes': durationMinutes,
    };
  }

  LessonSubmission copyWith({
    String? id,
    String? authorId,
    String? authorName,
    String? authorAvatar,
    String? title,
    String? description,
    String? contentMarkdown,
    String? type,
    String? difficulty,
    List<String>? tags,
    String? ideTemplate,
    String? ideTests,
    Map<String, dynamic>? quizData,
    String? status,
    String? rejectionReason,
    int? upvotes,
    int? downvotes,
    List<String>? reviewerIds,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? xpReward,
    int? durationMinutes,
  }) {
    return LessonSubmission(
      id: id ?? this.id,
      authorId: authorId ?? this.authorId,
      authorName: authorName ?? this.authorName,
      authorAvatar: authorAvatar ?? this.authorAvatar,
      title: title ?? this.title,
      description: description ?? this.description,
      contentMarkdown: contentMarkdown ?? this.contentMarkdown,
      type: type ?? this.type,
      difficulty: difficulty ?? this.difficulty,
      tags: tags ?? this.tags,
      ideTemplate: ideTemplate ?? this.ideTemplate,
      ideTests: ideTests ?? this.ideTests,
      quizData: quizData ?? this.quizData,
      status: status ?? this.status,
      rejectionReason: rejectionReason ?? this.rejectionReason,
      upvotes: upvotes ?? this.upvotes,
      downvotes: downvotes ?? this.downvotes,
      reviewerIds: reviewerIds ?? this.reviewerIds,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      xpReward: xpReward ?? this.xpReward,
      durationMinutes: durationMinutes ?? this.durationMinutes,
    );
  }
}

/// Model for lesson reviews and moderation
class LessonReview {
  final String id;
  final String submissionId;
  final String reviewerId;
  final String reviewerName;
  final String status; // 'approved', 'rejected', 'needs_revision'
  final String? feedback;
  final int rating; // 1-5 stars
  final List<String> issues; // ['content_quality', 'technical_accuracy', 'formatting', 'difficulty']
  final DateTime createdAt;

  const LessonReview({
    required this.id,
    required this.submissionId,
    required this.reviewerId,
    required this.reviewerName,
    required this.status,
    this.feedback,
    required this.rating,
    required this.issues,
    required this.createdAt,
  });

  factory LessonReview.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return LessonReview(
      id: doc.id,
      submissionId: data['submissionId'] ?? '',
      reviewerId: data['reviewerId'] ?? '',
      reviewerName: data['reviewerName'] ?? '',
      status: data['status'] ?? '',
      feedback: data['feedback'],
      rating: data['rating'] ?? 0,
      issues: List<String>.from(data['issues'] ?? []),
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'submissionId': submissionId,
      'reviewerId': reviewerId,
      'reviewerName': reviewerName,
      'status': status,
      'feedback': feedback,
      'rating': rating,
      'issues': issues,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}

/// Model for community voting on lesson submissions
class LessonVote {
  final String id;
  final String submissionId;
  final String userId;
  final String type; // 'upvote', 'downvote'
  final DateTime createdAt;

  const LessonVote({
    required this.id,
    required this.submissionId,
    required this.userId,
    required this.type,
    required this.createdAt,
  });

  factory LessonVote.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return LessonVote(
      id: doc.id,
      submissionId: data['submissionId'] ?? '',
      userId: data['userId'] ?? '',
      type: data['type'] ?? '',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'submissionId': submissionId,
      'userId': userId,
      'type': type,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
