import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_performance/firebase_performance.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

/// Advanced Analytics Service for comprehensive app tracking
class AnalyticsService {
  static final FirebaseAnalytics _analytics = FirebaseAnalytics.instance;
  static final FirebaseCrashlytics _crashlytics = FirebaseCrashlytics.instance;
  static final FirebasePerformance _performance = FirebasePerformance.instance;

  /// Initialize analytics
  static Future<void> initialize() async {
    try {
      // Enable crashlytics collection
      await _crashlytics.setCrashlyticsCollectionEnabled(true);
      
      // Set user identifier for crashlytics
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        await _crashlytics.setUserIdentifier(user.uid);
      }

      // Initialize Sentry for additional error tracking
      await SentryFlutter.init(
        (options) {
          options.dsn = const String.fromEnvironment('SENTRY_DSN');
          options.tracesSampleRate = 0.1;
          options.profilesSampleRate = 0.1;
        },
        appRunner: () {},
      );

      // Enable performance monitoring
      await _performance.setPerformanceCollectionEnabled(true);
    } catch (e) {
      debugPrint('Failed to initialize analytics: $e');
    }
  }

  /// Track user login event
  static Future<void> trackLogin(String method) async {
    try {
      await _analytics.logLogin(loginMethod: method);
      await _crashlytics.log('User logged in with $method');
    } catch (e) {
      debugPrint('Failed to track login: $e');
    }
  }

  /// Track user signup event
  static Future<void> trackSignUp(String method) async {
    try {
      await _analytics.logSignUp(signUpMethod: method);
      await _crashlytics.log('User signed up with $method');
    } catch (e) {
      debugPrint('Failed to track signup: $e');
    }
  }

  /// Track lesson start
  static Future<void> trackLessonStart({
    required String lessonId,
    required String lessonTitle,
    required String courseId,
    required String difficulty,
  }) async {
    try {
      await _analytics.logEvent(
        name: 'lesson_start',
        parameters: {
          'lesson_id': lessonId,
          'lesson_title': lessonTitle,
          'course_id': courseId,
          'difficulty': difficulty,
          'timestamp': DateTime.now().millisecondsSinceEpoch,
        },
      );
    } catch (e) {
      debugPrint('Failed to track lesson start: $e');
    }
  }

  /// Track lesson completion
  static Future<void> trackLessonComplete({
    required String lessonId,
    required String lessonTitle,
    required String courseId,
    required int xpEarned,
    required int timeSpent,
    required bool passed,
  }) async {
    try {
      await _analytics.logEvent(
        name: 'lesson_complete',
        parameters: {
          'lesson_id': lessonId,
          'lesson_title': lessonTitle,
          'course_id': courseId,
          'xp_earned': xpEarned,
          'time_spent_seconds': timeSpent,
          'passed': passed,
          'timestamp': DateTime.now().millisecondsSinceEpoch,
        },
      );

      // Track XP earned as a conversion
      await _analytics.logEvent(
        name: 'xp_earned',
        parameters: {
          'xp_amount': xpEarned,
          'lesson_id': lessonId,
        },
      );
    } catch (e) {
      debugPrint('Failed to track lesson completion: $e');
    }
  }

  /// Track IDE code execution
  static Future<void> trackCodeExecution({
    required String lessonId,
    required String language,
    required bool success,
    required int executionTime,
    required int codeLength,
    required int creditsUsed,
  }) async {
    try {
      await _analytics.logEvent(
        name: 'code_execution',
        parameters: {
          'lesson_id': lessonId,
          'language': language,
          'success': success,
          'execution_time_ms': executionTime,
          'code_length': codeLength,
          'credits_used': creditsUsed,
          'timestamp': DateTime.now().millisecondsSinceEpoch,
        },
      );
    } catch (e) {
      debugPrint('Failed to track code execution: $e');
    }
  }

  /// Track user engagement metrics
  static Future<void> trackUserEngagement({
    required String screenName,
    required int timeSpent,
    required Map<String, dynamic>? additionalParams,
  }) async {
    try {
      final params = <String, dynamic>{
        'screen_name': screenName,
        'time_spent_seconds': timeSpent,
        'timestamp': DateTime.now().millisecondsSinceEpoch,
      };
      
      if (additionalParams != null) {
        params.addAll(additionalParams);
      }

      await _analytics.logEvent(
        name: 'screen_view',
        parameters: params.map((key, value) => MapEntry(key, value as Object)),
      );
    } catch (e) {
      debugPrint('Failed to track user engagement: $e');
    }
  }

  /// Track feature usage
  static Future<void> trackFeatureUsage({
    required String featureName,
    required String action,
    required Map<String, dynamic>? parameters,
  }) async {
    try {
      final params = <String, dynamic>{
        'feature_name': featureName,
        'action': action,
        'timestamp': DateTime.now().millisecondsSinceEpoch,
      };
      
      if (parameters != null) {
        params.addAll(parameters);
      }

      await _analytics.logEvent(
        name: 'feature_usage',
        parameters: params.map((key, value) => MapEntry(key, value as Object)),
      );
    } catch (e) {
      debugPrint('Failed to track feature usage: $e');
    }
  }

  /// Track error events
  static Future<void> trackError({
    required String errorType,
    required String errorMessage,
    required String? context,
    required bool fatal,
  }) async {
    try {
      await _analytics.logEvent(
        name: 'error_occurred',
        parameters: {
          'error_type': errorType,
          'error_message': errorMessage,
          'context': context ?? 'unknown',
          'fatal': fatal,
          'timestamp': DateTime.now().millisecondsSinceEpoch,
        },
      );

      // Also log to Crashlytics
      await _crashlytics.recordError(
        Exception(errorMessage),
        StackTrace.current,
        fatal: fatal,
        information: [
          'Error Type: $errorType',
          'Context: ${context ?? 'unknown'}',
        ],
      );
    } catch (e) {
      debugPrint('Failed to track error: $e');
    }
  }

  /// Track performance metrics
  static Future<void> trackPerformance({
    required String metricName,
    required int value,
    required String unit,
    required Map<String, dynamic>? tags,
  }) async {
    try {
      final trace = _performance.newTrace(metricName);
      await trace.start();
      
      // Add custom attributes
      if (tags != null) {
        for (final entry in tags.entries) {
          trace.putAttribute(entry.key, entry.value.toString());
        }
      }
      
      await trace.stop();
      
      // Also log as custom event
      await _analytics.logEvent(
        name: 'performance_metric',
        parameters: {
          'metric_name': metricName,
          'value': value,
          'unit': unit,
          'timestamp': DateTime.now().millisecondsSinceEpoch,
        },
      );
    } catch (e) {
      debugPrint('Failed to track performance: $e');
    }
  }

  /// Track user progression
  static Future<void> trackUserProgression({
    required String eventType,
    required int level,
    required int xp,
    required String? achievement,
  }) async {
    try {
      await _analytics.logEvent(
        name: 'user_progression',
        parameters: {
          'event_type': eventType,
          'level': level,
          'xp': xp,
          'achievement': achievement ?? '',
          'timestamp': DateTime.now().millisecondsSinceEpoch,
        },
      );
    } catch (e) {
      debugPrint('Failed to track user progression: $e');
    }
  }

  /// Track learning path analytics
  static Future<void> trackLearningPath({
    required String pathId,
    required String action,
    required Map<String, dynamic>? progress,
  }) async {
    try {
      final params = <String, dynamic>{
        'path_id': pathId,
        'action': action,
        'timestamp': DateTime.now().millisecondsSinceEpoch,
      };
      
      if (progress != null) {
        params.addAll(progress);
      }

      await _analytics.logEvent(
        name: 'learning_path',
        parameters: params.map((key, value) => MapEntry(key, value as Object)),
      );
    } catch (e) {
      debugPrint('Failed to track learning path: $e');
    }
  }

  /// Track social features
  static Future<void> trackSocialInteraction({
    required String interactionType,
    required String targetType,
    required String targetId,
    required Map<String, dynamic>? metadata,
  }) async {
    try {
      final params = <String, dynamic>{
        'interaction_type': interactionType,
        'target_type': targetType,
        'target_id': targetId,
        'timestamp': DateTime.now().millisecondsSinceEpoch,
      };
      
      if (metadata != null) {
        params.addAll(metadata);
      }

      await _analytics.logEvent(
        name: 'social_interaction',
        parameters: params.map((key, value) => MapEntry(key, value as Object)),
      );
    } catch (e) {
      debugPrint('Failed to track social interaction: $e');
    }
  }

  /// Track monetization events
  static Future<void> trackMonetization({
    required String eventType,
    required double value,
    required String currency,
    required Map<String, dynamic>? items,
  }) async {
    try {
      final params = <String, dynamic>{
        'event_type': eventType,
        'value': value,
        'currency': currency,
        'timestamp': DateTime.now().millisecondsSinceEpoch,
      };
      
      if (items != null) {
        params.addAll(items);
      }

      await _analytics.logEvent(
        name: 'monetization',
        parameters: params.map((key, value) => MapEntry(key, value as Object)),
      );
    } catch (e) {
      debugPrint('Failed to track monetization: $e');
    }
  }

  /// Set user properties
  static Future<void> setUserProperties({
    required String userId,
    required int level,
    required String difficulty,
    required List<String> interests,
  }) async {
    try {
      await _analytics.setUserId(id: userId);
      await _analytics.setUserProperty(name: 'user_level', value: level.toString());
      await _analytics.setUserProperty(name: 'preferred_difficulty', value: difficulty);
      await _analytics.setUserProperty(name: 'interests', value: interests.join(','));
    } catch (e) {
      debugPrint('Failed to set user properties: $e');
    }
  }

  /// Get analytics data for dashboard
  static Future<Map<String, dynamic>> getAnalyticsData({
    required String userId,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    try {
      // This would typically call a backend service to get aggregated analytics
      // For now, return mock data
      return {
        'total_lessons_completed': 15,
        'total_xp_earned': 1250,
        'total_time_spent': 1800, // seconds
        'current_streak': 7,
        'favorite_topics': ['accounts', 'transactions', 'tokens'],
        'learning_velocity': 2.3, // lessons per day
        'completion_rate': 0.85,
        'most_used_features': ['ide', 'quizzes', 'community'],
      };
    } catch (e) {
      debugPrint('Failed to get analytics data: $e');
      return {};
    }
  }

  /// Track A/B test events
  static Future<void> trackABTest({
    required String testName,
    required String variant,
    required String event,
    required Map<String, dynamic>? parameters,
  }) async {
    try {
      final params = <String, dynamic>{
        'test_name': testName,
        'variant': variant,
        'event': event,
        'timestamp': DateTime.now().millisecondsSinceEpoch,
      };
      
      if (parameters != null) {
        params.addAll(parameters);
      }

      await _analytics.logEvent(
        name: 'ab_test',
        parameters: params.map((key, value) => MapEntry(key, value as Object)),
      );
    } catch (e) {
      debugPrint('Failed to track A/B test: $e');
    }
  }

  /// Track search events
  static Future<void> trackSearch({
    required String query,
    required String category,
    required int resultsCount,
    required String? selectedResult,
  }) async {
    try {
      await _analytics.logSearch(
        searchTerm: query,
        parameters: {
          'category': category,
          'results_count': resultsCount,
          'selected_result': selectedResult ?? '',
          'timestamp': DateTime.now().millisecondsSinceEpoch,
        },
      );
    } catch (e) {
      debugPrint('Failed to track search: $e');
    }
  }

  /// Track tutorial completion
  static Future<void> trackTutorialComplete({
    required String tutorialId,
    required int stepCount,
    required int completedSteps,
    required int timeSpent,
  }) async {
    try {
      await _analytics.logEvent(
        name: 'tutorial_complete',
        parameters: {
          'tutorial_id': tutorialId,
          'step_count': stepCount,
          'completed_steps': completedSteps,
          'time_spent_seconds': timeSpent,
          'completion_rate': completedSteps / stepCount,
          'timestamp': DateTime.now().millisecondsSinceEpoch,
        },
      );
    } catch (e) {
      debugPrint('Failed to track tutorial completion: $e');
    }
  }
}

/// Analytics Service Provider
final analyticsServiceProvider = Provider<AnalyticsService>((ref) => AnalyticsService());

/// User Analytics Provider
final userAnalyticsProvider = FutureProvider.family<Map<String, dynamic>, Map<String, dynamic>>((ref, params) {
  return AnalyticsService.getAnalyticsData(
    userId: params['userId']!,
    startDate: params['startDate']!,
    endDate: params['endDate']!,
  );
});
