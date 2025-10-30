import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/lobby.dart';
import '../models/player.dart';

/// Screen where each player submits their secret word before the game starts
class WordSubmissionScreen extends StatefulWidget {
  final Lobby lobby;
  final String currentPlayerId;
  final Function(Lobby) onAllWordsSubmitted;

  const WordSubmissionScreen({
    super.key,
    required this.lobby,
    required this.currentPlayerId,
    required this.onAllWordsSubmitted,
  });

  @override
  State<WordSubmissionScreen> createState() => _WordSubmissionScreenState();
}

class _WordSubmissionScreenState extends State<WordSubmissionScreen>
    with SingleTickerProviderStateMixin {
  late Lobby _currentLobby;
  final TextEditingController _wordController = TextEditingController();
  bool _isSubmitting = false;
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _currentLobby = widget.lobby;

    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.95, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    // Simulate other players submitting words
    _simulateOtherPlayersSubmitting();
  }

  @override
  void dispose() {
    _wordController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  /// Simulate AI players submitting words
  Future<void> _simulateOtherPlayersSubmitting() async {
    final wordBank = [
      'Ocean', 'Mountain', 'Forest', 'Desert', 'River',
      'Cloud', 'Storm', 'Rainbow', 'Sunset', 'Galaxy',
      'Phoenix', 'Dragon', 'Unicorn', 'Griffin', 'Kraken',
      'Castle', 'Tower', 'Bridge', 'Palace', 'Temple',
      'Crystal', 'Diamond', 'Pearl', 'Ruby', 'Emerald',
    ];

    final otherPlayers = _currentLobby.players
        .where((p) => p.id != widget.currentPlayerId)
        .toList();

    for (int i = 0; i < otherPlayers.length; i++) {
      await Future.delayed(Duration(seconds: 2 + (i % 3)));

      if (!mounted) break;

      // Randomly select a word for the AI player
      final randomWord = wordBank[i % wordBank.length];

      setState(() {
        final updatedWords = Map<String, String>.from(_currentLobby.submittedWords);
        updatedWords[otherPlayers[i].id] = randomWord;
        _currentLobby = _currentLobby.copyWith(submittedWords: updatedWords);
      });

      // Check if all players have submitted
      if (_currentLobby.submittedWords.length == _currentLobby.players.length) {
        _allWordsSubmitted();
        break;
      }
    }
  }

  /// Check if current player has submitted
  bool get _hasSubmitted =>
      _currentLobby.submittedWords.containsKey(widget.currentPlayerId);

  /// Get submission count
  String get _submissionProgress =>
      '${_currentLobby.submittedWords.length}/${_currentLobby.players.length}';

  /// Submit the word
  void _submitWord() {
    final word = _wordController.text.trim();

    if (word.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a word'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (word.length < 3) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Word must be at least 3 characters'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (word.contains(' ')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter only one word (no spaces)'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    HapticFeedback.mediumImpact();

    // Add word to lobby
    final updatedWords = Map<String, String>.from(_currentLobby.submittedWords);
    updatedWords[widget.currentPlayerId] = word;

    setState(() {
      _currentLobby = _currentLobby.copyWith(submittedWords: updatedWords);
      _isSubmitting = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Word "$word" submitted successfully! 🎉'),
        backgroundColor: Colors.green,
      ),
    );

    // Check if all players have submitted
    if (_currentLobby.submittedWords.length == _currentLobby.players.length) {
      _allWordsSubmitted();
    }
  }

  /// Called when all players have submitted their words
  void _allWordsSubmitted() {
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        widget.onAllWordsSubmitted(_currentLobby);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.center,
            radius: 1.5,
            colors: [
              Colors.indigo.withOpacity(0.3),
              Colors.purple.withOpacity(0.2),
              Colors.black.withOpacity(0.8),
              Colors.black,
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Title
                AnimatedBuilder(
                  animation: _pulseAnimation,
                  builder: (context, child) {
                    return Transform.scale(
                      scale: _pulseAnimation.value,
                      child: Column(
                        children: [
                          Icon(
                            Icons.auto_awesome_rounded,
                            size: 80,
                            color: Colors.amber.withOpacity(0.8),
                          ),
                          const SizedBox(height: 24),
                          Text(
                            'Submit Your Secret Word',
                            style: theme.textTheme.headlineMedium?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    );
                  },
                ),

                const SizedBox(height: 16),

                // Description
                Text(
                  'Choose a word that will be used in the game.\nMake it mysterious! 🎭',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: Colors.white70,
                    fontStyle: FontStyle.italic,
                  ),
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 40),

                // Submission progress
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(color: Colors.white30),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.people_rounded, color: Colors.amber, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        'Words Submitted: $_submissionProgress',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 40),

                // Word input (only if not submitted)
                if (!_hasSubmitted) ...[
                  Container(
                    constraints: const BoxConstraints(maxWidth: 400),
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.amber.withOpacity(0.3), width: 2),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.amber.withOpacity(0.1),
                          blurRadius: 20,
                          spreadRadius: 5,
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        TextField(
                          controller: _wordController,
                          style: theme.textTheme.titleLarge?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                          maxLength: 20,
                          textCapitalization: TextCapitalization.words,
                          decoration: InputDecoration(
                            hintText: 'Enter your word...',
                            hintStyle: TextStyle(color: Colors.white38),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: Colors.white30),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: Colors.white30),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: Colors.amber, width: 2),
                            ),
                            filled: true,
                            fillColor: Colors.black26,
                            counterStyle: TextStyle(color: Colors.white60),
                          ),
                          onSubmitted: (_) => _submitWord(),
                        ),
                        const SizedBox(height: 20),
                        SizedBox(
                          width: double.infinity,
                          height: 56,
                          child: ElevatedButton(
                            onPressed: _isSubmitting ? null : _submitWord,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.amber,
                              foregroundColor: Colors.black,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 8,
                            ),
                            child: _isSubmitting
                                ? const SizedBox(
                                    width: 24,
                                    height: 24,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation(Colors.black),
                                    ),
                                  )
                                : Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.check_circle_rounded),
                                      const SizedBox(width: 8),
                                      Text(
                                        'Submit Word',
                                        style: theme.textTheme.titleMedium?.copyWith(
                                          color: Colors.black,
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
                ] else ...[
                  // Already submitted
                  Container(
                    constraints: const BoxConstraints(maxWidth: 400),
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.green.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.green, width: 2),
                    ),
                    child: Column(
                      children: [
                        Icon(
                          Icons.check_circle_rounded,
                          size: 60,
                          color: Colors.green,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Word Submitted!',
                          style: theme.textTheme.titleLarge?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Waiting for other players...',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 40),

                // Players list
                Expanded(
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 500),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.white10),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Players',
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Expanded(
                          child: ListView.builder(
                            itemCount: _currentLobby.players.length,
                            itemBuilder: (context, index) {
                              final player = _currentLobby.players[index];
                              final hasSubmitted =
                                  _currentLobby.submittedWords.containsKey(player.id);

                              return Container(
                                margin: const EdgeInsets.only(bottom: 8),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: hasSubmitted
                                      ? Colors.green.withOpacity(0.2)
                                      : Colors.white.withOpacity(0.05),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: hasSubmitted ? Colors.green : Colors.white10,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 40,
                                      height: 40,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        gradient: LinearGradient(
                                          colors: [Colors.indigo, Colors.purple],
                                        ),
                                      ),
                                      child: Center(
                                        child: Text(
                                          player.name[0].toUpperCase(),
                                          style: theme.textTheme.titleMedium?.copyWith(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        player.name,
                                        style: theme.textTheme.bodyLarge?.copyWith(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                    if (hasSubmitted)
                                      Icon(
                                        Icons.check_circle,
                                        color: Colors.green,
                                        size: 24,
                                      )
                                    else
                                      SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          valueColor: AlwaysStoppedAnimation(
                                            Colors.white38,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              );
                            },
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
    );
  }
}
