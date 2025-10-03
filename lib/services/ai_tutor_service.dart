import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// AI Tutor Service for providing personalized learning assistance
class AiTutorService {
  static final Dio _dio = Dio();
  static const String _baseUrl = 'https://api.openai.com/v1';
  static const String _model = 'gpt-4';

  /// Get AI-powered code review and suggestions
  static Future<AiCodeReview> reviewCode({
    required String code,
    required String lessonId,
    required String language,
  }) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) throw Exception('User not authenticated');

      final prompt = _buildCodeReviewPrompt(code, language, lessonId);
      
      final response = await _dio.post(
        '$_baseUrl/chat/completions',
        options: Options(
          headers: {
            'Authorization': 'Bearer ${_getApiKey()}',
            'Content-Type': 'application/json',
          },
        ),
        data: {
          'model': _model,
          'messages': [
            {
              'role': 'system',
              'content': 'You are an expert Solana developer and educator. Provide constructive feedback on student code.',
            },
            {
              'role': 'user',
              'content': prompt,
            },
          ],
          'max_tokens': 1000,
          'temperature': 0.7,
        },
      );

      final content = response.data['choices'][0]['message']['content'];
      return _parseCodeReview(content);
    } catch (e) {
      throw Exception('Failed to get AI code review: $e');
    }
  }

  /// Get personalized learning recommendations
  static Future<List<LearningRecommendation>> getRecommendations({
    required String userId,
    required Map<String, dynamic> userProgress,
  }) async {
    try {
      final prompt = _buildRecommendationPrompt(userProgress);
      
      final response = await _dio.post(
        '$_baseUrl/chat/completions',
        options: Options(
          headers: {
            'Authorization': 'Bearer ${_getApiKey()}',
            'Content-Type': 'application/json',
          },
        ),
        data: {
          'model': _model,
          'messages': [
            {
              'role': 'system',
              'content': 'You are a personalized learning assistant for Solana development. Analyze user progress and suggest next steps.',
            },
            {
              'role': 'user',
              'content': prompt,
            },
          ],
          'max_tokens': 800,
          'temperature': 0.8,
        },
      );

      final content = response.data['choices'][0]['message']['content'];
      return _parseRecommendations(content);
    } catch (e) {
      throw Exception('Failed to get AI recommendations: $e');
    }
  }

  /// Get AI explanation for complex concepts
  static Future<String> explainConcept({
    required String concept,
    required String userLevel,
    required String context,
  }) async {
    try {
      final prompt = _buildExplanationPrompt(concept, userLevel, context);
      
      final response = await _dio.post(
        '$_baseUrl/chat/completions',
        options: Options(
          headers: {
            'Authorization': 'Bearer ${_getApiKey()}',
            'Content-Type': 'application/json',
          },
        ),
        data: {
          'model': _model,
          'messages': [
            {
              'role': 'system',
              'content': 'You are an expert educator who explains complex blockchain concepts in simple terms.',
            },
            {
              'role': 'user',
              'content': prompt,
            },
          ],
          'max_tokens': 600,
          'temperature': 0.6,
        },
      );

      return response.data['choices'][0]['message']['content'];
    } catch (e) {
      throw Exception('Failed to get AI explanation: $e');
    }
  }

  /// Generate practice problems based on user level
  static Future<List<PracticeProblem>> generatePracticeProblems({
    required String topic,
    required String difficulty,
    required int count,
  }) async {
    try {
      final prompt = _buildPracticeProblemPrompt(topic, difficulty, count);
      
      final response = await _dio.post(
        '$_baseUrl/chat/completions',
        options: Options(
          headers: {
            'Authorization': 'Bearer ${_getApiKey()}',
            'Content-Type': 'application/json',
          },
        ),
        data: {
          'model': _model,
          'messages': [
            {
              'role': 'system',
              'content': 'You are an expert Solana developer who creates educational practice problems.',
            },
            {
              'role': 'user',
              'content': prompt,
            },
          ],
          'max_tokens': 1200,
          'temperature': 0.8,
        },
      );

      final content = response.data['choices'][0]['message']['content'];
      return _parsePracticeProblems(content);
    } catch (e) {
      throw Exception('Failed to generate practice problems: $e');
    }
  }

  /// Get AI-powered debugging help
  static Future<DebuggingHelp> getDebuggingHelp({
    required String code,
    required String error,
    required String context,
  }) async {
    try {
      final prompt = _buildDebuggingPrompt(code, error, context);
      
      final response = await _dio.post(
        '$_baseUrl/chat/completions',
        options: Options(
          headers: {
            'Authorization': 'Bearer ${_getApiKey()}',
            'Content-Type': 'application/json',
          },
        ),
        data: {
          'model': _model,
          'messages': [
            {
              'role': 'system',
              'content': 'You are an expert Solana developer who helps debug code issues.',
            },
            {
              'role': 'user',
              'content': prompt,
            },
          ],
          'max_tokens': 800,
          'temperature': 0.5,
        },
      );

      final content = response.data['choices'][0]['message']['content'];
      return _parseDebuggingHelp(content);
    } catch (e) {
      throw Exception('Failed to get debugging help: $e');
    }
  }

  // Helper methods
  static String _getApiKey() {
    // In production, this should be stored securely
    return const String.fromEnvironment('OPENAI_API_KEY', defaultValue: '');
  }

  static String _buildCodeReviewPrompt(String code, String language, String lessonId) {
    return '''
Please review this $language code for lesson $lessonId:

```$language
$code
```

Provide:
1. Overall assessment (1-10)
2. What's working well
3. Areas for improvement
4. Specific suggestions
5. Best practices to follow
6. Potential issues or bugs

Format your response as a structured review.
''';
  }

  static String _buildRecommendationPrompt(Map<String, dynamic> userProgress) {
    return '''
Based on this user progress data, suggest personalized learning recommendations:

User Progress: ${jsonEncode(userProgress)}

Provide:
1. Next recommended lessons (with reasons)
2. Skills to focus on
3. Practice areas
4. Learning path suggestions
5. Time estimates

Format as actionable recommendations.
''';
  }

  static String _buildExplanationPrompt(String concept, String userLevel, String context) {
    return '''
Explain the concept "$concept" for a $userLevel level student in the context of $context.

Make it:
- Clear and understandable
- Include practical examples
- Relate to Solana development
- Provide analogies if helpful
- Keep it concise but comprehensive
''';
  }

  static String _buildPracticeProblemPrompt(String topic, String difficulty, int count) {
    return '''
Generate $count practice problems about $topic for $difficulty level students.

Each problem should include:
- Clear problem statement
- Expected learning outcome
- Difficulty level
- Sample solution approach
- Key concepts covered

Format as structured practice problems.
''';
  }

  static String _buildDebuggingPrompt(String code, String error, String context) {
    return '''
Help debug this Solana code:

Code:
```rust
$code
```

Error:
$error

Context: $context

Provide:
1. Root cause analysis
2. Step-by-step solution
3. Prevention tips
4. Related concepts to review
5. Alternative approaches

Format as structured debugging help.
''';
  }

  static AiCodeReview _parseCodeReview(String content) {
    // Parse AI response into structured format
    final lines = content.split('\n');
    int score = 7; // Default score
    String assessment = '';
    List<String> positives = [];
    List<String> improvements = [];
    List<String> suggestions = [];

    // Simple parsing logic - in production, use more sophisticated parsing
    for (int i = 0; i < lines.length; i++) {
      final line = lines[i].trim();
      if (line.contains('assessment') || line.contains('score')) {
        final scoreMatch = RegExp(r'(\d+)').firstMatch(line);
        if (scoreMatch != null) {
          score = int.parse(scoreMatch.group(1)!);
        }
      } else if (line.contains('working well') || line.contains('good')) {
        positives.add(line);
      } else if (line.contains('improvement') || line.contains('better')) {
        improvements.add(line);
      } else if (line.contains('suggestion') || line.contains('recommend')) {
        suggestions.add(line);
      }
    }

    return AiCodeReview(
      score: score,
      assessment: assessment.isNotEmpty ? assessment : content,
      positives: positives,
      improvements: improvements,
      suggestions: suggestions,
    );
  }

  static List<LearningRecommendation> _parseRecommendations(String content) {
    // Parse AI response into structured recommendations
    final lines = content.split('\n');
    final recommendations = <LearningRecommendation>[];

    for (final line in lines) {
      if (line.trim().isNotEmpty && !line.startsWith('#')) {
        recommendations.add(LearningRecommendation(
          title: line.length > 50 ? line.substring(0, 50) + '...' : line,
          description: line,
          priority: 'medium',
          estimatedTime: '15 min',
        ));
      }
    }

    return recommendations.take(5).toList();
  }

  static List<PracticeProblem> _parsePracticeProblems(String content) {
    // Parse AI response into structured practice problems
    final problems = <PracticeProblem>[];
    final sections = content.split(RegExp(r'\n\d+\.'));

    for (int i = 1; i < sections.length && i <= 3; i++) {
      final section = sections[i].trim();
      if (section.isNotEmpty) {
        problems.add(PracticeProblem(
          id: 'ai_problem_$i',
          title: 'AI Generated Problem $i',
          description: section,
          difficulty: 'medium',
          topic: 'general',
          hints: ['Think about the core concepts', 'Consider edge cases'],
        ));
      }
    }

    return problems;
  }

  static DebuggingHelp _parseDebuggingHelp(String content) {
    return DebuggingHelp(
      rootCause: 'Analysis needed',
      solution: content,
      prevention: 'Follow best practices',
      relatedConcepts: ['Error handling', 'Account validation'],
    );
  }
}

