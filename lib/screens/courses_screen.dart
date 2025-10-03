import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/firestore_schema.dart';
import '../widgets/course_widgets.dart';
import 'course_detail_screen.dart';

class CoursesScreen extends ConsumerStatefulWidget {
  const CoursesScreen({super.key});

  @override
  ConsumerState<CoursesScreen> createState() => _CoursesScreenState();
}

class _CoursesScreenState extends ConsumerState<CoursesScreen> {
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          // Header Section
          _buildHeader(),
          
          // Learning Paths Content
          Expanded(
            child: _buildLearningPathsList(),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title with decorative brackets
          Row(
            children: [
              Text(
                '[',
                style: GoogleFonts.inter(
                  fontSize: 32,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              Text(
                ' Learning Paths ',
                style: GoogleFonts.inter(
                  fontSize: 32,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              Text(
                ']',
                style: GoogleFonts.inter(
                  fontSize: 32,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 8),
          
          // Subtitle
          Text(
            'Choose your journey to Solana mastery',
            style: GoogleFonts.inter(
              fontSize: 16,
              fontWeight: FontWeight.w400,
              color: Colors.white70,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLearningPathsList() {
    final learningPaths = _getSampleLearningPaths();
    
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      itemCount: learningPaths.length,
      itemBuilder: (context, index) {
        final path = learningPaths[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 16.0),
          child: CoursePathCard(
            coursePath: path,
            onTap: () => _handleCourseTap(path),
          ),
        );
      },
    );
  }

  void _handleCourseTap(CoursePathDocument coursePath) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CourseDetailScreen(course: coursePath),
      ),
    );
  }

  List<CoursePathDocument> _getSampleLearningPaths() {
    final now = DateTime.now();
    
    return [
      CoursePathDocument(
        id: 'solana-fundamentals',
        title: 'Solana Fundamentals',
        description: 'Begin your journey into Solana blockchain development with fundamental concepts',
        totalLessons: 12,
        totalDurationMinutes: 150, // 2h 30min
        difficulty: 'Beginner',
        difficultyColor: CoursePathDocument.getDifficultyColor('Beginner'),
        progressPercentage: 0.35, // 35% progress
        createdAt: now,
        updatedAt: now,
      ),
      CoursePathDocument(
        id: 'anchor-framework',
        title: 'Anchor Framework',
        description: 'Build dApps with Anchor',
        totalLessons: 14,
        totalDurationMinutes: 181, // 3h 1min
        difficulty: 'Intermediate',
        difficultyColor: CoursePathDocument.getDifficultyColor('Intermediate'),
        progressPercentage: 0.0, // Not started
        createdAt: now,
        updatedAt: now,
      ),
      CoursePathDocument(
        id: 'advanced-programs',
        title: 'Advanced Programs & Architecture',
        description: 'Master complex program structures and advanced Solana development patterns',
        totalLessons: 8,
        totalDurationMinutes: 270, // 4h 30min
        difficulty: 'Advanced',
        difficultyColor: CoursePathDocument.getDifficultyColor('Advanced'),
        progressPercentage: 0.65, // 65% progress
        createdAt: now,
        updatedAt: now,
      ),
      CoursePathDocument(
        id: 'defi-mastery',
        title: 'DeFi Development Mastery',
        description: 'Build sophisticated DeFi protocols and understand advanced financial primitives',
        totalLessons: 12,
        totalDurationMinutes: 150, // 2h 30min
        difficulty: 'Expert',
        difficultyColor: CoursePathDocument.getDifficultyColor('Expert'),
        progressPercentage: 0.0, // Not started
        createdAt: now,
        updatedAt: now,
      ),
    ];
  }
}
