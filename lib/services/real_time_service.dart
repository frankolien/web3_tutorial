import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;
import 'package:firebase_auth/firebase_auth.dart';

/// Real-time service for live collaboration and updates
class RealTimeService {
  static io.Socket? _socket;
  static bool _isConnected = false;
  static final List<Function(Map<String, dynamic>)> _listeners = [];

  /// Initialize real-time connection
  static Future<void> initialize() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      _socket = io.io(
        'wss://your-socket-server.com', // Replace with your WebSocket server
        io.OptionBuilder()
            .setTransports(['websocket'])
            .enableAutoConnect()
            .setAuth({
              'token': await user.getIdToken(),
              'userId': user.uid,
            })
            .build(),
      );

      _socket!.onConnect((_) {
        _isConnected = true;
        debugPrint('Real-time service connected');
        _emit('user_online', {'userId': user.uid});
      });

      _socket!.onDisconnect((_) {
        _isConnected = false;
        debugPrint('Real-time service disconnected');
      });

      _socket!.onConnectError((error) {
        debugPrint('Real-time connection error: $error');
      });

      // Listen for incoming messages
      _socket!.on('message', (data) {
        _handleMessage(data);
      });

      _socket!.on('collaboration_update', (data) {
        _handleCollaborationUpdate(data);
      });

      _socket!.on('lesson_progress', (data) {
        _handleLessonProgress(data);
      });

      _socket!.on('community_activity', (data) {
        _handleCommunityActivity(data);
      });

