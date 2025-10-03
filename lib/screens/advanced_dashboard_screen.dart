import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';

/// Advanced Dashboard Screen with comprehensive analytics and insights
class AdvancedDashboardScreen extends ConsumerStatefulWidget {
  const AdvancedDashboardScreen({super.key});

  @override
  ConsumerState<AdvancedDashboardScreen> createState() => _AdvancedDashboardScreenState();
}

class _AdvancedDashboardScreenState extends ConsumerState<AdvancedDashboardScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF000000),
      body: SafeArea(
        child: Column(
          children: [
            // Header
            _buildHeader(),
            
            // Tab Bar
            _buildTabBar(),
            
            // Tab Content
            Expanded(
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildOverviewTab(),
                    _buildAnalyticsTab(),
                    _buildAchievementsTab(),
                    _buildWeb3Tab(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.dashboard,
                color: const Color(0xFF80D8EB),
                size: 28,
              ),
              const SizedBox(width: 12),
              Text(
                'Dashboard',
                style: GoogleFonts.inter(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFF80D8EB).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  'PRO',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF80D8EB),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Track your learning progress and Web3 journey',
            style: GoogleFonts.inter(
              fontSize: 14,
              color: Colors.white70,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(12),
      ),
      child: TabBar(
        controller: _tabController,
        indicator: BoxDecoration(
          color: const Color(0xFF80D8EB),
          borderRadius: BorderRadius.circular(12),
        ),
        labelColor: Colors.black,
        unselectedLabelColor: Colors.white70,
        labelStyle: GoogleFonts.inter(
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
        tabs: const [
          Tab(text: 'Overview'),
          Tab(text: 'Analytics'),
          Tab(text: 'Achievements'),
          Tab(text: 'Web3'),
        ],
      ),
    );
  }

  Widget _buildOverviewTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          // Quick Stats
          _buildQuickStats(),
          const SizedBox(height: 24),
          
          // Learning Progress Chart
          _buildLearningProgressChart(),
          const SizedBox(height: 24),
          
          // Recent Activity
          _buildRecentActivity(),
          const SizedBox(height: 24),
          
          // AI Recommendations
          _buildAIRecommendations(),
        ],
      ),
    );
  }

  Widget _buildAnalyticsTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          // Performance Metrics
          _buildPerformanceMetrics(),
          const SizedBox(height: 24),
          
          // Learning Velocity Chart
          _buildLearningVelocityChart(),
          const SizedBox(height: 24),
          
          // Skill Distribution
          _buildSkillDistribution(),
          const SizedBox(height: 24),
          
          // Time Analysis
          _buildTimeAnalysis(),
        ],
      ),
    );
  }

  Widget _buildAchievementsTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          // Achievement Progress
          _buildAchievementProgress(),
          const SizedBox(height: 24),
          
          // Badges Collection
          _buildBadgesCollection(),
          const SizedBox(height: 24),
          
          // Leaderboard
          _buildLeaderboard(),
          const SizedBox(height: 24),
          
          // Streak Information
          _buildStreakInformation(),
        ],
      ),
    );
  }

  Widget _buildWeb3Tab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          // Wallet Connection
          _buildWalletConnection(),
          const SizedBox(height: 24),
          
          // Portfolio Overview
          _buildPortfolioOverview(),
          const SizedBox(height: 24),
          
          // Transaction History
          _buildTransactionHistory(),
          const SizedBox(height: 24),
          
          // DeFi Opportunities
          _buildDeFiOpportunities(),
        ],
      ),
    );
  }

  Widget _buildQuickStats() {
    return AnimationLimiter(
      child: GridView.count(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1.4,
        children: AnimationConfiguration.toStaggeredList(
          duration: const Duration(milliseconds: 600),
          childAnimationBuilder: (widget) => SlideAnimation(
            horizontalOffset: 50.0,
            child: FadeInAnimation(child: widget),
          ),
          children: [
            _buildStatCard(
              title: 'Total XP',
              value: '2,450',
              icon: Icons.stars,
              color: const Color(0xFF80D8EB),
              trend: '+15%',
            ),
            _buildStatCard(
              title: 'Lessons Completed',
              value: '23',
              icon: Icons.check_circle,
              color: const Color(0xFF10B981),
              trend: '+8%',
            ),
            _buildStatCard(
              title: 'Current Streak',
              value: '7 days',
              icon: Icons.local_fire_department,
              color: const Color(0xFFF59E0B),
              trend: '+2 days',
            ),
            _buildStatCard(
              title: 'Level',
              value: '8',
              icon: Icons.trending_up,
              color: const Color(0xFF8B5CF6),
              trend: '+1 level',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    required String trend,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 20),
              const Spacer(),
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    trend,
                    style: GoogleFonts.inter(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: color,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Flexible(
            child: Text(
              value,
              style: GoogleFonts.inter(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(height: 2),
          Flexible(
            child: Text(
              title,
              style: GoogleFonts.inter(
                fontSize: 12,
                color: Colors.white70,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLearningProgressChart() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Learning Progress',
            style: GoogleFonts.inter(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 180,
            child: LineChart(
              LineChartData(
                gridData: const FlGridData(show: false),
                titlesData: const FlTitlesData(show: false),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    spots: [
                      const FlSpot(0, 0),
                      const FlSpot(1, 2),
                      const FlSpot(2, 1.5),
                      const FlSpot(3, 3),
                      const FlSpot(4, 2.5),
                      const FlSpot(5, 4),
                      const FlSpot(6, 3.5),
                      const FlSpot(7, 5),
                    ],
                    isCurved: true,
                    color: const Color(0xFF80D8EB),
                    barWidth: 3,
                    dotData: const FlDotData(show: false),
                    belowBarData: BarAreaData(
                      show: true,
                      color: const Color(0xFF80D8EB).withOpacity(0.1),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentActivity() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Recent Activity',
            style: GoogleFonts.inter(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 16),
          ...List.generate(3, (index) => _buildActivityItem(index)),
        ],
      ),
    );
  }

  Widget _buildActivityItem(int index) {
    final activities = [
      {'title': 'Completed "Understanding Accounts"', 'time': '2 hours ago', 'icon': Icons.check_circle, 'color': const Color(0xFF10B981)},
      {'title': 'Earned 50 XP from quiz', 'time': '4 hours ago', 'icon': Icons.stars, 'color': const Color(0xFF80D8EB)},
      {'title': 'Started "Token Program Basics"', 'time': '6 hours ago', 'icon': Icons.play_circle, 'color': const Color(0xFF1D4ED8)},
      {'title': 'Achieved "Code Master" badge', 'time': '1 day ago', 'icon': Icons.emoji_events, 'color': const Color(0xFFF59E0B)},
      {'title': 'Completed daily challenge', 'time': '1 day ago', 'icon': Icons.local_fire_department, 'color': const Color(0xFFEF4444)},
    ];

    final activity = activities[index];
    
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: (activity['color'] as Color).withOpacity(0.2),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Icon(
              activity['icon'] as IconData,
              color: activity['color'] as Color,
              size: 18,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  activity['title'] as String,
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  activity['time'] as String,
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    color: Colors.white60,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAIRecommendations() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.psychology,
                color: const Color(0xFF80D8EB),
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                'AI Recommendations',
                style: GoogleFonts.inter(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildRecommendationItem(
            'Focus on Token Program',
            'Master token operations',
            'High',
          ),
          const SizedBox(height: 8),
          _buildRecommendationItem(
            'Practice with IDE',
            'Build token transfer program',
            'Medium',
          ),
          const SizedBox(height: 8),
          _buildRecommendationItem(
            'Join Study Group',
            'Connect with learners',
            'Low',
          ),
        ],
      ),
    );
  }

  Widget _buildRecommendationItem(String title, String description, String priority) {
    Color priorityColor;
    switch (priority.toLowerCase()) {
      case 'high':
        priorityColor = const Color(0xFFEF4444);
        break;
      case 'medium':
        priorityColor = const Color(0xFFF59E0B);
        break;
      default:
        priorityColor = const Color(0xFF10B981);
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF0F0F0F),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: priorityColor.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                decoration: BoxDecoration(
                  color: priorityColor.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  priority,
                  style: GoogleFonts.inter(
                    fontSize: 9,
                    fontWeight: FontWeight.w600,
                    color: priorityColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            description,
            style: GoogleFonts.inter(
              fontSize: 11,
              color: Colors.white70,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildPerformanceMetrics() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Performance Metrics',
            style: GoogleFonts.inter(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: _buildMetricItem('Completion Rate', '85%', const Color(0xFF10B981)),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildMetricItem('Accuracy', '92%', const Color(0xFF80D8EB)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildMetricItem('Speed', '2.3x', const Color(0xFFF59E0B)),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildMetricItem('Retention', '78%', const Color(0xFF8B5CF6)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetricItem(String title, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF0F0F0F),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: GoogleFonts.inter(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: GoogleFonts.inter(
              fontSize: 14,
              color: Colors.white70,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLearningVelocityChart() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Learning Velocity',
            style: GoogleFonts.inter(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 180,
            child: BarChart(
              BarChartData(
                gridData: const FlGridData(show: false),
                titlesData: const FlTitlesData(show: false),
                borderData: FlBorderData(show: false),
                barGroups: [
                  BarChartGroupData(x: 0, barRods: [BarChartRodData(toY: 2, color: const Color(0xFF80D8EB))]),
                  BarChartGroupData(x: 1, barRods: [BarChartRodData(toY: 3, color: const Color(0xFF80D8EB))]),
                  BarChartGroupData(x: 2, barRods: [BarChartRodData(toY: 1.5, color: const Color(0xFF80D8EB))]),
                  BarChartGroupData(x: 3, barRods: [BarChartRodData(toY: 4, color: const Color(0xFF80D8EB))]),
                  BarChartGroupData(x: 4, barRods: [BarChartRodData(toY: 2.5, color: const Color(0xFF80D8EB))]),
                  BarChartGroupData(x: 5, barRods: [BarChartRodData(toY: 3.5, color: const Color(0xFF80D8EB))]),
                  BarChartGroupData(x: 6, barRods: [BarChartRodData(toY: 5, color: const Color(0xFF80D8EB))]),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSkillDistribution() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Skill Distribution',
            style: GoogleFonts.inter(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 24),
          _buildSkillItem('Accounts', 0.8, const Color(0xFF10B981)),
          const SizedBox(height: 12),
          _buildSkillItem('Transactions', 0.6, const Color(0xFF80D8EB)),
          const SizedBox(height: 12),
          _buildSkillItem('Programs', 0.4, const Color(0xFFF59E0B)),
          const SizedBox(height: 12),
          _buildSkillItem('Tokens', 0.3, const Color(0xFF8B5CF6)),
        ],
      ),
    );
  }

  Widget _buildSkillItem(String skill, double progress, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              skill,
              style: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Colors.white,
              ),
            ),
            Text(
              '${(progress * 100).round()}%',
              style: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: progress,
          backgroundColor: const Color(0xFF0F0F0F),
          valueColor: AlwaysStoppedAnimation<Color>(color),
        ),
      ],
    );
  }

  Widget _buildTimeAnalysis() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Time Analysis',
            style: GoogleFonts.inter(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: _buildTimeItem('Today', '2h 30m', const Color(0xFF10B981)),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildTimeItem('This Week', '12h 45m', const Color(0xFF80D8EB)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildTimeItem('This Month', '48h 20m', const Color(0xFFF59E0B)),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildTimeItem('Total', '156h 15m', const Color(0xFF8B5CF6)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTimeItem(String period, String time, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF0F0F0F),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Text(
            time,
            style: GoogleFonts.inter(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            period,
            style: GoogleFonts.inter(
              fontSize: 14,
              color: Colors.white70,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAchievementProgress() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Achievement Progress',
            style: GoogleFonts.inter(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 24),
          _buildAchievementItem('Code Master', 0.8, const Color(0xFF10B981)),
          const SizedBox(height: 12),
          _buildAchievementItem('Solana Expert', 0.6, const Color(0xFF80D8EB)),
          const SizedBox(height: 12),
          _buildAchievementItem('Community Helper', 0.4, const Color(0xFFF59E0B)),
        ],
      ),
    );
  }

  Widget _buildAchievementItem(String title, double progress, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Colors.white,
              ),
            ),
            Text(
              '${(progress * 100).round()}%',
              style: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: progress,
          backgroundColor: const Color(0xFF0F0F0F),
          valueColor: AlwaysStoppedAnimation<Color>(color),
        ),
      ],
    );
  }

  Widget _buildBadgesCollection() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Badges Collection',
            style: GoogleFonts.inter(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 24),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 4,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1,
            children: List.generate(8, (index) => _buildBadgeItem(index)),
          ),
        ],
      ),
    );
  }

  Widget _buildBadgeItem(int index) {
    final badges = [
      {'icon': Icons.code, 'color': const Color(0xFF10B981), 'earned': true},
      {'icon': Icons.stars, 'color': const Color(0xFF80D8EB), 'earned': true},
      {'icon': Icons.local_fire_department, 'color': const Color(0xFFF59E0B), 'earned': true},
      {'icon': Icons.emoji_events, 'color': const Color(0xFF8B5CF6), 'earned': false},
      {'icon': Icons.people, 'color': const Color(0xFFEF4444), 'earned': false},
      {'icon': Icons.school, 'color': const Color(0xFF06B6D4), 'earned': false},
      {'icon': Icons.trending_up, 'color': const Color(0xFF84CC16), 'earned': false},
      {'icon': Icons.rocket_launch, 'color': const Color(0xFFEC4899), 'earned': false},
    ];

    final badge = badges[index];
    final earned = badge['earned'] as bool;
    
    return Container(
      decoration: BoxDecoration(
        color: earned 
            ? (badge['color'] as Color).withOpacity(0.2)
            : const Color(0xFF0F0F0F),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: earned 
              ? badge['color'] as Color
              : Colors.white24,
        ),
      ),
      child: Icon(
        badge['icon'] as IconData,
        color: earned 
            ? badge['color'] as Color
            : Colors.white24,
        size: 20,
      ),
    );
  }

  Widget _buildLeaderboard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Leaderboard',
            style: GoogleFonts.inter(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 16),
          ...List.generate(3, (index) => _buildLeaderboardItem(index)),
        ],
      ),
    );
  }

  Widget _buildLeaderboardItem(int index) {
    final leaders = [
      {'name': 'Alice Johnson', 'xp': '3,250', 'rank': 1},
      {'name': 'Bob Smith', 'xp': '2,980', 'rank': 2},
      {'name': 'You', 'xp': '2,450', 'rank': 3},
      {'name': 'Carol Davis', 'xp': '2,100', 'rank': 4},
      {'name': 'David Wilson', 'xp': '1,850', 'rank': 5},
    ];

    final leader = leaders[index];
    final isCurrentUser = leader['name'] == 'You';
    
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isCurrentUser 
            ? const Color(0xFF80D8EB).withOpacity(0.1)
            : const Color(0xFF0F0F0F),
        borderRadius: BorderRadius.circular(12),
        border: isCurrentUser 
            ? Border.all(color: const Color(0xFF80D8EB))
            : null,
      ),
      child: Row(
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: _getRankColor(leader['rank'] as int),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Center(
              child: Text(
                '${leader['rank']}',
                style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              leader['name'] as String,
              style: GoogleFonts.inter(
                fontSize: 13,
                fontWeight: isCurrentUser ? FontWeight.w600 : FontWeight.w500,
                color: isCurrentUser ? const Color(0xFF80D8EB) : Colors.white,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Text(
            '${leader['xp']} XP',
            style: GoogleFonts.inter(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF80D8EB),
            ),
          ),
        ],
      ),
    );
  }

  Color _getRankColor(int rank) {
    switch (rank) {
      case 1:
        return const Color(0xFFF59E0B); // Gold
      case 2:
        return const Color(0xFF6B7280); // Silver
      case 3:
        return const Color(0xFFCD7F32); // Bronze
      default:
        return const Color(0xFF1D4ED8);
    }
  }

  Widget _buildStreakInformation() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Streak Information',
            style: GoogleFonts.inter(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: _buildStreakItem('Current Streak', '7 days', const Color(0xFFF59E0B)),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildStreakItem('Longest Streak', '15 days', const Color(0xFF10B981)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildStreakItem('Total Days', '45 days', const Color(0xFF80D8EB)),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildStreakItem('Next Milestone', '10 days', const Color(0xFF8B5CF6)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStreakItem(String title, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF0F0F0F),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: GoogleFonts.inter(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: GoogleFonts.inter(
              fontSize: 14,
              color: Colors.white70,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWalletConnection() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Wallet Connection',
            style: GoogleFonts.inter(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () {
              // Connect wallet
            },
            icon: const Icon(Icons.account_balance_wallet),
            label: const Text('Connect Solana Wallet'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF80D8EB),
              foregroundColor: Colors.black,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPortfolioOverview() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Portfolio Overview',
            style: GoogleFonts.inter(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: _buildPortfolioItem('SOL Balance', '12.5 SOL', const Color(0xFF10B981)),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildPortfolioItem('USD Value', '\$2,450', const Color(0xFF80D8EB)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPortfolioItem(String title, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF0F0F0F),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: GoogleFonts.inter(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: GoogleFonts.inter(
              fontSize: 14,
              color: Colors.white70,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionHistory() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Transaction History',
            style: GoogleFonts.inter(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 16),
          ...List.generate(2, (index) => _buildTransactionItem(index)),
        ],
      ),
    );
  }

  Widget _buildTransactionItem(int index) {
    final transactions = [
      {'type': 'Received', 'amount': '+5.0 SOL', 'time': '2 hours ago', 'color': const Color(0xFF10B981)},
      {'type': 'Sent', 'amount': '-2.5 SOL', 'time': '1 day ago', 'color': const Color(0xFFEF4444)},
      {'type': 'Staked', 'amount': '+0.1 SOL', 'time': '3 days ago', 'color': const Color(0xFF80D8EB)},
    ];

    final transaction = transactions[index];
    
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF0F0F0F),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: (transaction['color'] as Color).withOpacity(0.2),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Icon(
              Icons.account_balance_wallet,
              color: transaction['color'] as Color,
              size: 18,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  transaction['type'] as String,
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  transaction['time'] as String,
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    color: Colors.white60,
                  ),
                ),
              ],
            ),
          ),
          Text(
            transaction['amount'] as String,
            style: GoogleFonts.inter(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: transaction['color'] as Color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDeFiOpportunities() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'DeFi Opportunities',
            style: GoogleFonts.inter(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 16),
          _buildDeFiItem('Stake SOL', '6.5% APY', const Color(0xFF10B981)),
          const SizedBox(height: 8),
          _buildDeFiItem('Liquid Staking', '7.2% APY', const Color(0xFF80D8EB)),
          const SizedBox(height: 8),
          _buildDeFiItem('Yield Farming', '12.8% APY', const Color(0xFFF59E0B)),
        ],
      ),
    );
  }

  Widget _buildDeFiItem(String title, String apy, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF0F0F0F),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: GoogleFonts.inter(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: Colors.white,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Text(
            apy,
            style: GoogleFonts.inter(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
