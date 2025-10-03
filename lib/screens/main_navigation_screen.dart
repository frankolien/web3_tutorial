import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'home_screen.dart';
import 'courses_screen.dart';
import 'lesson_factory_screen.dart';
import 'community_hub_screen.dart';
import 'advanced_dashboard_screen.dart';

/// Main navigation screen with persistent bottom navigation bar
class MainNavigationScreen extends ConsumerStatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  ConsumerState<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends ConsumerState<MainNavigationScreen> {
  int _selectedIndex = 0;

  // List of screens for each tab
  final List<Widget> _screens = [
    const HomeScreen(),
    const CoursesScreen(),
    const LessonFactoryScreen(),
    const CommunityHubScreen(),
    const AdvancedDashboardScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F0F),
      body: IndexedStack(
        index: _selectedIndex,
        children: _screens,
      ),
      bottomNavigationBar: _buildBottomNavigationBar(),
    );
  }

  Widget _buildBottomNavigationBar() {
    return Container(
      height: 80,
      padding: const EdgeInsets.symmetric(vertical: 8),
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
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Expanded(
            child: _buildNavItem(
              iconPath: 'assets/images/home.png',
              label: 'Home',
              index: 0,
            ),
          ),
          Expanded(
            child: _buildNavItem(
              iconPath: 'assets/images/book.png',
              label: 'Courses',
              index: 1,
            ),
          ),
          Expanded(
            child: _buildNavItem(
              iconPath: 'assets/images/pepicons-pencil--sword 1.png',
              label: 'Factory',
              index: 2,
            ),
          ),
          Expanded(
            child: _buildNavItem(
              iconPath: 'assets/images/people.png',
              label: 'Community',
              index: 3,
            ),
          ),
          Expanded(
            child: _buildNavItem(
              iconPath: 'assets/images/Code.png',
              label: 'Dashboard',
              index: 4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem({
    required String iconPath,
    required String label,
    required int index,
  }) {
    final isSelected = _selectedIndex == index;
    
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedIndex = index;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              iconPath,
              width: 20,
              height: 20,
              color: isSelected ? const Color(0xFF80D8EB) : Colors.white70,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                color: isSelected ? const Color(0xFF80D8EB) : Colors.white70,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

