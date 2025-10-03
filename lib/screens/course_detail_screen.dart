import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/firestore_schema.dart';
import 'lesson_detail_screen.dart';

class CourseDetailScreen extends ConsumerStatefulWidget {
  final CoursePathDocument course;

  const CourseDetailScreen({
    super.key,
    required this.course,
  });

  @override
  ConsumerState<CourseDetailScreen> createState() => _CourseDetailScreenState();
}

class _CourseDetailScreenState extends ConsumerState<CourseDetailScreen> {
  // Track lesson completion state
  final Set<String> _completedLessons = {};

  @override
  void initState() {
    super.initState();
    _loadCompletedLessons();
  }

  void _loadCompletedLessons() {
    // Load completed lessons from local storage or state management
    // For now, we'll mark the first lesson as completed as per the sample data
    _completedLessons.add('what-is-solana');
  }

  void _markLessonAsCompleted(String lessonId) {
    setState(() {
      _completedLessons.add(lessonId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF000000),
      appBar: AppBar(
        backgroundColor: const Color(0xFF000000),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          widget.course.title,
          style: GoogleFonts.inter(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              
              // Course Header
              _buildCourseHeader(),
              
              const SizedBox(height: 32),
              
              // Lessons List
              _buildLessonsList(),
              
              const SizedBox(height: 100), // Space for bottom navigation
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCourseHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Course Stats
        Row(
          children: [
            _buildStatChip('${widget.course.totalLessons} Lessons'),
            const SizedBox(width: 8),
            _buildStatChip('${_formatDuration(widget.course.totalDurationMinutes)}'),
            const SizedBox(width: 8),
            _buildDifficultyChip(),
          ],
        ),
        
        const SizedBox(height: 16),
        
        // Progress Bar
        _buildProgressBar(),
      ],
    );
  }

  Widget _buildStatChip(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white24),
      ),
      child: Text(
        text,
        style: GoogleFonts.inter(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: Colors.white70,
        ),
      ),
    );
  }

  Widget _buildDifficultyChip() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: _getDifficultyColor(widget.course.difficulty).withOpacity(0.2),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _getDifficultyColor(widget.course.difficulty)),
      ),
      child: Text(
        widget.course.difficulty,
        style: GoogleFonts.inter(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: _getDifficultyColor(widget.course.difficulty),
        ),
      ),
    );
  }

  Widget _buildProgressBar() {
    final lessons = _getCourseLessons();
    final completedLessons = lessons.where((lesson) => lesson.isCompleted).length;
    final totalLessons = lessons.length;
    final progress = totalLessons > 0 ? completedLessons / totalLessons : 0.0;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Progress',
              style: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Colors.white70,
              ),
            ),
            Text(
              '${(progress * 100).round()}%',
              style: GoogleFonts.inter(
                fontSize: 14,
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
            color: const Color(0xFF1A1A1A),
            borderRadius: BorderRadius.circular(3),
          ),
          child: FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: progress,
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFF80D8EB),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '$completedLessons of $totalLessons lessons completed',
          style: GoogleFonts.inter(
            fontSize: 12,
            fontWeight: FontWeight.w400,
            color: Colors.white60,
          ),
        ),
      ],
    );
  }

  Widget _buildLessonsList() {
    final lessons = _getCourseLessons();
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Lessons',
          style: GoogleFonts.inter(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 16),
        
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: lessons.length,
          separatorBuilder: (context, index) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final lesson = lessons[index];
            return _buildLessonCard(lesson);
          },
        ),
      ],
    );
  }

  Widget _buildLessonCard(LessonCard lesson) {
    final isCompleted = _completedLessons.contains(lesson.id);
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isCompleted ? const Color(0xFF10B981) : Colors.white24,
          width: isCompleted ? 2 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Lesson Icon
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: isCompleted 
                      ? const Color(0xFF10B981).withOpacity(0.2)
                      : const Color(0xFF1D4ED8).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  isCompleted ? Icons.check : _getLessonIcon(lesson.type),
                  color: isCompleted 
                      ? const Color(0xFF10B981)
                      : const Color(0xFF1D4ED8),
                  size: 20,
                ),
              ),
              
              const SizedBox(width: 12),
              
              // Lesson Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      lesson.title,
                      style: GoogleFonts.inter(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        _buildLessonTypeChip(lesson.type),
                        const SizedBox(width: 8),
                        Text(
                          '${lesson.durationMinutes}min',
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            color: Colors.white60,
                          ),
                        ),
                        if (lesson.xpReward > 0) ...[
                          const SizedBox(width: 8),
                          Text(
                            '${lesson.xpReward} XP',
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              color: const Color(0xFF80D8EB),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              
              // Action Button
              SizedBox(
                width: 100,
                child: ElevatedButton(
                  onPressed: () => _handleLessonTap(lesson),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isCompleted 
                        ? const Color(0xFF10B981)
                        : const Color(0xFF1D4ED8),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    isCompleted ? 'Review' : 'Start',
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLessonTypeChip(String type) {
    Color color;
    String label;
    
    switch (type.toLowerCase()) {
      case 'theory':
        color = const Color(0xFF8B5CF6);
        label = 'Theory';
        break;
      case 'hands-on':
        color = const Color(0xFF10B981);
        label = 'Hands-on';
        break;
      case 'quiz':
        color = const Color(0xFFF59E0B);
        label = 'Quiz';
        break;
      default:
        color = const Color(0xFF6B7280);
        label = type;
    }
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: GoogleFonts.inter(
          fontSize: 10,
          fontWeight: FontWeight.w500,
          color: color,
        ),
      ),
    );
  }

  IconData _getLessonIcon(String type) {
    switch (type.toLowerCase()) {
      case 'theory':
        return Icons.menu_book;
      case 'hands-on':
        return Icons.code;
      case 'quiz':
        return Icons.quiz;
      default:
        return Icons.play_circle;
    }
  }

  String _formatDuration(int minutes) {
    final hours = minutes ~/ 60;
    final remainingMinutes = minutes % 60;
    
    if (hours > 0) {
      return '${hours}h ${remainingMinutes}min';
    } else {
      return '${remainingMinutes}min';
    }
  }

  void _handleLessonTap(LessonCard lesson) {
    final courseLessons = _getCourseLessons();
    final currentIndex = courseLessons.indexWhere((l) => l.id == lesson.id);
    
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => LessonDetailScreen(
          lesson: DetailedLessonDocument(
            id: lesson.id,
            title: lesson.title,
            description: lesson.description,
            content: lesson.contentMarkdown,
            type: lesson.type,
            difficulty: widget.course.difficulty,
            difficultyColor: _getDifficultyColorHex(widget.course.difficulty),
            xpReward: lesson.xpReward,
            durationMinutes: lesson.durationMinutes,
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          ),
          courseLessons: courseLessons,
          currentLessonIndex: currentIndex,
          onLessonCompleted: (lessonId) => _markLessonAsCompleted(lessonId),
        ),
      ),
    );
  }

  Color _getDifficultyColor(String difficulty) {
    switch (difficulty.toLowerCase()) {
      case 'beginner':
        return const Color(0xFF10B981);
      case 'intermediate':
        return const Color(0xFFF59E0B);
      case 'advanced':
        return const Color(0xFFEF4444);
      case 'expert':
        return const Color(0xFF8B5CF6);
      default:
        return const Color(0xFF10B981);
    }
  }

  String _getDifficultyColorHex(String difficulty) {
    switch (difficulty.toLowerCase()) {
      case 'beginner':
        return '#10B981';
      case 'intermediate':
        return '#F59E0B';
      case 'advanced':
        return '#EF4444';
      case 'expert':
        return '#8B5CF6';
      default:
        return '#10B981';
    }
  }

  List<LessonCard> _getCourseLessons() {
    return [
      LessonCard(
        id: 'what-is-solana',
        title: 'What is Solana?',
        description: 'Introduction to Solana blockchain',
        type: 'Theory',
        durationMinutes: 8,
        xpReward: 50,
        isCompleted: true,
        contentMarkdown: '''
# What is Solana?

Solana is a high-performance blockchain designed for decentralized applications and crypto-currencies.

## Key Features

- Fast: 65,000 transactions per second
- Low Cost: \$0.00025 per transaction
- Scalable: Proof of History consensus
- Developer Friendly: Rust programming language

## How Solana Works

Solana uses a unique Proof of History (PoH) consensus mechanism that allows the network to process transactions in parallel, resulting in high throughput and low latency.
        ''',
      ),
      LessonCard(
        id: 'setup-dev-environment',
        title: 'Setting up development Environment',
        description: 'Install and configure Solana development tools',
        type: 'Hands-on',
        durationMinutes: 8,
        xpReward: 75,
        isCompleted: false,
        contentMarkdown: '''
# Setting up Development Environment

Let's set up your Solana development environment step by step.

## Prerequisites

- Node.js (v16 or later)
- Rust (latest stable version)
- Git

## Installation Steps

1. Install Solana CLI
2. Install Anchor Framework
3. Configure your development environment
4. Create your first project

## Next Steps

Once your environment is set up, you'll be ready to build your first Solana program!
        ''',
      ),
      LessonCard(
        id: 'understanding-accounts',
        title: 'Understanding Accounts',
        description: 'Learn about Solana account model',
        type: 'Theory',
        durationMinutes: 8,
        xpReward: 50,
        isCompleted: false,
        contentMarkdown: '''
# Understanding Accounts

Accounts are fundamental data structures in Solana that store data and SOL balance.

## Key Concepts

- Accounts store data and SOL balance
- Programs (smart contracts) are stateless
- Each account has a unique public key
- Accounts can be owned by programs or users

## Account Types

### System Accounts
Owned by the System Program
Store SOL balance
User wallets are system accounts

### Program Accounts
Store executable code
Immutable once deployed
Owned by the BPF Loader

### Data Accounts
Store application state
Created and managed by programs
Can be mutable

## Example Account Structure

```json
{
  "lamports": 1000000000,
  "owner": "11111111111111111111111111111112",
  "data": "base64_encoded_data",
  "executable": false,
  "rent_epoch": 123
}
```
        ''',
      ),
      LessonCard(
        id: 'first-transaction',
        title: 'Your First Transaction',
        description: 'Send your first transaction on Solana',
        type: 'Hands-on',
        durationMinutes: 8,
        xpReward: 75,
        isCompleted: false,
        contentMarkdown: '''
# Your First Transaction

Learn how to send transactions on the Solana blockchain.

## What You'll Learn

- How to create a wallet
- How to fund your wallet with SOL
- How to send a transaction
- How to check transaction status

## Code Example

```rust
use solana_client::rpc_client::RpcClient;
use solana_sdk::{
    instruction::Instruction,
    pubkey::Pubkey,
    system_instruction,
    transaction::Transaction,
};

fn main() {
    let client = RpcClient::new("https://api.devnet.solana.com".to_string());
    
    // Your transaction code here
}
```

## Next Steps

Once you've sent your first transaction, you're ready to build more complex programs!
        ''',
      ),
      LessonCard(
        id: 'solana-fundamentals-quiz',
        title: 'Solana Fundamentals',
        description: 'Test your knowledge of Solana basics',
        type: 'Quiz',
        durationMinutes: 5,
        xpReward: 50,
        isCompleted: false,
        contentMarkdown: '''
# Solana Fundamentals Quiz

Test your understanding of Solana blockchain fundamentals.

## Quiz Questions

1. What consensus mechanism does Solana use?
2. What programming language is used for Solana programs?
3. What is the approximate transaction cost on Solana?
4. How many transactions per second can Solana handle?

## Scoring

- 90%+ = 50 XP
- 70-89% = 35 XP
- 50-69% = 20 XP
- <50% = 5 XP

Good luck!
        ''',
      ),
    ];
  }
}

class LessonCard {
  final String id;
  final String title;
  final String description;
  final String type;
  final int durationMinutes;
  final int xpReward;
  final bool isCompleted;
  final String contentMarkdown;

  const LessonCard({
    required this.id,
    required this.title,
    required this.description,
    required this.type,
    required this.durationMinutes,
    required this.xpReward,
    required this.isCompleted,
    required this.contentMarkdown,
  });
}
