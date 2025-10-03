import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
// import 'package:code_editor/code_editor.dart';
import '../services/ide_service.dart';
import '../services/ai_tutor_service.dart';
import '../services/analytics_service.dart';

/// Advanced IDE Widget with enhanced features
class AdvancedIdeWidget extends ConsumerStatefulWidget {
  final String lessonId;
  final String? starterCode;
  final String? testCode;
  final bool showAIFeatures;

  const AdvancedIdeWidget({
    super.key,
    required this.lessonId,
    this.starterCode,
    this.testCode,
    this.showAIFeatures = true,
  });

  @override
  ConsumerState<AdvancedIdeWidget> createState() => _AdvancedIdeWidgetState();
}

class _AdvancedIdeWidgetState extends ConsumerState<AdvancedIdeWidget>
    with TickerProviderStateMixin {
  late TextEditingController _editorController;
  late TabController _tabController;
  final ScrollController _outputController = ScrollController();
  
  bool _isRunning = false;
  String _output = '';
  String _status = 'Ready';
  int _remainingCredits = 0;
  String _selectedLanguage = 'rust';
  
  // AI features
  final TextEditingController _aiChatController = TextEditingController();
  final List<AIChatMessage> _aiChatMessages = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _initializeEditor();
    _loadCredits();
  }

  @override
  void dispose() {
    _editorController.dispose();
    _tabController.dispose();
    _outputController.dispose();
    _aiChatController.dispose();
    super.dispose();
  }

  void _initializeEditor() {
    _editorController = TextEditingController(
      text: widget.starterCode ?? '''// Welcome to Solana IDE!
// Write your first Solana program here

use solana_program::{
    account_info::AccountInfo,
    entrypoint,
    entrypoint::ProgramResult,
    pubkey::Pubkey,
    msg,
};

entrypoint!(process_instruction);

pub fn process_instruction(
    program_id: &Pubkey,
    accounts: &[AccountInfo],
    instruction_data: &[u8],
) -> ProgramResult {
    // Your code here
    msg!("Hello, Solana!");
    
    Ok(())
}''',
    );
  }

  void _loadCredits() async {
    final credits = await IdeService.getRemainingCredits();
    if (mounted) {
      setState(() {
        _remainingCredits = credits;
      });
    }
  }

  Future<void> _runCode() async {
    if (_isRunning) return;
    
    final code = _editorController.text;
    if (code.isEmpty) {
      _showSnackBar('Please enter some code to run');
      return;
    }

    if (_remainingCredits <= 0) {
      _showPurchaseCreditsDialog();
      return;
    }

    setState(() {
      _isRunning = true;
      _status = 'Starting job...';
      _output = '';
    });

    try {
      // Track analytics
      await AnalyticsService.trackCodeExecution(
        lessonId: widget.lessonId,
        language: _selectedLanguage,
        success: false, // Will be updated when job completes
        executionTime: 0,
        codeLength: code.length,
        creditsUsed: 1,
      );

      // Start IDE job
      final jobId = await IdeService.startJob(
        lessonId: widget.lessonId,
        code: code,
        language: _selectedLanguage,
      );

      setState(() {
        _status = 'Job started: $jobId';
      });

      // Watch job status
      _watchJobStatus(jobId);
      
      // Update credits
      _loadCredits();
      
    } catch (e) {
      setState(() {
        _isRunning = false;
        _status = 'Error: $e';
      });
      _showSnackBar('Failed to start job: $e');
    }
  }

  void _watchJobStatus(String jobId) {
    ref.read(ideJobStatusProvider(jobId).stream).listen((job) {
      if (!mounted) return;

      setState(() {
        _status = 'Status: ${job.status}';
      });

      switch (job.status) {
        case 'running':
          setState(() {
            _status = 'Compiling and running your code...';
          });
          break;
        case 'success':
          setState(() {
            _isRunning = false;
            _status = 'Success!';
            _output = _formatJobResult(job.result!);
          });
          _showSnackBar('Code executed successfully!');
          
          // Track successful execution
          AnalyticsService.trackCodeExecution(
            lessonId: widget.lessonId,
            language: _selectedLanguage,
            success: true,
            executionTime: 1000, // Placeholder
            codeLength: _editorController.text.length,
            creditsUsed: 1,
          );
          break;
        case 'fail':
          setState(() {
            _isRunning = false;
            _status = 'Failed';
            _output = _formatJobResult(job.result!);
          });
          _showSnackBar('Code execution failed');
          break;
        case 'cancelled':
          setState(() {
            _isRunning = false;
            _status = 'Cancelled';
          });
          break;
      }
    });
  }

  String _formatJobResult(dynamic result) {
    final buffer = StringBuffer();
    
    if (result.stdout.isNotEmpty) {
      buffer.writeln('=== OUTPUT ===');
      buffer.writeln(result.stdout);
      buffer.writeln();
    }
    
    if (result.stderr.isNotEmpty) {
      buffer.writeln('=== ERRORS ===');
      buffer.writeln(result.stderr);
      buffer.writeln();
    }
    
    buffer.writeln('=== RESULTS ===');
    buffer.writeln('Tests Passed: ${result.testsPassed ? "✅" : "❌"}');
    buffer.writeln('Score: ${result.score}%');
    
    return buffer.toString();
  }

  Future<void> _getAICodeReview() async {
    final code = _editorController.text;
    if (code.isEmpty) {
      _showSnackBar('Please enter some code to review');
      return;
    }

    try {
      _showSnackBar('AI is reviewing your code...');
      
      final review = await AiTutorService.reviewCode(
        code: code,
        lessonId: widget.lessonId,
        language: _selectedLanguage,
      );

      _showCodeReviewDialog(review);
    } catch (e) {
      _showSnackBar('Failed to get AI code review: $e');
    }
  }

  Future<void> _getAIDebuggingHelp() async {
    final code = _editorController.text;
    if (code.isEmpty) {
      _showSnackBar('Please enter some code to debug');
      return;
    }

    try {
      _showSnackBar('AI is analyzing your code for issues...');
      
      final debugHelp = await AiTutorService.getDebuggingHelp(
        code: code,
        error: 'User requested debugging assistance',
        context: 'Solana program development',
      );

      _showDebuggingDialog(debugHelp);
    } catch (e) {
      _showSnackBar('Failed to get AI debugging help: $e');
    }
  }

  void _sendAIMessage() async {
    final message = _aiChatController.text.trim();
    if (message.isEmpty) return;

    // Add user message
    setState(() {
      _aiChatMessages.add(AIChatMessage(
        text: message,
        isUser: true,
        timestamp: DateTime.now(),
      ));
    });

    _aiChatController.clear();

    try {
      // Get AI response
      final explanation = await AiTutorService.explainConcept(
        concept: message,
        userLevel: 'intermediate',
        context: 'Solana development',
      );

      // Add AI response
      setState(() {
        _aiChatMessages.add(AIChatMessage(
          text: explanation,
          isUser: false,
          timestamp: DateTime.now(),
        ));
      });
    } catch (e) {
      setState(() {
        _aiChatMessages.add(AIChatMessage(
          text: 'Sorry, I encountered an error. Please try again.',
          isUser: false,
          timestamp: DateTime.now(),
        ));
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1A2B2E),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          // Header
          _buildHeader(),
          
          // Tab Bar
          _buildTabBar(),
          
          // Tab Content
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildCodeEditor(),
                _buildOutput(),
                _buildAIChat(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: Color(0xFF0F0F0F),
        borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
      ),
      child: Row(
        children: [
          Icon(
            Icons.code,
            color: const Color(0xFF80D8EB),
            size: 20,
          ),
          const SizedBox(width: 8),
          Text(
            'Advanced IDE',
            style: GoogleFonts.inter(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          const Spacer(),
          
          // Language Selector
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFF1A1A1A),
              borderRadius: BorderRadius.circular(8),
            ),
            child: DropdownButton<String>(
              value: _selectedLanguage,
              dropdownColor: const Color(0xFF1A1A1A),
              style: GoogleFonts.inter(
                fontSize: 12,
                color: Colors.white,
              ),
              underline: const SizedBox(),
              items: const [
                DropdownMenuItem(value: 'rust', child: Text('Rust')),
                DropdownMenuItem(value: 'javascript', child: Text('JavaScript')),
                DropdownMenuItem(value: 'typescript', child: Text('TypeScript')),
              ],
              onChanged: (value) {
                setState(() {
                  _selectedLanguage = value!;
                });
              },
            ),
          ),
          const SizedBox(width: 8),
          
          // Credits
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFF80D8EB).withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '$_remainingCredits credits',
              style: GoogleFonts.inter(
                fontSize: 12,
                color: const Color(0xFF80D8EB),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      color: const Color(0xFF0F0F0F),
      child: TabBar(
        controller: _tabController,
        indicatorColor: const Color(0xFF80D8EB),
        labelColor: const Color(0xFF80D8EB),
        unselectedLabelColor: Colors.white70,
        labelStyle: GoogleFonts.inter(
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
        tabs: const [
          Tab(text: 'Code'),
          Tab(text: 'Output'),
          Tab(text: 'AI Chat'),
        ],
      ),
    );
  }

  Widget _buildCodeEditor() {
    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF0F0F0F),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFF80D8EB).withOpacity(0.3)),
      ),
      child: Column(
        children: [
          // Editor
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(16),
              child: TextField(
                controller: _editorController,
                maxLines: null,
                expands: true,
                style: GoogleFonts.sourceCodePro(
                  fontSize: 14,
                  color: Colors.white,
                ),
                decoration: InputDecoration(
                  hintText: '// Write your Solana program here...',
                  hintStyle: GoogleFonts.sourceCodePro(
                    fontSize: 14,
                    color: Colors.white54,
                  ),
                  border: InputBorder.none,
                ),
              ),
            ),
          ),
          
          // Controls
          Container(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    _status,
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      color: Colors.white70,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                
                // AI Features
                if (widget.showAIFeatures) ...[
                  IconButton(
                    onPressed: _getAICodeReview,
                    icon: const Icon(Icons.psychology, size: 20),
                    color: const Color(0xFF80D8EB),
                    tooltip: 'AI Code Review',
                  ),
                  IconButton(
                    onPressed: _getAIDebuggingHelp,
                    icon: const Icon(Icons.bug_report, size: 20),
                    color: const Color(0xFFEF4444),
                    tooltip: 'AI Debugging',
                  ),
                  const SizedBox(width: 8),
                ],
                
                // Run Button
                ElevatedButton.icon(
                  onPressed: _isRunning ? null : _runCode,
                  icon: _isRunning
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.black,
                          ),
                        )
                      : const Icon(Icons.play_arrow, size: 18),
                  label: Text(
                    _isRunning ? 'Running...' : 'Run Code',
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF80D8EB),
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOutput() {
    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF0F0F0F),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFF80D8EB).withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: const BoxDecoration(
              color: Color(0xFF1A2B2E),
              borderRadius: BorderRadius.vertical(top: Radius.circular(8)),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.terminal,
                  color: const Color(0xFF80D8EB),
                  size: 16,
                ),
                const SizedBox(width: 8),
                Text(
                  'Output',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                const Spacer(),
                if (_output.isNotEmpty)
                  IconButton(
                    icon: const Icon(Icons.clear, size: 16),
                    color: Colors.white70,
                    onPressed: () {
                      setState(() {
                        _output = '';
                      });
                    },
                  ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              controller: _outputController,
              padding: const EdgeInsets.all(16),
              child: Text(
                _output.isEmpty ? 'Output will appear here...' : _output,
                style: GoogleFonts.sourceCodePro(
                  fontSize: 12,
                  color: _output.isEmpty ? Colors.white54 : Colors.white,
                  height: 1.4,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAIChat() {
    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF0F0F0F),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFF80D8EB).withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: const BoxDecoration(
              color: Color(0xFF1A2B2E),
              borderRadius: BorderRadius.vertical(top: Radius.circular(8)),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.psychology,
                  color: const Color(0xFF80D8EB),
                  size: 16,
                ),
                const SizedBox(width: 8),
                Text(
                  'AI Assistant',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          
          // Chat Messages
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _aiChatMessages.length,
              itemBuilder: (context, index) {
                final message = _aiChatMessages[index];
                return _buildChatMessage(message);
              },
            ),
          ),
          
          // Input
          Container(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _aiChatController,
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      color: Colors.white,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Ask AI about your code...',
                      hintStyle: GoogleFonts.inter(
                        fontSize: 14,
                        color: Colors.white54,
                      ),
                      filled: true,
                      fillColor: const Color(0xFF1A1A1A),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                    ),
                    onSubmitted: (_) => _sendAIMessage(),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  onPressed: _sendAIMessage,
                  icon: const Icon(Icons.send),
                  color: const Color(0xFF80D8EB),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChatMessage(AIChatMessage message) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: message.isUser 
                  ? const Color(0xFF1D4ED8)
                  : const Color(0xFF80D8EB),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              message.isUser ? Icons.person : Icons.psychology,
              color: Colors.white,
              size: 16,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: message.isUser 
                    ? const Color(0xFF1D4ED8).withOpacity(0.2)
                    : const Color(0xFF1A1A1A),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                message.text,
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: Colors.white,
                  height: 1.4,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showCodeReviewDialog(AiCodeReview review) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A1A),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Row(
          children: [
            Icon(
              Icons.psychology,
              color: const Color(0xFF80D8EB),
              size: 24,
            ),
            const SizedBox(width: 8),
            Text(
              'AI Code Review',
              style: GoogleFonts.inter(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Score
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF0F0F0F),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Text(
                      'Score: ',
                      style: GoogleFonts.inter(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      '${review.score}/10',
                      style: GoogleFonts.inter(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF80D8EB),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Assessment
              Text(
                'Assessment',
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                review.assessment,
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: Colors.white70,
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              'Close',
              style: GoogleFonts.inter(
                color: Colors.white70,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showDebuggingDialog(DebuggingHelp debugHelp) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A1A),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Row(
          children: [
            Icon(
              Icons.bug_report,
              color: const Color(0xFFEF4444),
              size: 24,
            ),
            const SizedBox(width: 8),
            Text(
              'AI Debugging Help',
              style: GoogleFonts.inter(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Root Cause
              Text(
                'Root Cause',
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFFEF4444),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                debugHelp.rootCause,
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: Colors.white70,
                ),
              ),
              const SizedBox(height: 16),

              // Solution
              Text(
                'Solution',
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF10B981),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                debugHelp.solution,
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: Colors.white70,
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              'Close',
              style: GoogleFonts.inter(
                color: Colors.white70,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showPurchaseCreditsDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A1A),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Row(
          children: [
            Icon(
              Icons.credit_card,
              color: const Color(0xFF80D8EB),
              size: 24,
            ),
            const SizedBox(width: 8),
            Text(
              'No Credits Remaining',
              style: GoogleFonts.inter(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'You need credits to run code in the IDE. Purchase credits to continue coding and learning.',
              style: GoogleFonts.inter(
                fontSize: 14,
                color: Colors.white70,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF1D4ED8).withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFF1D4ED8).withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline,
                    color: const Color(0xFF80D8EB),
                    size: 16,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'New users get 5 free credits to get started!',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: const Color(0xFF80D8EB),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              'Cancel',
              style: GoogleFonts.inter(
                color: Colors.white70,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              // Navigate to credit purchase screen
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1D4ED8),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Text(
              'Purchase Credits',
              style: GoogleFonts.inter(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: const Color(0xFF1D4ED8),
        duration: const Duration(seconds: 3),
      ),
    );
  }
}

/// AI Chat Message Model
class AIChatMessage {
  final String text;
  final bool isUser;
  final DateTime timestamp;

  const AIChatMessage({
    required this.text,
    required this.isUser,
    required this.timestamp,
  });
}
