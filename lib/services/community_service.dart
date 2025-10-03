import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/community_model.dart';

/// Service for managing community features (posts, comments, chat, resources)
class CommunityService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  // ===== COMMUNITY POSTS =====

  /// Create a new community post
  static Future<String> createPost({
    required String title,
    required String content,
    required String type,
    required List<String> tags,
    String? externalUrl,
    String? thumbnailUrl,
    Map<String, dynamic>? metadata,
  }) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('User must be logged in');

    try {
      final post = CommunityPost(
        id: '', // Will be set by Firestore
        authorId: user.uid,
        authorName: user.displayName ?? 'Anonymous',
        authorAvatar: user.photoURL,
        title: title,
        content: content,
        type: type,
        tags: tags,
        upvotes: 0,
        downvotes: 0,
        commentCount: 0,
        isPinned: false,
        isFeatured: false,
        externalUrl: externalUrl,
        thumbnailUrl: thumbnailUrl,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        metadata: metadata ?? {},
      );

      final docRef = await _firestore
          .collection('community_posts')
          .add(post.toFirestore());

      return docRef.id;
    } catch (e) {
      throw Exception('Failed to create post: $e');
    }
  }

  /// Get community posts with filtering and pagination
  static Future<List<CommunityPost>> getPosts({
    String? type,
    List<String>? tags,
    bool? featured,
    int limit = 20,
    DocumentSnapshot? lastDoc,
  }) async {
    try {
      Query query = _firestore.collection('community_posts');

      if (type != null) {
        query = query.where('type', isEqualTo: type);
      }
      if (featured != null) {
        query = query.where('isFeatured', isEqualTo: featured);
      }

      final snapshot = await query.get();
      var posts = snapshot.docs
          .map((doc) => CommunityPost.fromFirestore(doc))
          .toList();
      
      // Sort by pinned first, then by createdAt to avoid needing composite index
      posts.sort((a, b) {
        if (a.isPinned != b.isPinned) {
          return b.isPinned ? 1 : -1; // Pinned posts first
        }
        return b.createdAt.compareTo(a.createdAt); // Then by date
      });

      // Filter by tags if specified
      if (tags != null && tags.isNotEmpty) {
        posts = posts.where((post) {
          return tags.any((tag) => post.tags.contains(tag));
        }).toList();
      }

      // Apply limit
      if (limit > 0 && posts.length > limit) {
        posts = posts.take(limit).toList();
      }

      return posts;
    } catch (e) {
      throw Exception('Failed to get posts: $e');
    }
  }

  /// Vote on a community post
  static Future<void> voteOnPost({
    required String postId,
    required String voteType, // 'upvote' or 'downvote'
  }) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('User must be logged in');

    try {
      // Check if user already voted
      final existingVote = await _firestore
          .collection('post_votes')
          .where('postId', isEqualTo: postId)
          .where('userId', isEqualTo: user.uid)
          .get();

      if (existingVote.docs.isNotEmpty) {
        // Update existing vote
        final voteDoc = existingVote.docs.first;
        final currentVote = voteDoc.data()['type'];

        if (currentVote == voteType) {
          // Same vote - remove it
          await voteDoc.reference.delete();
          await _updatePostVotes(postId, currentVote, -1);
        } else {
          // Different vote - update it
          await voteDoc.reference.update({
            'type': voteType,
            'createdAt': Timestamp.now(),
          });
          await _updatePostVotes(postId, currentVote, -1);
          await _updatePostVotes(postId, voteType, 1);
        }
      } else {
        // Create new vote
        await _firestore.collection('post_votes').add({
          'postId': postId,
          'userId': user.uid,
          'type': voteType,
          'createdAt': Timestamp.now(),
        });

        await _updatePostVotes(postId, voteType, 1);
      }
    } catch (e) {
      throw Exception('Failed to vote on post: $e');
    }
  }

  /// Update post vote counts
  static Future<void> _updatePostVotes(
    String postId,
    String voteType,
    int change,
  ) async {
    final field = voteType == 'upvote' ? 'upvotes' : 'downvotes';
    await _firestore
        .collection('community_posts')
        .doc(postId)
        .update({
      field: FieldValue.increment(change),
      'updatedAt': Timestamp.now(),
    });
  }

  // ===== COMMENTS =====

  /// Add a comment to a post
  static Future<String> addComment({
    required String postId,
    required String content,
    String? parentCommentId,
  }) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('User must be logged in');

    try {
      final comment = CommunityComment(
        id: '', // Will be set by Firestore
        postId: postId,
        authorId: user.uid,
        authorName: user.displayName ?? 'Anonymous',
        authorAvatar: user.photoURL,
        content: content,
        upvotes: 0,
        downvotes: 0,
        parentCommentId: parentCommentId,
        replyIds: [],
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final docRef = await _firestore
          .collection('community_comments')
          .add(comment.toFirestore());

      // Update post comment count
      await _firestore
          .collection('community_posts')
          .doc(postId)
          .update({
        'commentCount': FieldValue.increment(1),
        'updatedAt': Timestamp.now(),
      });

      // If this is a reply, update parent comment
      if (parentCommentId != null) {
        await _firestore
            .collection('community_comments')
            .doc(parentCommentId)
            .update({
          'replyIds': FieldValue.arrayUnion([docRef.id]),
          'updatedAt': Timestamp.now(),
        });
      }

      return docRef.id;
    } catch (e) {
      throw Exception('Failed to add comment: $e');
    }
  }

  /// Get comments for a post
  static Future<List<CommunityComment>> getPostComments(String postId) async {
    try {
      final snapshot = await _firestore
          .collection('community_comments')
          .where('postId', isEqualTo: postId)
          .where('parentCommentId', isNull: true) // Only top-level comments
          .orderBy('createdAt')
          .get();

      return snapshot.docs
          .map((doc) => CommunityComment.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw Exception('Failed to get comments: $e');
    }
  }

  /// Get replies for a comment
  static Future<List<CommunityComment>> getCommentReplies(String commentId) async {
    try {
      final snapshot = await _firestore
          .collection('community_comments')
          .where('parentCommentId', isEqualTo: commentId)
          .orderBy('createdAt')
          .get();

      return snapshot.docs
          .map((doc) => CommunityComment.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw Exception('Failed to get replies: $e');
    }
  }

  // ===== CURATED RESOURCES =====

  /// Get curated external resources
  static Future<List<CuratedResource>> getCuratedResources({
    String? type,
    List<String>? tags,
    bool? featured,
    int limit = 20,
  }) async {
    try {
      Query query = _firestore.collection('curated_resources');

      if (type != null) {
        query = query.where('type', isEqualTo: type);
      }
      if (featured != null) {
        query = query.where('isFeatured', isEqualTo: featured);
      }

      final snapshot = await query.get();
      var resources = snapshot.docs
          .map((doc) => CuratedResource.fromFirestore(doc))
          .toList();

      // Sort by featured first, then by createdAt to avoid needing composite index
      resources.sort((a, b) {
        if (a.isFeatured != b.isFeatured) {
          return b.isFeatured ? 1 : -1; // Featured resources first
        }
        return b.createdAt.compareTo(a.createdAt); // Then by date
      });

      // Filter by tags if specified
      if (tags != null && tags.isNotEmpty) {
        resources = resources.where((resource) {
          return tags.any((tag) => resource.tags.contains(tag));
        }).toList();
      }

      // Apply limit
      if (limit > 0 && resources.length > limit) {
        resources = resources.take(limit).toList();
      }

      return resources;
    } catch (e) {
      throw Exception('Failed to get curated resources: $e');
    }
  }

  /// Increment resource view count
  static Future<void> incrementResourceViews(String resourceId) async {
    try {
      await _firestore
          .collection('curated_resources')
          .doc(resourceId)
          .update({
        'viewCount': FieldValue.increment(1),
        'updatedAt': Timestamp.now(),
      });
    } catch (e) {
      print('Failed to increment resource views: $e');
    }
  }

  // ===== CHAT MESSAGES =====

  /// Send a chat message
  static Future<String> sendChatMessage({
    required String content,
    required String type,
    Map<String, dynamic>? metadata,
    String? replyToMessageId,
  }) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('User must be logged in');

    try {
      final message = ChatMessage(
        id: '', // Will be set by Firestore
        authorId: user.uid,
        authorName: user.displayName ?? 'Anonymous',
        authorAvatar: user.photoURL,
        content: content,
        type: type,
        metadata: metadata,
        createdAt: DateTime.now(),
        isEdited: false,
        replyToMessageId: replyToMessageId,
      );

      final docRef = await _firestore
          .collection('chat_messages')
          .add(message.toFirestore());

      return docRef.id;
    } catch (e) {
      throw Exception('Failed to send message: $e');
    }
  }

  /// Get chat messages stream
  static Stream<List<ChatMessage>> getChatMessagesStream() {
    return _firestore
        .collection('chat_messages')
        .orderBy('createdAt', descending: true)
        .limit(50)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => ChatMessage.fromFirestore(doc))
          .toList();
    });
  }

  // ===== UTILITY METHODS =====

  /// Search community content
  static Future<List<CommunityPost>> searchPosts(String query) async {
    try {
      // Note: This is a basic implementation. For production, consider using
      // Algolia or Elasticsearch for better search capabilities
      final snapshot = await _firestore
          .collection('community_posts')
          .get();

      final posts = snapshot.docs
          .map((doc) => CommunityPost.fromFirestore(doc))
          .toList();

      return posts.where((post) {
        return post.title.toLowerCase().contains(query.toLowerCase()) ||
               post.content.toLowerCase().contains(query.toLowerCase()) ||
               post.tags.any((tag) => tag.toLowerCase().contains(query.toLowerCase()));
      }).toList();
    } catch (e) {
      throw Exception('Failed to search posts: $e');
    }
  }

  /// Get trending posts (most upvoted in last 7 days)
  static Future<List<CommunityPost>> getTrendingPosts({int limit = 10}) async {
    try {
      final weekAgo = DateTime.now().subtract(const Duration(days: 7));
      
      final snapshot = await _firestore
          .collection('community_posts')
          .get();

      final posts = snapshot.docs
          .map((doc) => CommunityPost.fromFirestore(doc))
          .toList();

      // Filter by date and sort by upvotes to avoid needing composite index
      final recentPosts = posts.where((post) => 
        post.createdAt.isAfter(weekAgo)).toList();
      
      recentPosts.sort((a, b) => b.upvotes.compareTo(a.upvotes));
      return recentPosts.take(limit).toList();
    } catch (e) {
      throw Exception('Failed to get trending posts: $e');
    }
  }

  /// Get user's community activity
  static Future<Map<String, dynamic>> getUserActivity(String userId) async {
    try {
      final postsSnapshot = await _firestore
          .collection('community_posts')
          .where('authorId', isEqualTo: userId)
          .get();

      final commentsSnapshot = await _firestore
          .collection('community_comments')
          .where('authorId', isEqualTo: userId)
          .get();

      final posts = postsSnapshot.docs
          .map((doc) => CommunityPost.fromFirestore(doc))
          .toList();

      final comments = commentsSnapshot.docs
          .map((doc) => CommunityComment.fromFirestore(doc))
          .toList();

      return {
        'posts': posts,
        'comments': comments,
        'totalPosts': posts.length,
        'totalComments': comments.length,
        'totalUpvotes': posts.fold(0, (sum, post) => sum + post.upvotes),
      };
    } catch (e) {
      throw Exception('Failed to get user activity: $e');
    }
  }
}
