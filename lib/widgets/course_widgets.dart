import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/firestore_schema.dart';

class CoursePathCard extends StatelessWidget {
  final CoursePathDocument coursePath;
  final VoidCallback? onTap;

  const CoursePathCard({
    super.key,
    required this.coursePath,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20.0),
        decoration: BoxDecoration(
          color: const Color(0xFF1A1A1A),
          borderRadius: BorderRadius.circular(16.0),
          border: Border.all(
            color: Colors.white.withOpacity(0.1),
            width: 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 8.0,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title and Difficulty Tag
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    coursePath.title,
                    style: GoogleFonts.inter(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                _buildDifficultyTag(),
              ],
            ),
            
            const SizedBox(height: 12),
            
            // Lessons and Duration Info
            Row(
              children: [
                _buildInfoChip(
                  icon: Icons.play_circle_outline,
                  text: '${coursePath.totalLessons} lessons',
                ),
                const SizedBox(width: 16),
                _buildInfoChip(
                  icon: Icons.access_time,
                  text: coursePath.formattedDuration,
                ),
              ],
            ),
            
            const SizedBox(height: 12),
            
            // Description
            Text(
              coursePath.description,
              style: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.w400,
                color: Colors.white70,
                height: 1.4,
              ),
            ),
            
            // Progress Bar (only show if progress > 0)
            if (coursePath.progressPercentage > 0) ...[
              const SizedBox(height: 16),
              _buildProgressBar(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDifficultyTag() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: _getDifficultyColor().withOpacity(0.2),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: _getDifficultyColor().withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Text(
        coursePath.difficulty,
        style: GoogleFonts.inter(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: _getDifficultyColor(),
        ),
      ),
    );
  }

  Widget _buildInfoChip({
    required IconData icon,
    required String text,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: 16,
          color: Colors.white60,
        ),
        const SizedBox(width: 6),
        Text(
          text,
          style: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w400,
            color: Colors.white60,
          ),
        ),
      ],
    );
  }

  Widget _buildProgressBar() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Progress',
              style: GoogleFonts.inter(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: Colors.white70,
              ),
            ),
            Text(
              '${(coursePath.progressPercentage * 100).round()}%',
              style: GoogleFonts.inter(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF80D8EB),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          height: 6,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.1),
            borderRadius: BorderRadius.circular(3),
          ),
          child: FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: coursePath.progressPercentage,
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFF80D8EB),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Color _getDifficultyColor() {
    switch (coursePath.difficulty.toLowerCase()) {
      case 'beginner':
        return const Color(0xFF10B981); // Green
      case 'intermediate':
        return const Color(0xFF8B5CF6); // Purple
      case 'advanced':
        return const Color(0xFFF59E0B); // Orange
      case 'expert':
        return const Color(0xFFEF4444); // Red
      default:
        return const Color(0xFF10B981); // Default to green
    }
  }
}

/// Bottom Navigation Bar for Courses and other screens
class CoursesBottomNavigation extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onTap;

  const CoursesBottomNavigation({
    super.key,
    required this.selectedIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 80,
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
        border: Border.all(
          color: Colors.white.withOpacity(0.1),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildNavItem(
            icon: Icons.home_outlined,
            label: 'Home',
            index: 0,
            isSelected: selectedIndex == 0,
          ),
          _buildNavItem(
            icon: Icons.menu_book_outlined,
            label: 'Courses',
            index: 1,
            isSelected: selectedIndex == 1,
          ),
          _buildNavItem(
            icon: Icons.emoji_events_outlined,
            label: 'Challenges',
            index: 2,
            isSelected: selectedIndex == 2,
          ),
          _buildNavItem(
            icon: Icons.groups_outlined,
            label: 'Community',
            index: 3,
            isSelected: selectedIndex == 3,
          ),
          _buildNavItem(
            icon: Icons.person_outline,
            label: 'Profile',
            index: 4,
            isSelected: selectedIndex == 4,
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem({
    required IconData icon,
    required String label,
    required int index,
    required bool isSelected,
  }) {
    return GestureDetector(
      onTap: () => onTap(index),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 24,
              color: isSelected 
                  ? const Color(0xFF80D8EB)
                  : Colors.white54,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: isSelected 
                    ? const Color(0xFF80D8EB)
                    : Colors.white54,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
