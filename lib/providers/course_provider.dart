import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/firebase_service.dart';

// Course model
class Course {
  final String id;
  final String title;
  final String description;
  final String level;
  final int lessonCount;
  final int durationMinutes;
  final String imageUrl;
  final List<String> lessonIds;
  final DateTime createdAt;
  final bool isPublished;

  const Course({
    required this.id,
    required this.title,
    required this.description,
    required this.level,
    required this.lessonCount,
    required this.durationMinutes,
    required this.imageUrl,
    required this.lessonIds,
    required this.createdAt,
    this.isPublished = true,
  });

  factory Course.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Course(
      id: doc.id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      level: data['level'] ?? 'Beginner',
      lessonCount: data['lessonCount'] ?? 0,
      durationMinutes: data['durationMinutes'] ?? 0,
      imageUrl: data['imageUrl'] ?? '',
      lessonIds: List<String>.from(data['lessonIds'] ?? []),
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      isPublished: data['isPublished'] ?? true,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'title': title,
      'description': description,
      'level': level,
      'lessonCount': lessonCount,
      'durationMinutes': durationMinutes,
      'imageUrl': imageUrl,
      'lessonIds': lessonIds,
      'createdAt': Timestamp.fromDate(createdAt),
      'isPublished': isPublished,
    };
  }
}

// Lesson model
class Lesson {
  final String id;
  final String courseId;
  final String title;
  final String description;
  final String type; // 'theory', 'hands-on', 'quiz'
  final int durationMinutes;
  final String content;
  final List<String> codeExamples;
  final int xpReward;
  final int order;
  final bool isPublished;

  const Lesson({
    required this.id,
    required this.courseId,
    required this.title,
    required this.description,
    required this.type,
    required this.durationMinutes,
    required this.content,
    required this.codeExamples,
    required this.xpReward,
    required this.order,
    this.isPublished = true,
  });

  factory Lesson.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Lesson(
      id: doc.id,
      courseId: data['courseId'] ?? '',
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      type: data['type'] ?? 'theory',
      durationMinutes: data['durationMinutes'] ?? 0,
      content: data['content'] ?? '',
      codeExamples: List<String>.from(data['codeExamples'] ?? []),
      xpReward: data['xpReward'] ?? 50,
      order: data['order'] ?? 0,
      isPublished: data['isPublished'] ?? true,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'courseId': courseId,
      'title': title,
      'description': description,
      'type': type,
      'durationMinutes': durationMinutes,
      'content': content,
      'codeExamples': codeExamples,
      'xpReward': xpReward,
      'order': order,
      'isPublished': isPublished,
    };
  }
}

// Courses provider
final coursesProvider = StreamProvider<List<Course>>((ref) {
  return FirebaseService.courses
      .where('isPublished', isEqualTo: true)
      .orderBy('createdAt', descending: false)
      .snapshots()
      .map((snapshot) {
        return snapshot.docs.map((doc) => Course.fromFirestore(doc)).toList();
      });
});

// Course by ID provider
final courseByIdProvider = StreamProvider.family<Course?, String>((ref, courseId) {
  return FirebaseService.courses
      .doc(courseId)
      .snapshots()
      .map((doc) {
        if (doc.exists) {
          return Course.fromFirestore(doc);
        }
        return null;
      });
});

// Lessons by course ID provider
final lessonsByCourseProvider = StreamProvider.family<List<Lesson>, String>((ref, courseId) {
  return FirebaseService.lessons
      .where('courseId', isEqualTo: courseId)
      .where('isPublished', isEqualTo: true)
      .orderBy('order', descending: false)
      .snapshots()
      .map((snapshot) {
        return snapshot.docs.map((doc) => Lesson.fromFirestore(doc)).toList();
      });
});

// Lesson by ID provider
final lessonByIdProvider = StreamProvider.family<Lesson?, String>((ref, lessonId) {
  return FirebaseService.lessons
      .doc(lessonId)
      .snapshots()
      .map((doc) {
        if (doc.exists) {
          return Lesson.fromFirestore(doc);
        }
        return null;
      });
});

// Course service provider
final courseServiceProvider = Provider<CourseService>((ref) {
  return CourseService();
});

class CourseService {
  // Get featured courses
  Future<List<Course>> getFeaturedCourses() async {
    final snapshot = await FirebaseService.courses
        .where('isPublished', isEqualTo: true)
        .orderBy('createdAt', descending: true)
        .limit(6)
        .get();

    return snapshot.docs.map((doc) => Course.fromFirestore(doc)).toList();
  }

  // Get courses by level
  Future<List<Course>> getCoursesByLevel(String level) async {
    final snapshot = await FirebaseService.courses
        .where('isPublished', isEqualTo: true)
        .where('level', isEqualTo: level)
        .orderBy('createdAt', descending: false)
        .get();

    return snapshot.docs.map((doc) => Course.fromFirestore(doc)).toList();
  }

  // Search courses
  Future<List<Course>> searchCourses(String query) async {
    final snapshot = await FirebaseService.courses
        .where('isPublished', isEqualTo: true)
        .get();

    final courses = snapshot.docs.map((doc) => Course.fromFirestore(doc)).toList();
    
    return courses.where((course) {
      return course.title.toLowerCase().contains(query.toLowerCase()) ||
             course.description.toLowerCase().contains(query.toLowerCase());
    }).toList();
  }

  // Get course progress
  Future<Map<String, dynamic>> getCourseProgress(String courseId, String userId) async {
    final progressDoc = await FirebaseService.userProgress
        .doc(userId)
        .collection('courses')
        .doc(courseId)
        .get();

    if (progressDoc.exists) {
      return progressDoc.data() as Map<String, dynamic>;
    }

    return {
      'completedLessons': [],
      'totalLessons': 0,
      'progress': 0.0,
      'lastAccessed': null,
    };
  }

  // Update course progress
  Future<void> updateCourseProgress(String courseId, String userId, String lessonId) async {
    final progressRef = FirebaseService.userProgress
        .doc(userId)
        .collection('courses')
        .doc(courseId);

    final progressDoc = await progressRef.get();
    final data = progressDoc.data();
    final completedLessons = List<String>.from(data?['completedLessons'] ?? []);

    if (!completedLessons.contains(lessonId)) {
      completedLessons.add(lessonId);
      
      // Get total lessons count
      final courseDoc = await FirebaseService.courses.doc(courseId).get();
      final courseData = courseDoc.data() as Map<String, dynamic>?;
      final totalLessons = courseData?['lessonCount'] ?? 0;
      final progress = completedLessons.length / totalLessons;

      await progressRef.set({
        'completedLessons': completedLessons,
        'totalLessons': totalLessons,
        'progress': progress,
        'lastAccessed': DateTime.now(),
      }, SetOptions(merge: true));
    }
  }
}