      _socket!.on('notification', (data) {
        _handleNotification(data);
      });

    } catch (e) {
      debugPrint('Failed to initialize real-time service: $e');
    }
  }

  /// Disconnect from real-time service
  static Future<void> disconnect() async {
    try {
      if (_socket != null) {
        _emit('user_offline', {});
        _socket!.disconnect();
        _socket!.dispose();
        _socket = null;
        _isConnected = false;
      }
    } catch (e) {
      debugPrint('Failed to disconnect real-time service: $e');
    }
  }

  /// Join a collaboration session
  static Future<void> joinCollaboration({
    required String sessionId,
    required String lessonId,
    required String userRole,
  }) async {
    try {
      _emit('join_collaboration', {
        'sessionId': sessionId,
        'lessonId': lessonId,
        'userRole': userRole,
        'timestamp': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      debugPrint('Failed to join collaboration: $e');
    }
  }

  /// Leave a collaboration session
  static Future<void> leaveCollaboration(String sessionId) async {
    try {
      _emit('leave_collaboration', {
        'sessionId': sessionId,
        'timestamp': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      debugPrint('Failed to leave collaboration: $e');
    }
  }

  /// Send code changes in real-time
  static Future<void> sendCodeChange({
    required String sessionId,
    required String lessonId,
    required String code,
    required int cursorPosition,
    required List<String> changes,
  }) async {
    try {
      _emit('code_change', {
        'sessionId': sessionId,
        'lessonId': lessonId,
        'code': code,
        'cursorPosition': cursorPosition,
        'changes': changes,
        'timestamp': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      debugPrint('Failed to send code change: $e');
    }
  }

  /// Send chat message in collaboration
  static Future<void> sendChatMessage({
    required String sessionId,
    required String message,
    required String messageType, // 'text', 'code', 'question'
  }) async {
    try {
      _emit('chat_message', {
        'sessionId': sessionId,
        'message': message,
        'messageType': messageType,
        'timestamp': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      debugPrint('Failed to send chat message: $e');
    }
  }

  /// Update lesson progress in real-time
  static Future<void> updateLessonProgress({
    required String lessonId,
    required double progress,
    required String status, // 'started', 'in_progress', 'completed'
    required Map<String, dynamic>? metadata,
  }) async {
    try {
      _emit('lesson_progress', {
        'lessonId': lessonId,
        'progress': progress,
        'status': status,
        'metadata': metadata ?? {},
        'timestamp': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      debugPrint('Failed to update lesson progress: $e');
    }
  }

  /// Send live coding session invitation
  static Future<void> sendLiveCodingInvite({
    required String inviteeId,
    required String lessonId,
    required String message,
  }) async {
    try {
      _emit('live_coding_invite', {
        'inviteeId': inviteeId,
        'lessonId': lessonId,
        'message': message,
        'timestamp': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      debugPrint('Failed to send live coding invite: $e');
    }
  }

  /// Join live coding session
  static Future<void> joinLiveCoding({
    required String sessionId,
    required String lessonId,
  }) async {
    try {
      _emit('join_live_coding', {
        'sessionId': sessionId,
        'lessonId': lessonId,
        'timestamp': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      debugPrint('Failed to join live coding: $e');
    }
  }

  /// Share screen in live coding
  static Future<void> shareScreen({
    required String sessionId,
    required bool isSharing,
    required String? streamId,
  }) async {
    try {
      _emit('screen_share', {
        'sessionId': sessionId,
        'isSharing': isSharing,
        'streamId': streamId,
        'timestamp': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      debugPrint('Failed to share screen: $e');
    }
  }

  /// Send real-time quiz answers
  static Future<void> sendQuizAnswer({
    required String quizId,
    required String questionId,
    required dynamic answer,
    required bool isCorrect,
  }) async {
    try {
      _emit('quiz_answer', {
        'quizId': quizId,
        'questionId': questionId,
        'answer': answer,
        'isCorrect': isCorrect,
        'timestamp': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      debugPrint('Failed to send quiz answer: $e');
    }
  }

  /// Request help from community
  static Future<void> requestHelp({
    required String lessonId,
    required String question,
    required String code,
    required List<String> tags,
  }) async {
    try {
      _emit('help_request', {
        'lessonId': lessonId,
        'question': question,
        'code': code,
        'tags': tags,
        'timestamp': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      debugPrint('Failed to request help: $e');
    }
  }

  /// Provide help to community
  static Future<void> provideHelp({
    required String helpRequestId,
    required String answer,
    required String code,
    required bool isVerified,
  }) async {
    try {
      _emit('help_response', {
        'helpRequestId': helpRequestId,
        'answer': answer,
        'code': code,
        'isVerified': isVerified,
        'timestamp': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      debugPrint('Failed to provide help: $e');
    }
  }

  /// Subscribe to real-time updates
  static void subscribe(Function(Map<String, dynamic>) listener) {
    _listeners.add(listener);
  }

  /// Unsubscribe from real-time updates
  static void unsubscribe(Function(Map<String, dynamic>) listener) {
    _listeners.remove(listener);
  }

  /// Get connection status
  static bool get isConnected => _isConnected;

  // Private helper methods
  static void _emit(String event, Map<String, dynamic> data) {
    if (_socket != null && _isConnected) {
      _socket!.emit(event, data);
    }
  }

  static void _handleMessage(dynamic data) {
    try {
      final message = Map<String, dynamic>.from(data);
      for (final listener in _listeners) {
        listener(message);
      }
    } catch (e) {
      debugPrint('Failed to handle message: $e');
    }
  }

  static void _handleCollaborationUpdate(dynamic data) {
    try {
      final update = Map<String, dynamic>.from(data);
      // Handle collaboration updates
      debugPrint('Collaboration update: $update');
    } catch (e) {
      debugPrint('Failed to handle collaboration update: $e');
    }
  }

  static void _handleLessonProgress(dynamic data) {
    try {
      final progress = Map<String, dynamic>.from(data);
      // Handle lesson progress updates
      debugPrint('Lesson progress: $progress');
    } catch (e) {
      debugPrint('Failed to handle lesson progress: $e');
    }
  }

  static void _handleCommunityActivity(dynamic data) {
    try {
      final activity = Map<String, dynamic>.from(data);
      // Handle community activity updates
      debugPrint('Community activity: $activity');
    } catch (e) {
      debugPrint('Failed to handle community activity: $e');
    }
  }

  static void _handleNotification(dynamic data) {
    try {
      final notification = Map<String, dynamic>.from(data);
      // Handle real-time notifications
      debugPrint('Notification: $notification');
    } catch (e) {
      debugPrint('Failed to handle notification: $e');
    }
  }
}

/// Real-time collaboration session model
class CollaborationSession {
  final String id;
  final String lessonId;
  final String hostId;
  final List<String> participants;
  final DateTime createdAt;
  final bool isActive;
  final Map<String, dynamic> metadata;

  const CollaborationSession({
    required this.id,
    required this.lessonId,
    required this.hostId,
    required this.participants,
    required this.createdAt,
    required this.isActive,
    required this.metadata,
  });

  factory CollaborationSession.fromMap(Map<String, dynamic> map) {
    return CollaborationSession(
      id: map['id'] ?? '',
      lessonId: map['lessonId'] ?? '',
      hostId: map['hostId'] ?? '',
      participants: List<String>.from(map['participants'] ?? []),
      createdAt: DateTime.parse(map['createdAt'] ?? DateTime.now().toIso8601String()),
      isActive: map['isActive'] ?? false,
      metadata: Map<String, dynamic>.from(map['metadata'] ?? {}),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'lessonId': lessonId,
      'hostId': hostId,
      'participants': participants,
      'createdAt': createdAt.toIso8601String(),
      'isActive': isActive,
      'metadata': metadata,
    };
  }
}

/// Real-time message model
class RealTimeMessage {
  final String id;
  final String senderId;
  final String content;
  final String type; // 'text', 'code', 'system'
  final DateTime timestamp;
  final Map<String, dynamic> metadata;

  const RealTimeMessage({
    required this.id,
    required this.senderId,
    required this.content,
    required this.type,
    required this.timestamp,
    required this.metadata,
  });

  factory RealTimeMessage.fromMap(Map<String, dynamic> map) {
    return RealTimeMessage(
      id: map['id'] ?? '',
      senderId: map['senderId'] ?? '',
      content: map['content'] ?? '',
      type: map['type'] ?? 'text',
      timestamp: DateTime.parse(map['timestamp'] ?? DateTime.now().toIso8601String()),
      metadata: Map<String, dynamic>.from(map['metadata'] ?? {}),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'senderId': senderId,
      'content': content,
      'type': type,
      'timestamp': timestamp.toIso8601String(),
      'metadata': metadata,
    };
  }
}

/// Real-time service provider
final realTimeServiceProvider = Provider<RealTimeService>((ref) => RealTimeService());

/// Real-time connection status provider
final realTimeConnectionProvider = StateProvider<bool>((ref) => false);

/// Collaboration sessions provider
final collaborationSessionsProvider = StateProvider<List<CollaborationSession>>((ref) => []);

/// Real-time messages provider
final realTimeMessagesProvider = StateProvider<List<RealTimeMessage>>((ref) => []);
