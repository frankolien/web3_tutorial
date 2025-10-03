import 'package:cloud_firestore/cloud_firestore.dart';

/// Model for community posts (articles, discussions, Q&A)
class CommunityPost {
  final String id;
  final String authorId;
  final String authorName;
  final String? authorAvatar;
  final String title;
  final String content;
  final String type; // 'article', 'question', 'discussion', 'resource'
  final List<String> tags;
  final int upvotes;
  final int downvotes;
  final int commentCount;
  final bool isPinned;
  final bool isFeatured;
  final String? externalUrl;
  final String? thumbnailUrl;
  final DateTime createdAt;
  final DateTime updatedAt;
  final Map<String, dynamic> metadata; // Additional data like GitHub repo info, etc.

  const CommunityPost({
    required this.id,
    required this.authorId,
    required this.authorName,
    this.authorAvatar,
    required this.title,
    required this.content,
    required this.type,
    required this.tags,
    required this.upvotes,
    required this.downvotes,
    required this.commentCount,
    required this.isPinned,
    required this.isFeatured,
    this.externalUrl,
    this.thumbnailUrl,
    required this.createdAt,
    required this.updatedAt,
    required this.metadata,
  });

  factory CommunityPost.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return CommunityPost(
      id: doc.id,
      authorId: data['authorId'] ?? '',
      authorName: data['authorName'] ?? '',
      authorAvatar: data['authorAvatar'],
      title: data['title'] ?? '',
      content: data['content'] ?? '',
      type: data['type'] ?? 'discussion',
      tags: List<String>.from(data['tags'] ?? []),
      upvotes: data['upvotes'] ?? 0,
      downvotes: data['downvotes'] ?? 0,
      commentCount: data['commentCount'] ?? 0,
      isPinned: data['isPinned'] ?? false,
      isFeatured: data['isFeatured'] ?? false,
      externalUrl: data['externalUrl'],
      thumbnailUrl: data['thumbnailUrl'],
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
      metadata: Map<String, dynamic>.from(data['metadata'] ?? {}),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'authorId': authorId,
      'authorName': authorName,
      'authorAvatar': authorAvatar,
      'title': title,
      'content': content,
      'type': type,
      'tags': tags,
      'upvotes': upvotes,
      'downvotes': downvotes,
      'commentCount': commentCount,
      'isPinned': isPinned,
      'isFeatured': isFeatured,
      'externalUrl': externalUrl,
      'thumbnailUrl': thumbnailUrl,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'metadata': metadata,
    };
  }

  CommunityPost copyWith({
    String? id,
    String? authorId,
    String? authorName,
    String? authorAvatar,
    String? title,
    String? content,
    String? type,
    List<String>? tags,
    int? upvotes,
    int? downvotes,
    int? commentCount,
    bool? isPinned,
    bool? isFeatured,
    String? externalUrl,
    String? thumbnailUrl,
    DateTime? createdAt,
    DateTime? updatedAt,
    Map<String, dynamic>? metadata,
  }) {
    return CommunityPost(
      id: id ?? this.id,
      authorId: authorId ?? this.authorId,
      authorName: authorName ?? this.authorName,
      authorAvatar: authorAvatar ?? this.authorAvatar,
      title: title ?? this.title,
      content: content ?? this.content,
      type: type ?? this.type,
      tags: tags ?? this.tags,
      upvotes: upvotes ?? this.upvotes,
      downvotes: downvotes ?? this.downvotes,
      commentCount: commentCount ?? this.commentCount,
      isPinned: isPinned ?? this.isPinned,
      isFeatured: isFeatured ?? this.isFeatured,
      externalUrl: externalUrl ?? this.externalUrl,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      metadata: metadata ?? this.metadata,
    );
  }
}

/// Model for community comments
class CommunityComment {
  final String id;
  final String postId;
  final String authorId;
  final String authorName;
  final String? authorAvatar;
  final String content;
  final int upvotes;
  final int downvotes;
  final String? parentCommentId; // For replies
  final List<String> replyIds;
  final DateTime createdAt;
  final DateTime updatedAt;

