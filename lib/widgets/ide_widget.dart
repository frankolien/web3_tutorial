import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/ide_service.dart';
import '../models/firestore_schema.dart';
import '../screens/credit_purchase_screen.dart';

/// In-app IDE widget with Monaco editor integration
class IdeWidget extends ConsumerStatefulWidget {
  final String lessonId;
  final String? starterCode;
  final String? testCode;

  const IdeWidget({
    super.key,
    required this.lessonId,
    this.starterCode,
    this.testCode,
  });

  @override
  ConsumerState<IdeWidget> createState() => _IdeWidgetState();
}

class _IdeWidgetState extends ConsumerState<IdeWidget> {
  final TextEditingController _codeController = TextEditingController();
  final ScrollController _outputController = ScrollController();
  
  // String _currentJobId = ''; // Unused for now
  bool _isRunning = false;
  String _output = '';
  String _status = 'Ready';
  int _remainingCredits = 0;

  @override
  void initState() {
    super.initState();
    _initializeCode();
    _loadCredits();
  }

  @override
  void dispose() {
    _codeController.dispose();
    _outputController.dispose();
    super.dispose();
  }

  void _initializeCode() {
    if (widget.starterCode != null) {
      _codeController.text = widget.starterCode!;
    }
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
    
    final code = _codeController.text.trim();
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
      // Start IDE job
      final jobId = await IdeService.startJob(
        lessonId: widget.lessonId,
        code: code,
        language: 'rust',
      );

      setState(() {
        // _currentJobId = jobId; // Unused for now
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

  String _formatJobResult(IdeJobResult result) {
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

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: const Color(0xFF1D4ED8),
        duration: const Duration(seconds: 3),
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
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const CreditPurchaseScreen(),
                ),
              ).then((_) {
                // Refresh credits when returning from purchase screen
                _loadCredits();
              });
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

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1A2B2E),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header
          Container(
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
                  'IDE',
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                const Spacer(),
                Row(
                  children: [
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
                    if (_remainingCredits <= 5) ...[
                      const SizedBox(width: 8),
                      InkWell(
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => const CreditPurchaseScreen(),
                            ),
                          ).then((_) {
                            _loadCredits();
                          });
                        },
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1D4ED8),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.add,
                                size: 12,
                                color: Colors.white,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'Buy',
                                style: GoogleFonts.inter(
                                  fontSize: 10,
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          
          // Code Editor
          Flexible(
            flex: 3,
            child: Container(
              height: 200, // Fixed height for code editor
              margin: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF0F0F0F),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFF80D8EB).withOpacity(0.3)),
              ),
              child: TextField(
                controller: _codeController,
                maxLines: null,
                expands: true,
                style: GoogleFonts.sourceCodePro(
                  fontSize: 14,
                  color: Colors.white,
                  height: 1.5,
                ),
                decoration: InputDecoration(
                  hintText: '// Write your Solana program here...\n\nuse solana_program::{\n    account_info::AccountInfo,\n    entrypoint,\n    entrypoint::ProgramResult,\n    pubkey::Pubkey,\n};\n\nentrypoint!(process_instruction);\n\npub fn process_instruction(\n    program_id: &Pubkey,\n    accounts: &[AccountInfo],\n    instruction_data: &[u8],\n) -> ProgramResult {\n    // Your code here\n    Ok(())\n}',
                  hintStyle: GoogleFonts.sourceCodePro(
                    fontSize: 14,
                    color: Colors.white54,
                    height: 1.5,
                  ),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.all(16),
                ),
              ),
            ),
          ),
          
          // Controls
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
          
          // Output
          Flexible(
            flex: 2,
            child: Container(
              height: 150, // Fixed height for output
              margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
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
            ),
          ),
        ],
      ),
    );
  }
}

/// IDE Credits Widget
class IdeCreditsWidget extends ConsumerWidget {
  const IdeCreditsWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final creditsAsync = ref.watch(ideCreditsProvider);

    return creditsAsync.when(
      data: (credits) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: const Color(0xFF80D8EB).withOpacity(0.2),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.code,
              size: 16,
              color: const Color(0xFF80D8EB),
            ),
            const SizedBox(width: 4),
            Text(
              '$credits credits',
              style: GoogleFonts.inter(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF80D8EB),
              ),
            ),
          ],
        ),
      ),
      loading: () => const SizedBox(
        width: 16,
        height: 16,
        child: CircularProgressIndicator(strokeWidth: 2),
      ),
      error: (_, __) => const Icon(
        Icons.error_outline,
        color: Colors.red,
        size: 16,
      ),
    );
  }
}
