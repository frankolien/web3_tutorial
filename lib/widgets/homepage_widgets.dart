import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/homepage_model.dart';

/// Welcome header widget
class WelcomeHeader extends StatelessWidget {
  final String levelText;
  final int currentStreak;
  final String displayName;

  const WelcomeHeader({
    super.key,
    required this.levelText,
    required this.currentStreak,
    required this.displayName,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    'Welcome ',
                    style: GoogleFonts.inter(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    displayName,
                    style: GoogleFonts.inter(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '👋',
                    style: GoogleFonts.inter(fontSize: 24),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                levelText,
                style: GoogleFonts.inter(
                  fontSize: 16,
                  color: Colors.white70,
                ),
              ),
            ],
          ),
        ),
        // Streak Card
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: const Color(0xFFFFD700).withOpacity(0.2),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: const Color(0xFFFFD700).withOpacity(0.3),
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '🔥',
                style: GoogleFonts.inter(fontSize: 16),
              ),
              const SizedBox(width: 4),
              Text(
                '$currentStreak days',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFFFFD700),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Progress section widget
class ProgressSection extends StatelessWidget {
  final ProgressStats progressStats;
  final String currentDate;
  final VoidCallback? onCompleteTask;
  final bool hasCompletedTaskToday;

  const ProgressSection({
    super.key,
    required this.progressStats,
    required this.currentDate,
    this.onCompleteTask,
    this.hasCompletedTaskToday = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Progress',
              style: GoogleFonts.inter(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
            Text(
              currentDate,
              style: GoogleFonts.inter(
                fontSize: 14,
                color: const Color(0xFF80D8EB),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _ProgressCard(
                iconPath: 'assets/images/Lightning.png',
                value: progressStats.xp.toString(),
                label: 'XP',
                color: const Color(0xFF80D8EB),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _ProgressCard(
                iconPath: 'assets/images/book.png',
                value: progressStats.lessonsCompleted.toString(),
                label: 'Lessons',
                color: const Color(0xFF10B981),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _ProgressCard(
                iconPath: 'assets/images/home-trend-up.png',
                value: progressStats.challengesCompleted.toString(),
                label: 'Challenge',
                color: const Color(0xFF8B5CF6),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: hasCompletedTaskToday ? null : onCompleteTask,
            style: ElevatedButton.styleFrom(
              backgroundColor: hasCompletedTaskToday 
                  ? const Color(0xFF10B981) 
                  : const Color(0xFF80D8EB),
              foregroundColor: hasCompletedTaskToday ? Colors.white : Colors.black,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 0,
            ),
            child: Text(
              hasCompletedTaskToday 
                  ? 'Task Completed ✓' 
                  : 'Complete Today\'s task',
              style: GoogleFonts.inter(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Progress card widget
class _ProgressCard extends StatelessWidget {
  final String iconPath;
  final String value;
  final String label;
  final Color color;

  const _ProgressCard({
    required this.iconPath,
    required this.value,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1A2B2E),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Image.asset(
            iconPath,
            width: 24,
            height: 24,
            color: color,
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: GoogleFonts.inter(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 12,
              color: Colors.white70,
            ),
          ),
        ],
      ),
    );
  }
}

/// Continue learning section widget
class ContinueLearningSection extends StatelessWidget {
  final List<Lesson> lessons;
  final Function(Lesson)? onLessonTap;
  final VoidCallback? onViewAll;

  const ContinueLearningSection({
    super.key,
    required this.lessons,
    this.onLessonTap,
    this.onViewAll,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Continue Learning',
              style: GoogleFonts.inter(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
            GestureDetector(
              onTap: onViewAll,
              child: Text(
                'View All >',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: const Color(0xFF80D8EB),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        ...lessons.take(1).map((lesson) => LessonCard(
          lesson: lesson,
          onTap: () => onLessonTap?.call(lesson),
        )),
      ],
    );
  }
}

/// Lesson card widget
class LessonCard extends StatelessWidget {
  final Lesson lesson;
  final VoidCallback? onTap;

  const LessonCard({
    super.key,
    required this.lesson,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1A2B2E),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  lesson.title,
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: _getColorFromHex(lesson.difficultyColor).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: _getColorFromHex(lesson.difficultyColor).withOpacity(0.3),
                    width: 1,
                  ),
                ),
                child: Text(
                  lesson.difficulty,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: _getColorFromHex(lesson.difficultyColor),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Text(
                '⚡ ${lesson.xpReward} XP',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: Colors.white70,
                ),
              ),
              const SizedBox(width: 16),
              Text(
                '🕒 ${lesson.durationMinutes} min',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: Colors.white70,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            lesson.description,
            style: GoogleFonts.inter(
              fontSize: 14,
              color: Colors.white70,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onTap,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF80D8EB),
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                elevation: 0,
              ),
              child: Text(
                'Complete Today\'s task',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getColorFromHex(String hexColor) {
    final hexCode = hexColor.replaceAll('#', '');
    return Color(int.parse('FF$hexCode', radix: 16));
  }
}

/// Today's challenge section widget
class TodaysChallengeSection extends StatelessWidget {
  final List<Challenge> challenges;
  final Function(Challenge)? onChallengeTap;
  final VoidCallback? onViewAll;

  const TodaysChallengeSection({
    super.key,
    required this.challenges,
    this.onChallengeTap,
    this.onViewAll,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Today\'s Challenge',
              style: GoogleFonts.inter(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
            GestureDetector(
              onTap: onViewAll,
              child: Text(
                'View All >',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: const Color(0xFF80D8EB),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        ...challenges.take(1).map((challenge) => ChallengeCard(
          challenge: challenge,
          onTap: () => onChallengeTap?.call(challenge),
        )),
      ],
    );
  }
}

/// Challenge card widget
class ChallengeCard extends StatelessWidget {
  final Challenge challenge;
  final VoidCallback? onTap;

  const ChallengeCard({
    super.key,
    required this.challenge,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1A2B2E),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  challenge.title,
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: _getColorFromHex(challenge.difficultyColor).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: _getColorFromHex(challenge.difficultyColor).withOpacity(0.3),
                    width: 1,
                  ),
                ),
                child: Text(
                  challenge.difficulty,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: _getColorFromHex(challenge.difficultyColor),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            challenge.description,
            style: GoogleFonts.inter(
              fontSize: 14,
              color: Colors.white70,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onTap,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF80D8EB),
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                elevation: 0,
              ),
              child: Text(
                'Start Challenge',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getColorFromHex(String hexColor) {
    final hexCode = hexColor.replaceAll('#', '');
    return Color(int.parse('FF$hexCode', radix: 16));
  }
}

/// Bottom navigation bar widget
class HomepageBottomNavigation extends StatelessWidget {
  final int selectedIndex;
  final Function(int)? onTap;

  const HomepageBottomNavigation({
    super.key,
    required this.selectedIndex,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: const BoxDecoration(
        color: Color(0xFF1A2B2E),
        border: Border(
          top: BorderSide(
            color: Color(0xFF2A2A2A),
            width: 1,
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _NavItem(
            iconPath: 'assets/images/home.png',
            label: 'Home',
            isSelected: selectedIndex == 0,
            onTap: () => onTap?.call(0),
          ),
          _NavItem(
            iconPath: 'assets/images/book.png',
            label: 'Courses',
            isSelected: selectedIndex == 1,
            onTap: () => onTap?.call(1),
          ),
          _NavItem(
            iconPath: 'assets/images/pepicons-pencil--sword 1.png',
            label: 'Challenges',
            isSelected: selectedIndex == 2,
            onTap: () => onTap?.call(2),
          ),
          _NavItem(
            iconPath: 'assets/images/people.png',
            label: 'Community',
            isSelected: selectedIndex == 3,
            onTap: () => onTap?.call(3),
          ),
          _NavItem(
            iconPath: 'assets/images/Code.png',
            label: 'Profile',
            isSelected: selectedIndex == 4,
            onTap: () => onTap?.call(4),
          ),
        ],
      ),
    );
  }
}

/// Navigation item widget
class _NavItem extends StatelessWidget {
  final String iconPath;
  final String label;
  final bool isSelected;
  final VoidCallback? onTap;

  const _NavItem({
    required this.iconPath,
    required this.label,
    required this.isSelected,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset(
            iconPath,
            width: 24,
            height: 24,
            color: isSelected ? const Color(0xFF80D8EB) : Colors.white70,
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 12,
              color: isSelected ? const Color(0xFF80D8EB) : Colors.white70,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}
