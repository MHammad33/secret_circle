import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Dialog for players to submit their hint about the word
class HintSubmissionDialog extends StatefulWidget {
  final String? word;
  final bool isImposter;
  final int roundNumber;
  final Function(String) onHintSubmitted;

  const HintSubmissionDialog({
    super.key,
    required this.word,
    required this.isImposter,
    required this.roundNumber,
    required this.onHintSubmitted,
  });

  @override
  State<HintSubmissionDialog> createState() => _HintSubmissionDialogState();
}

class _HintSubmissionDialogState extends State<HintSubmissionDialog>
    with SingleTickerProviderStateMixin {
  final TextEditingController _hintController = TextEditingController();
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.elasticOut),
    );

    _controller.forward();
  }

  @override
  void dispose() {
    _hintController.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _submitHint() {
    final hint = _hintController.text.trim();

    if (hint.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a hint'),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    if (hint.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Hint must be at least 2 characters'),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    HapticFeedback.mediumImpact();

    // Delay to show submission feedback
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        widget.onHintSubmitted(hint);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return WillPopScope(
      onWillPop: () async => false,
      child: Material(
        color: Colors.black.withOpacity(0.9),
        child: ScaleTransition(
          scale: _scaleAnimation,
          child: Center(
            child: Container(
              margin: const EdgeInsets.all(24),
              constraints: const BoxConstraints(maxWidth: 500),
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: widget.isImposter
                      ? [
                          Colors.red.withOpacity(0.9),
                          Colors.deepOrange.withOpacity(0.9)
                        ]
                      : [
                          Colors.indigo.withOpacity(0.9),
                          Colors.purple.withOpacity(0.9)
                        ],
                ),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: (widget.isImposter ? Colors.red : Colors.indigo)
                        .withOpacity(0.5),
                    blurRadius: 30,
                    spreadRadius: 10,
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Round indicator
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'Round ${widget.roundNumber}',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Icon
                  Icon(
                    widget.isImposter
                        ? Icons.visibility_off_rounded
                        : Icons.lightbulb_rounded,
                    size: 60,
                    color: Colors.white,
                  ),

                  const SizedBox(height: 16),

                  // Title
                  Text(
                    widget.isImposter
                        ? 'You\'re the Imposter!'
                        : 'Your Word',
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: Colors.white70,
                    ),
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 8),

                  // Word display (or imposter message)
                  if (!widget.isImposter)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.5),
                          width: 2,
                        ),
                      ),
                      child: Text(
                        widget.word ?? '',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 2,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),

                  const SizedBox(height: 24),

                  // Instructions
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      widget.isImposter
                          ? 'Give a hint that fits in!\nTry to blend with others without revealing yourself.'
                          : 'Give a hint about your word.\nHelp others identify the imposter!',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: Colors.white.withOpacity(0.9),
                        fontStyle: FontStyle.italic,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Hint input
                  TextField(
                    controller: _hintController,
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.center,
                    maxLength: 50,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: InputDecoration(
                      hintText: 'Enter your hint...',
                      hintStyle: TextStyle(color: Colors.white38),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.white30),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.white30, width: 2),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.white, width: 2),
                      ),
                      filled: true,
                      fillColor: Colors.white.withOpacity(0.1),
                      counterStyle: TextStyle(color: Colors.white60),
                    ),
                    onSubmitted: (_) => _submitHint(),
                    autofocus: true,
                  ),

                  const SizedBox(height: 24),

                  // Submit button
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: _isSubmitting ? null : _submitHint,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: widget.isImposter
                            ? Colors.red
                            : Colors.indigo,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 8,
                      ),
                      child: _isSubmitting
                          ? SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation(
                                  widget.isImposter
                                      ? Colors.red
                                      : Colors.indigo,
                                ),
                              ),
                            )
                          : Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.send_rounded),
                                const SizedBox(width: 8),
                                Text(
                                  'Submit Hint',
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Show hint submission dialog
Future<String?> showHintSubmissionDialog({
  required BuildContext context,
  required String? word,
  required bool isImposter,
  required int roundNumber,
}) async {
  return await showDialog<String>(
    context: context,
    barrierDismissible: false,
    builder: (context) => HintSubmissionDialog(
      word: word,
      isImposter: isImposter,
      roundNumber: roundNumber,
      onHintSubmitted: (hint) => Navigator.of(context).pop(hint),
    ),
  );
}

