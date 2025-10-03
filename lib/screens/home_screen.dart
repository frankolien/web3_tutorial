import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/homepage_provider.dart';
import '../widgets/homepage_widgets.dart';
import '../widgets/ide_widget.dart';
import '../models/homepage_model.dart';
import '../services/lesson_service.dart';
import '../services/progress_service.dart';
import 'lesson_detail_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  @override
  void initState() {
    super.initState();
    // Initialize daily activity tracking
    _initializeDailyActivity();
  }

  Future<void> _initializeDailyActivity() async {
    try {
      await ProgressService.updateDailyActivity();
      // Refresh progress data after updating daily activity
      ref.invalidate(userProgressProvider);
    } catch (e) {
      print('Failed to initialize daily activity: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final progressStats = ref.watch(progressStatsProvider);
    final availableLessons = ref.watch(availableLessonsProvider);
    final todaysChallenges = ref.watch(todaysChallengesProvider);
    final currentStreak = ref.watch(currentStreakProvider);
    final userLevel = ref.watch(userLevelProvider);
    final userDisplayName = ref.watch(userDisplayNameProvider);
    final currentDate = ref.watch(currentDateProvider);
    final taskCompletion = ref.watch(taskCompletionProvider);

    return SafeArea(
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              
              // Welcome Header
              WelcomeHeader(
                levelText: userLevel,
                currentStreak: currentStreak,
                displayName: userDisplayName,
              ),
              
              const SizedBox(height: 24),
              
              // Progress Section
              taskCompletion.when(
                data: (hasCompleted) => ProgressSection(
                  progressStats: progressStats,
                  currentDate: currentDate,
                  onCompleteTask: _handleCompleteTodaysTask,
                  hasCompletedTaskToday: hasCompleted,
                ),
                loading: () => ProgressSection(
                  progressStats: progressStats,
                  currentDate: currentDate,
                  onCompleteTask: _handleCompleteTodaysTask,
                  hasCompletedTaskToday: false,
                ),
                error: (_, __) => ProgressSection(
                  progressStats: progressStats,
                  currentDate: currentDate,
                  onCompleteTask: _handleCompleteTodaysTask,
                  hasCompletedTaskToday: false,
                ),
              ),
              
              const SizedBox(height: 24),
              
              // Continue Learning Section
              ContinueLearningSection(
                lessons: availableLessons,
                onLessonTap: _handleLessonTap,
                onViewAll: _handleViewAllLessons,
              ),
              
              const SizedBox(height: 24),
              
              // Today's Challenge Section
              TodaysChallengeSection(
                challenges: todaysChallenges,
                onChallengeTap: _handleChallengeTap,
                onViewAll: _handleViewAllChallenges,
              ),
              
              const SizedBox(height: 24),
              
              // IDE Demo Section
              _buildIdeDemoSection(),
              
              const SizedBox(height: 100), // Space for bottom navigation
            ],
          ),
        ),
      ),
    );
  }

  // Event handlers
  void _handleCompleteTodaysTask() async {
    try {
      await HomepageService.completeTodaysTask();
      // Refresh the progress data
      ref.invalidate(userProgressProvider);
      ref.invalidate(taskCompletionProvider);
      _showSnackBar('Task completed! +50 XP earned');
    } catch (e) {
      _showSnackBar('Failed to complete task: $e');
    }
  }

  void _handleLessonTap(Lesson lesson) {
    try {
      final lessonDocument = LessonService.getLessonById(lesson.id);
      if (lessonDocument != null) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => LessonDetailScreen(lesson: lessonDocument),
          ),
        );
      } else {
        _showSnackBar('Lesson not found: ${lesson.title}');
      }
    } catch (e) {
      _showSnackBar('Lesson not found: ${lesson.title}');
    }
  }

  void _handleChallengeTap(Challenge challenge) {
    HomepageService.startChallenge(challenge.id);
    _showSnackBar('Starting challenge: ${challenge.title}');
  }

  void _handleViewAllLessons() {
    _showSnackBar('Navigating to all lessons...');
    // TODO: Navigate to lessons screen
  }

  void _handleViewAllChallenges() {
    _showSnackBar('Navigating to all challenges...');
    // TODO: Navigate to challenges screen
  }


  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: const Color(0xFF1D4ED8),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Widget _buildIdeDemoSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Try the IDE',
              style: GoogleFonts.inter(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFF80D8EB).withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'NEW',
                style: GoogleFonts.inter(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF80D8EB),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        const IdeWidget(
          lessonId: 'demo-lesson',
          starterCode: '''// Welcome to Solana IDE!
// Write your first Solana program here

use solana_program::{
    account_info::AccountInfo,
    entrypoint,
    entrypoint::ProgramResult,
    pubkey::Pubkey,
};

entrypoint!(process_instruction);

pub fn process_instruction(
    program_id: &Pubkey,
    accounts: &[AccountInfo],
    instruction_data: &[u8],
) -> ProgramResult {
    // Your code here
    Ok(())
}''',
        ),
      ],
    );
  }







}