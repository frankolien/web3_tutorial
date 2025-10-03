import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/firestore_schema.dart';

/// Quiz Question Screen for interactive learning questions
class QuizQuestionScreen extends ConsumerStatefulWidget {
  final DetailedLessonDocument lesson;
  final int questionIndex;
  final List<QuizQuestion> questions;

  const QuizQuestionScreen({
    super.key,
    required this.lesson,
    required this.questionIndex,
    required this.questions,
  });

  @override
  ConsumerState<QuizQuestionScreen> createState() => _QuizQuestionScreenState();
}

class _QuizQuestionScreenState extends ConsumerState<QuizQuestionScreen> {
  int? _selectedAnswer;
  bool _showResult = false;
  bool _isCorrect = false;

  @override
  Widget build(BuildContext context) {
    final currentQuestion = widget.questions[widget.questionIndex];
    final isLastQuestion = widget.questionIndex == widget.questions.length - 1;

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
              'Question ${widget.questionIndex + 1} of ${widget.questions.length}',
              style: GoogleFonts.inter(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ],
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFF1D4ED8).withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: const Color(0xFF1D4ED8).withOpacity(0.3),
                width: 1,
              ),
            ),
            child: Text(
              '${widget.lesson.xpReward} XP',
              style: GoogleFonts.inter(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF1D4ED8),
              ),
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
              // Progress indicator
              _buildProgressIndicator(),
              
              const SizedBox(height: 32),
              
              // Question content
              _buildQuestionContent(currentQuestion),
              
              const SizedBox(height: 32),
              
              // Answer options
              _buildAnswerOptions(currentQuestion),
              
              const SizedBox(height: 32),
              
              // Action button
              _buildActionButton(currentQuestion, isLastQuestion),
              
              const SizedBox(height: 100), // Space for bottom navigation
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProgressIndicator() {
    final progress = (widget.questionIndex + 1) / widget.questions.length;
    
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
                color: const Color(0xFF1D4ED8),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: progress,
          backgroundColor: Colors.white.withOpacity(0.1),
          valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF1D4ED8)),
          minHeight: 6,
        ),
      ],
    );
  }

  Widget _buildQuestionContent(QuizQuestion question) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          question.question,
          style: GoogleFonts.inter(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Colors.white,
            height: 1.4,
          ),
        ),
        if (question.explanation.isNotEmpty) ...[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: Colors.white.withOpacity(0.1),
                width: 1,
              ),
            ),
            child: Text(
              question.explanation,
              style: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.w400,
                color: Colors.white70,
                height: 1.5,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildAnswerOptions(QuizQuestion question) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Choose your answer:',
          style: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 16),
        ...question.options.asMap().entries.map((entry) {
          final index = entry.key;
          final option = entry.value;
          final isSelected = _selectedAnswer == index;
          final isCorrectAnswer = index == question.correctAnswer;
          
          Color borderColor = Colors.white.withOpacity(0.1);
          Color backgroundColor = Colors.white.withOpacity(0.05);
          
          if (_showResult) {
            if (isCorrectAnswer) {
              borderColor = const Color(0xFF10B981);
              backgroundColor = const Color(0xFF10B981).withOpacity(0.1);
            } else if (isSelected && !isCorrectAnswer) {
              borderColor = const Color(0xFFEF4444);
              backgroundColor = const Color(0xFFEF4444).withOpacity(0.1);
            }
          } else if (isSelected) {
            borderColor = const Color(0xFF1D4ED8);
            backgroundColor = const Color(0xFF1D4ED8).withOpacity(0.1);
          }
          
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            child: InkWell(
              onTap: _showResult ? null : () => _selectAnswer(index),
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: backgroundColor,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: borderColor,
                    width: 1,
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: borderColor,
                          width: 2,
                        ),
                        color: _showResult && isCorrectAnswer 
                            ? const Color(0xFF10B981)
                            : isSelected 
                                ? const Color(0xFF1D4ED8)
                                : Colors.transparent,
                      ),
                      child: _showResult && isCorrectAnswer
                          ? const Icon(
                              Icons.check,
                              size: 16,
                              color: Colors.white,
                            )
                          : _showResult && isSelected && !isCorrectAnswer
                              ? const Icon(
                                  Icons.close,
                                  size: 16,
                                  color: Colors.white,
                                )
                              : null,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        option,
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: Colors.white,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ],
    );
  }

  Widget _buildActionButton(QuizQuestion question, bool isLastQuestion) {
    String buttonText;
    VoidCallback? onPressed;
    
    if (_selectedAnswer == null && !_showResult) {
      buttonText = 'Select an answer';
      onPressed = null;
    } else if (!_showResult) {
      buttonText = 'Check Answer';
      onPressed = _checkAnswer;
    } else if (isLastQuestion) {
      buttonText = 'Complete Lesson';
      onPressed = _completeLesson;
    } else {
      buttonText = 'Next Question';
      onPressed = _goToNextQuestion;
    }
    
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: onPressed != null 
              ? const Color(0xFF1D4ED8) 
              : Colors.white.withOpacity(0.1),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Text(
          buttonText,
          style: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  void _selectAnswer(int index) {
    setState(() {
      _selectedAnswer = index;
    });
  }

  void _checkAnswer() {
    final currentQuestion = widget.questions[widget.questionIndex];
    setState(() {
      _showResult = true;
      _isCorrect = _selectedAnswer == currentQuestion.correctAnswer;
    });
    
    // Show result feedback
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _isCorrect 
              ? 'Correct! Well done!' 
              : 'Incorrect. The correct answer is highlighted.',
        ),
        backgroundColor: _isCorrect 
            ? const Color(0xFF10B981) 
            : const Color(0xFFEF4444),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _goToNextQuestion() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => QuizQuestionScreen(
          lesson: widget.lesson,
          questionIndex: widget.questionIndex + 1,
          questions: widget.questions,
        ),
      ),
    );
  }

  void _completeLesson() {
    // Show completion message
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Quiz completed! +${widget.lesson.xpReward} XP earned'),
        backgroundColor: const Color(0xFF10B981),
        duration: const Duration(seconds: 2),
      ),
    );
    
    // Navigate back to course detail or next lesson
    Navigator.pop(context);
  }
}

/// Quiz Question Model
class QuizQuestion {
  final String question;
  final List<String> options;
  final int correctAnswer;
  final String explanation;

  const QuizQuestion({
    required this.question,
    required this.options,
    required this.correctAnswer,
    required this.explanation,
  });

  factory QuizQuestion.fromMap(Map<String, dynamic> data) {
    return QuizQuestion(
      question: data['question'] ?? '',
      options: List<String>.from(data['options'] ?? []),
      correctAnswer: data['correctAnswer'] ?? 0,
      explanation: data['explanation'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'question': question,
      'options': options,
      'correctAnswer': correctAnswer,
      'explanation': explanation,
    };
  }
}