  const CommunityComment({
    required this.id,
    required this.postId,
    required this.authorId,
    required this.authorName,
    this.authorAvatar,
    required this.content,
    required this.upvotes,
    required this.downvotes,
    this.parentCommentId,
    required this.replyIds,
    required this.createdAt,
    required this.updatedAt,
  });

  factory CommunityComment.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return CommunityComment(
      id: doc.id,
      postId: data['postId'] ?? '',
      authorId: data['authorId'] ?? '',
      authorName: data['authorName'] ?? '',
      authorAvatar: data['authorAvatar'],
      content: data['content'] ?? '',
      upvotes: data['upvotes'] ?? 0,
      downvotes: data['downvotes'] ?? 0,
      parentCommentId: data['parentCommentId'],
      replyIds: List<String>.from(data['replyIds'] ?? []),
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'postId': postId,
      'authorId': authorId,
      'authorName': authorName,
      'authorAvatar': authorAvatar,
      'content': content,
      'upvotes': upvotes,
      'downvotes': downvotes,
      'parentCommentId': parentCommentId,
      'replyIds': replyIds,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }
}

/// Model for curated external resources
class CuratedResource {
  final String id;
  final String title;
  final String description;
  final String url;
  final String type; // 'article', 'github', 'twitter', 'video', 'podcast'
  final String? thumbnailUrl;
  final List<String> tags;
  final String? author;
  final String? source; // e.g., 'Solana Foundation', 'Dev.to', etc.
  final bool isFeatured;
  final int viewCount;
  final DateTime createdAt;
  final DateTime updatedAt;
  final Map<String, dynamic> metadata;

  const CuratedResource({
    required this.id,
    required this.title,
    required this.description,
    required this.url,
    required this.type,
    this.thumbnailUrl,
    required this.tags,
    this.author,
    this.source,
    required this.isFeatured,
    required this.viewCount,
    required this.createdAt,
    required this.updatedAt,
    required this.metadata,
  });

  factory CuratedResource.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return CuratedResource(
      id: doc.id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      url: data['url'] ?? '',
      type: data['type'] ?? 'article',
      thumbnailUrl: data['thumbnailUrl'],
      tags: List<String>.from(data['tags'] ?? []),
      author: data['author'],
      source: data['source'],
      isFeatured: data['isFeatured'] ?? false,
      viewCount: data['viewCount'] ?? 0,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
      metadata: Map<String, dynamic>.from(data['metadata'] ?? {}),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'title': title,
      'description': description,
      'url': url,
      'type': type,
      'thumbnailUrl': thumbnailUrl,
      'tags': tags,
      'author': author,
      'source': source,
      'isFeatured': isFeatured,
      'viewCount': viewCount,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'metadata': metadata,
    };
  }
}

/// Model for community chat messages
class ChatMessage {
  final String id;
  final String authorId;
  final String authorName;
  final String? authorAvatar;
  final String content;
  final String type; // 'text', 'image', 'code', 'link'
  final Map<String, dynamic>? metadata; // For code snippets, links, etc.
  final DateTime createdAt;
  final bool isEdited;
  final String? replyToMessageId;

  const ChatMessage({
    required this.id,
    required this.authorId,
    required this.authorName,
    this.authorAvatar,
    required this.content,
    required this.type,
    this.metadata,
    required this.createdAt,
    required this.isEdited,
    this.replyToMessageId,
  });

  factory ChatMessage.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ChatMessage(
      id: doc.id,
      authorId: data['authorId'] ?? '',
      authorName: data['authorName'] ?? '',
      authorAvatar: data['authorAvatar'],
      content: data['content'] ?? '',
      type: data['type'] ?? 'text',
      metadata: data['metadata'] != null 
          ? Map<String, dynamic>.from(data['metadata']) 
          : null,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      isEdited: data['isEdited'] ?? false,
      replyToMessageId: data['replyToMessageId'],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'authorId': authorId,
      'authorName': authorName,
      'authorAvatar': authorAvatar,
      'content': content,
      'type': type,
      'metadata': metadata,
      'createdAt': Timestamp.fromDate(createdAt),
      'isEdited': isEdited,
      'replyToMessageId': replyToMessageId,
    };
  }
}
