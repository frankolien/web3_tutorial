import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/firestore_schema.dart';
import '../widgets/ide_widget.dart';
import 'course_detail_screen.dart';

class LessonDetailScreen extends ConsumerStatefulWidget {
  final DetailedLessonDocument lesson;
  final List<LessonCard>? courseLessons;
  final int? currentLessonIndex;
  final Function(String)? onLessonCompleted;

  const LessonDetailScreen({
    super.key,
    required this.lesson,
    this.courseLessons,
    this.currentLessonIndex,
    this.onLessonCompleted,
  });

  @override
  ConsumerState<LessonDetailScreen> createState() => _LessonDetailScreenState();
}

class _LessonDetailScreenState extends ConsumerState<LessonDetailScreen> {
  bool _isCompleted = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF000000),
      appBar: AppBar(
        backgroundColor: const Color(0xFF000000),
        foregroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Solana fundamentals',
              style: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Colors.white70,
              ),
            ),
            Text(
              widget.lesson.title,
              style: GoogleFonts.inter(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ],
        ),
        actions: [
          if (_isCompleted)
            Container(
              margin: const EdgeInsets.only(right: 16),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFF10B981).withOpacity(0.2),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: const Color(0xFF10B981).withOpacity(0.3),
                  width: 1,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.check_circle,
                    size: 16,
                    color: Color(0xFF10B981),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Completed',
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF10B981),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Lesson Content
              _buildLessonContent(),
              
              const SizedBox(height: 32),
              
              // Action Buttons
              _buildActionButtons(),
              
              const SizedBox(height: 100), // Space for bottom navigation
            ],
          ),
        ),
      ),
    );
  }


  Widget _buildLessonContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Markdown content
        _buildMarkdownContent(),
        
        // Code editor for IDE lessons
        if (widget.lesson.type == 'ide' && widget.lesson.ideTemplate != null) ...[
          const SizedBox(height: 24),
          Text(
            'Code Editor',
            style: GoogleFonts.inter(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 16),
          IdeWidget(
            lessonId: widget.lesson.id,
            starterCode: widget.lesson.ideTemplate!,
          ),
        ],
      ],
    );
  }

  Widget _buildMarkdownContent() {
    final lines = widget.lesson.content.split('\n');
    final widgets = <Widget>[];
    
    for (int i = 0; i < lines.length; i++) {
      final line = lines[i].trim();
      
      if (line.isEmpty) {
        widgets.add(const SizedBox(height: 16));
        continue;
      }
      
      if (line.startsWith('## ')) {
        // Subheading
        widgets.add(
          Padding(
            padding: const EdgeInsets.only(top: 24, bottom: 12),
            child: Text(
              line.substring(3),
              style: GoogleFonts.inter(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        );
      } else if (line.startsWith('# ')) {
        // Main heading
        widgets.add(
          Padding(
            padding: const EdgeInsets.only(top: 24, bottom: 12),
            child: Text(
              line.substring(2),
              style: GoogleFonts.inter(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        );
      } else if (line.startsWith('- ')) {
        // Bullet point
        widgets.add(
          Padding(
            padding: const EdgeInsets.only(left: 16, bottom: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '• ',
                  style: TextStyle(
                    color: Color(0xFF80D8EB),
                    fontSize: 16,
                  ),
                ),
                Expanded(
                  child: Text(
                    line.substring(2),
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      color: Colors.white70,
                      height: 1.6,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      } else if (line.startsWith('```')) {
        // Code block
        final codeLines = <String>[];
        i++; // Skip the opening ```
        while (i < lines.length && !lines[i].startsWith('```')) {
          codeLines.add(lines[i]);
          i++;
        }
        
        widgets.add(
          Container(
            margin: const EdgeInsets.symmetric(vertical: 16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF1A1A1A),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.white24),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Example:',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF80D8EB),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  codeLines.join('\n'),
                  style: GoogleFonts.jetBrainsMono(
                    fontSize: 14,
                    color: Colors.white,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        );
      } else {
        // Regular paragraph
        widgets.add(
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              line,
              style: GoogleFonts.inter(
                fontSize: 16,
                color: Colors.white70,
                height: 1.6,
              ),
            ),
          ),
        );
      }
    }
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: widgets,
    );
  }

  Widget _buildActionButtons() {
    final hasNextLesson = widget.courseLessons != null && 
        widget.currentLessonIndex != null && 
        widget.currentLessonIndex! < widget.courseLessons!.length - 1;
    
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _goToNextLesson,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF1D4ED8),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Text(
          hasNextLesson ? 'Next Lesson' : 'Complete Course',
          style: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }


  void _goToNextLesson() {
    // Mark current lesson as completed
    setState(() {
      _isCompleted = true;
    });
    
    // Notify parent about lesson completion
    if (widget.onLessonCompleted != null) {
      widget.onLessonCompleted!(widget.lesson.id);
    }
    
    // Show completion message
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Lesson completed! +${widget.lesson.xpReward} XP earned'),
        backgroundColor: const Color(0xFF10B981),
        duration: const Duration(seconds: 2),
      ),
    );
    
    // Navigate to next question/lesson screen
    _navigateToNextQuestion();
  }

  void _navigateToNextQuestion() {
    // Check if we have course lessons and current index
    if (widget.courseLessons != null && 
        widget.currentLessonIndex != null && 
        widget.currentLessonIndex! < widget.courseLessons!.length - 1) {
      
      // Get the next lesson
      final nextLesson = widget.courseLessons![widget.currentLessonIndex! + 1];
      
      // Navigate to the next lesson
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => LessonDetailScreen(
            lesson: DetailedLessonDocument(
              id: nextLesson.id,
              title: nextLesson.title,
              description: nextLesson.description,
              content: nextLesson.contentMarkdown,
              type: nextLesson.type,
              difficulty: widget.lesson.difficulty,
              difficultyColor: widget.lesson.difficultyColor,
              xpReward: nextLesson.xpReward,
              durationMinutes: nextLesson.durationMinutes,
              createdAt: DateTime.now(),
              updatedAt: DateTime.now(),
            ),
            courseLessons: widget.courseLessons,
            currentLessonIndex: widget.currentLessonIndex! + 1,
            onLessonCompleted: widget.onLessonCompleted,
          ),
        ),
      );
    } else {
      // If this is the last lesson, navigate back to course detail
      Navigator.pop(context);
    }
  }


}