/// AI Code Review Result
class AiCodeReview {
  final int score;
  final String assessment;
  final List<String> positives;
  final List<String> improvements;
  final List<String> suggestions;

  const AiCodeReview({
    required this.score,
    required this.assessment,
    required this.positives,
    required this.improvements,
    required this.suggestions,
  });
}

/// Learning Recommendation
class LearningRecommendation {
  final String title;
  final String description;
  final String priority;
  final String estimatedTime;

  const LearningRecommendation({
    required this.title,
    required this.description,
    required this.priority,
    required this.estimatedTime,
  });
}

/// Practice Problem
class PracticeProblem {
  final String id;
  final String title;
  final String description;
  final String difficulty;
  final String topic;
  final List<String> hints;

  const PracticeProblem({
    required this.id,
    required this.title,
    required this.description,
    required this.difficulty,
    required this.topic,
    required this.hints,
  });
}

/// Debugging Help
class DebuggingHelp {
  final String rootCause;
  final String solution;
  final String prevention;
  final List<String> relatedConcepts;

  const DebuggingHelp({
    required this.rootCause,
    required this.solution,
    required this.prevention,
    required this.relatedConcepts,
  });
}

/// AI Tutor Service Provider
final aiTutorServiceProvider = Provider<AiTutorService>((ref) => AiTutorService());

/// AI Code Review Provider
final aiCodeReviewProvider = FutureProvider.family<AiCodeReview, Map<String, String>>((ref, params) {
  return AiTutorService.reviewCode(
    code: params['code']!,
    lessonId: params['lessonId']!,
    language: params['language']!,
  );
});

/// AI Recommendations Provider
final aiRecommendationsProvider = FutureProvider.family<List<LearningRecommendation>, Map<String, dynamic>>((ref, params) {
  return AiTutorService.getRecommendations(
    userId: params['userId']!,
    userProgress: params['progress']!,
  );
});
