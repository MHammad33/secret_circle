import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:math' as math;
import 'dart:async';
import '../models/lobby.dart';
import '../models/player.dart';
import '../utils/game_logic.dart';
import '../widgets/hint_submission_dialog.dart';

/// Game event for activity tracking
class GameEvent {
  final String message;
  final DateTime timestamp;
  final String type; // info, action, vote, reveal
  final Color? color;

  GameEvent({
    required this.message,
    required this.timestamp,
    required this.type,
    this.color,
  });
}

/// Enhanced Secret Circle game screen with immersive gameplay
class EnhancedGameScreen extends StatefulWidget {
  /// The lobby/game data
  final Lobby lobby;
  
  /// Current player ID
  final String currentPlayerId;

  const EnhancedGameScreen({
    super.key,
    required this.lobby,
    required this.currentPlayerId,
  });

  @override
  State<EnhancedGameScreen> createState() => _EnhancedGameScreenState();
}

class _EnhancedGameScreenState extends State<EnhancedGameScreen>
    with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late AnimationController _pulseController;
  late AnimationController _rotateController;
  late AnimationController _atmosphereController;
  late AnimationController _playerSelectController;
  late AnimationController _phaseTransitionController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _pulseAnimation;
  late Animation<double> _rotateAnimation;
  late Animation<double> _atmosphereAnimation;
  late Animation<double> _playerSelectAnimation;
  late Animation<double> _phaseTransitionAnimation;

  // Enhanced game state
  int _currentRound = 1;
  final int _totalRounds = 5;
  String _gamePhase = 'HintSubmission'; // HintSubmission, Discussion, Voting, Reveal
  List<GameEvent> _gameEvents = [];
  Map<String, String> _playerVotes = {}; // voterId -> votedPlayerId
  Map<String, String> _playerHints = {}; // playerId -> hint
  String? _selectedPlayer;
  bool _isNightPhase = false;
  int _timeRemaining = 3; // 90
  Timer? _gameTimer;
  String _mysteryText = "A secret lies within the circle...";
  List<RoundSetup> _roundSetups = [];
  bool _isConnected = true;
  String? _errorMessage;
  bool _gameEnded = false;
  String? _gameResult; // "imposter_caught" or "imposter_wins"
  bool _showPhaseOverlay = false; // Show phase transition overlay
  String _phaseOverlayText = '';
  IconData _phaseOverlayIcon = Icons.info;
  Set<String> _eliminatedThisRound = {};
  int _caughtImposters = 0; // number of rounds where imposter was caught

  @override
  void initState() {
    super.initState();
    
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );
    
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );
    
    _rotateController = AnimationController(
      duration: const Duration(seconds: 20),
      vsync: this,
    );

    _atmosphereController = AnimationController(
      duration: const Duration(seconds: 8),
      vsync: this,
    );

    _playerSelectController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _phaseTransitionController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0)
        .animate(CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut));

    _pulseAnimation = Tween<double>(begin: 0.8, end: 1.0)
        .animate(CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut));

    _rotateAnimation = Tween<double>(begin: 0.0, end: 1.0)
        .animate(CurvedAnimation(parent: _rotateController, curve: Curves.linear));

    _atmosphereAnimation = Tween<double>(begin: 0.0, end: 1.0)
        .animate(CurvedAnimation(parent: _atmosphereController, curve: Curves.easeInOut));

    _playerSelectAnimation = Tween<double>(begin: 1.0, end: 1.2)
        .animate(CurvedAnimation(parent: _playerSelectController, curve: Curves.elasticOut));

    _phaseTransitionAnimation = Tween<double>(begin: 0.0, end: 1.0)
        .animate(CurvedAnimation(parent: _phaseTransitionController, curve: Curves.easeInOut));

    _fadeController.forward();
    _rotateController.repeat();
    _atmosphereController.repeat(reverse: true);
    
    _initializeGame();
  }

  @override
  void dispose() {
    _gameTimer?.cancel();
    _fadeController.dispose();
    _pulseController.dispose();
    _rotateController.dispose();
    _atmosphereController.dispose();
    _playerSelectController.dispose();
    _phaseTransitionController.dispose();
    super.dispose();
  }

  /// Initialize the game with dramatic entry
  void _initializeGame() {
    // Generate round setups with imposter assignments
    _roundSetups = GameLogic.generateRoundSetups(
      players: widget.lobby.players,
      submittedWords: widget.lobby.submittedWords,
      totalRounds: _totalRounds,
    );
    
    _addGameEvent("🌙 The circle gathers under moonlight...", "info", Colors.indigo);
    _addGameEvent("🎭 Secret roles have been distributed", "info", Colors.purple);
    
    // Show word reveal dialog for first round
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) {
        _showWordRevealDialog();
      }
    });
  }

  /// Start the mystery phase with atmosphere
  void _startMysteryPhase() {
    _phaseTransitionController.reset();
    _phaseTransitionController.forward();
    
    // Haptic feedback for phase change
    HapticFeedback.mediumImpact();
    
    setState(() {
      _gamePhase = 'Mystery';
      _mysteryText = "Someone among you harbors a dark secret...";
      _timeRemaining = 30;
    });
    
    _pulseController.repeat(reverse: true);
    _addGameEvent("🔍 The mystery begins...", "info", Colors.amber);
    _startTimer();
  }

  /// Start the discussion phase
  void _startDiscussionPhase() {
    _phaseTransitionController.reset();
    _phaseTransitionController.forward();
    HapticFeedback.mediumImpact();
    
    setState(() {
      _gamePhase = 'Discussion';
      _timeRemaining = 90;
    });
    
    _addGameEvent("💬 Discussion phase - Share your suspicions", "info", Colors.blue);
    _startTimer();
    _showPhaseTransitionOverlay(
      '💬 DISCUSSION PHASE\nShare your suspicions',
      Icons.forum_rounded,
    );
  }

  /// Start the voting phase
  void _startVotingPhase() {
    _phaseTransitionController.reset();
    _phaseTransitionController.forward();
    HapticFeedback.heavyImpact();
    
    setState(() {
      _gamePhase = 'Voting';
      _timeRemaining = 60;
      _selectedPlayer = null;
    });
    
    _addGameEvent("🗳️ Voting phase - Choose wisely", "info", Colors.orange);
    _startTimer();
    _showPhaseTransitionOverlay(
      '🗳️ VOTING PHASE\nChoose the imposter wisely',
      Icons.how_to_vote_rounded,
    );
  }

  /// Reveal phase with dramatic results
  void _startRevealPhase() {
    _phaseTransitionController.reset();
    _phaseTransitionController.forward();
    HapticFeedback.heavyImpact();
    
    setState(() {
      _gamePhase = 'Reveal';
      _timeRemaining = 30;
    });
    
    _addGameEvent("🎭 The truth is revealed...", "reveal", Colors.red);
    
    // Check voting results
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        _checkVotingResults();
      }
    });
    
    _startTimer();
  }
  
  /// Check voting results and determine if imposter was caught
  void _checkVotingResults() {
    if (_playerVotes.isEmpty) {
      _addGameEvent("⚠️ No votes were cast!", "reveal", Colors.orange);
      return;
    }
    
    // Get most voted player
    final mostVotedPlayer = GameLogic.getMostVotedPlayer(votes: _playerVotes);
    
    if (mostVotedPlayer == null) {
      _addGameEvent("⚠️ No clear majority!", "reveal", Colors.orange);
      return;
    }
    
    // Skip if already eliminated (edge-case)
    if (_eliminatedThisRound.contains(mostVotedPlayer)) {
      _addGameEvent("ℹ️ Ignored vote for eliminated player.", "reveal", Colors.grey);
      return;
    }

    // Check if voted player is the imposter
    final isImposter = GameLogic.isVotedPlayerImposter(
      roundSetups: _roundSetups,
      roundNumber: _currentRound,
      votedPlayerId: mostVotedPlayer,
    );
    
    final votedPlayerName = widget.lobby.players
        .firstWhere((p) => p.id == mostVotedPlayer)
        .name;
    
    HapticFeedback.heavyImpact();
    
    if (isImposter) {
      // Imposter caught: end ONLY this round
      _addGameEvent("✅ $votedPlayerName was the imposter!", "reveal", Colors.green);
      _caughtImposters += 1;

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          title: const Text('Imposter Caught'),
          content: Text('You found the imposter for Round $_currentRound: $votedPlayerName.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Next'),
            ),
          ],
        ),
      ).then((_) {
        // Advance to next round or end if last round
        if (_currentRound < _totalRounds) {
          setState(() {
            _currentRound += 1;
            _playerVotes.clear();
            _playerHints.clear();
            _selectedPlayer = null;
            _eliminatedThisRound.clear();
          });
          _showWordRevealDialog();
        } else {
          // Last round completed: show final end dialog (players win last round)
          _showEndGameDialog(playerWin: true, imposterName: votedPlayerName);
        }
      });
    } else {
      // Eliminate wrong player and notify everyone
      setState(() {
        _eliminatedThisRound.add(mostVotedPlayer);
      });

      _addGameEvent("❌ $votedPlayerName was NOT the imposter! Eliminated.", "reveal", Colors.red);

      // Show a brief dialog to notify elimination
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          title: const Text('Player Eliminated'),
          content: Text('$votedPlayerName was not the imposter and has been eliminated.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Continue'),
            ),
          ],
        ),
      ).then((_) {
        // If only imposter remains, imposter wins the round/game
        final imposterId = GameLogic.getImposterForRound(
          roundSetups: _roundSetups,
          roundNumber: _currentRound,
        );
        final remaining = widget.lobby.players
            .where((p) => !_eliminatedThisRound.contains(p.id))
            .toList();
        if (remaining.length == 1 && remaining.first.id == imposterId) {
          final impName = remaining.first.name;
          _addGameEvent("😈 $impName remains. Imposter wins!", "reveal", Colors.red);
          if (_currentRound < _totalRounds) {
            // End this round with imposter win, then proceed to next
            showDialog(
              context: context,
              barrierDismissible: false,
              builder: (ctx2) => AlertDialog(
                title: const Text('Imposter Wins Round'),
                content: Text('Imposter $impName wins Round $_currentRound.'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(ctx2).pop(),
                    child: const Text('Next'),
                  ),
                ],
              ),
            ).then((_) {
              setState(() {
                _currentRound += 1;
                _playerVotes.clear();
                _playerHints.clear();
                _selectedPlayer = null;
                _eliminatedThisRound.clear();
              });
              _showWordRevealDialog();
            });
          } else {
            // Last round: end game with imposter win
            _showEndGameDialog(playerWin: false, imposterName: impName);
          }
          return;
        }

        // Otherwise, reset votes/hints and loop the same round again starting with hints
        setState(() {
          _playerVotes.clear();
          _playerHints.clear();
          _selectedPlayer = null;
        });
        _showWordRevealDialog();
      });
    }
  }

  /// Start phase timer
  void _startTimer() {
    _gameTimer?.cancel();
    _gameTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      
      setState(() {
        _timeRemaining--;
      });
      
      if (_timeRemaining <= 0) {
        timer.cancel();
        _nextPhase();
      }
    });
  }

  /// Move to next phase
  void _nextPhase() {
    switch (_gamePhase) {
      case 'HintSubmission':
        _startDiscussionPhase();
        break;
      case 'Discussion':
        _startVotingPhase();
        break;
      case 'Voting':
        _startRevealPhase();
        break;
      case 'Reveal':
        _nextRound();
        break;
    }
  }

  /// Start next round
  void _nextRound() {
    // Check if game should end (imposter wins after all rounds)
    if (_currentRound >= _totalRounds && !_gameEnded) {
      _addGameEvent("😈 The imposter survived all rounds!", "reveal", Colors.red);
      _addGameEvent("🎭 The imposter wins!", "reveal", Colors.red);
      
      final imposterId = GameLogic.getImposterForRound(
        roundSetups: _roundSetups,
        roundNumber: _currentRound,
      );
      
      final imposterName = imposterId != null
          ? widget.lobby.players.firstWhere((p) => p.id == imposterId).name
          : "Unknown";
      
      setState(() {
        _gameEnded = true;
        _gameResult = "imposter_wins";
      });
      
      Future.delayed(const Duration(seconds: 3), () {
        if (mounted) {
          _showEndGameDialog(playerWin: false, imposterName: imposterName);
        }
      });
      return;
    }
    
    if (_gameEnded) return; // Don't continue if game ended
    
    setState(() {
      _currentRound++;
      _playerVotes.clear();
      _playerHints.clear();
      _selectedPlayer = null;
      _eliminatedThisRound.clear();
    });
    
    _addGameEvent("🔄 Round $_currentRound begins", "info", Colors.green);
    
    // Show word reveal for new round
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) {
        _showWordRevealDialog();
      }
    });
  }

  /// Add game event to log
  void _addGameEvent(String message, String type, Color? color) {
    setState(() {
      _gameEvents.insert(0, GameEvent(
        message: message,
        timestamp: DateTime.now(),
        type: type,
        color: color,
      ));
    });
  }

  /// Handle player selection
  void _selectPlayer(String playerId) {
    // Haptic feedback for selection
    HapticFeedback.selectionClick();
    
    // Animate player selection
    _playerSelectController.forward().then((_) {
      _playerSelectController.reverse();
    });
    
    setState(() {
      _selectedPlayer = playerId;
    });
    
    final player = widget.lobby.players.firstWhere((p) => p.id == playerId);
    _addGameEvent("👉 You selected ${player.name}", "action", Colors.purple);
  }

  /// Cast vote
  void _castVote() {
    if (_selectedPlayer == null) return;
    
    setState(() {
      _playerVotes[widget.currentPlayerId] = _selectedPlayer!;
    });
    
    final selectedPlayer = widget.lobby.players.firstWhere((p) => p.id == _selectedPlayer);
    _addGameEvent("🗳️ You voted for ${selectedPlayer.name}", "vote", Colors.orange);
    
    // Simulate other players voting
    _simulateOtherVotes();
  }

  /// Simulate other players voting
  void _simulateOtherVotes() {
    // Use game logic to simulate AI votes (exclude eliminated)
    final activePlayers = widget.lobby.players
        .where((p) => !_eliminatedThisRound.contains(p.id))
        .toList();
    final aiVotes = GameLogic.simulateAIVotes(
      players: activePlayers,
      currentPlayerId: widget.currentPlayerId,
      currentPlayerVote: _playerVotes[widget.currentPlayerId],
      roundNumber: _currentRound,
      roundSetups: _roundSetups,
    );

    setState(() {
      _playerVotes.addAll(aiVotes);
    });

    // Proceed to reveal after short delay
    _gameTimer?.cancel();
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) _startRevealPhase();
    });
  }

  /// Get current player
  Player? _getCurrentPlayer() {
    try {
      return widget.lobby.players.firstWhere((p) => p.id == widget.currentPlayerId);
    } catch (e) {
      return null;
    }
  }

  /// Calculate player position around circle with responsive design
  Offset _getPlayerPosition(int index, double radius, Size screenSize) {
    // Use center of available space
    final center = Offset(screenSize.width / 2, screenSize.height / 2);
    
    // Calculate angle, starting from top (90 degrees offset)
    final angle = (2 * math.pi * index) / widget.lobby.players.length - (math.pi / 2);
    
    return Offset(
      center.dx + radius * math.cos(angle),
      center.dy + radius * math.sin(angle),
    );
  }

  /// End game
  void _endGame() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('🎭 End Game'),
        content: const Text('Are you sure you want to leave the circle?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Stay'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.of(context).pop();
            },
            child: Text('Leave Circle', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final screenSize = MediaQuery.of(context).size;

    return FadeTransition(
      opacity: _fadeAnimation,
      child: Scaffold(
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
          child: AnimatedBuilder(
            animation: _atmosphereAnimation,
            builder: (context, child) {
              return Container(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: Alignment.center,
                    radius: 1.0 + (_atmosphereAnimation.value * 0.5),
                    colors: [
                      Colors.amber.withOpacity(0.1 * _atmosphereAnimation.value),
                      Colors.transparent,
                    ],
                  ),
                ),
                child: SafeArea(
                  child: Column(
                    children: [
                      // Enhanced header
                      _buildGameHeader(theme, colorScheme),
                      
                      // Connection status indicator
                      if (!_isConnected || _errorMessage != null)
                        _buildConnectionStatus(theme),
                      
                      // Main game area
                      Expanded(
                        child: _buildGameArea(screenSize, theme, colorScheme),
                      ),
                      
                      // Enhanced controls
                      _buildGameControls(theme, colorScheme),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  /// Build enhanced game header
  Widget _buildGameHeader(ThemeData theme, ColorScheme colorScheme) {
    return Semantics(
      container: true,
      label: 'Game header with lobby information and timer',
      child: Container(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            // Close button
            Semantics(
              button: true,
              label: 'Leave game and return to lobby',
              child: IconButton(
                onPressed: _endGame,
                icon: Icon(Icons.close_rounded, color: Colors.white70),
                tooltip: 'Leave Circle',
              ),
            ),
          
          const SizedBox(width: 16),
          
          // Game info
          Expanded(
            child: Semantics(
              label: 'Game information: ${widget.lobby.name}, Round $_currentRound, $_gamePhase phase',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '🎭 ${widget.lobby.name}',
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                    semanticsLabel: 'Lobby: ${widget.lobby.name}',
                  ),
                  Text(
                    'Round $_currentRound • $_gamePhase',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: Colors.white70,
                    ),
                    semanticsLabel: 'Round $_currentRound, $_gamePhase phase',
                  ),
                ],
              ),
            ),
          ),
          
          // Timer
          Semantics(
            label: 'Phase timer: $_timeRemaining seconds remaining',
            liveRegion: true,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: _getPhaseColor().withOpacity(0.2),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: _getPhaseColor(), width: 2),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.timer_rounded, color: _getPhaseColor(), size: 18),
                  const SizedBox(width: 6),
                  Text(
                    '${_timeRemaining}s',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: _getPhaseColor(),
                      fontWeight: FontWeight.w700,
                    ),
                    semanticsLabel: '$_timeRemaining seconds remaining',
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
    );
  }

  /// Build connection status indicator
  Widget _buildConnectionStatus(ThemeData theme) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: _isConnected ? Colors.orange.withOpacity(0.2) : Colors.red.withOpacity(0.2),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: _isConnected ? Colors.orange : Colors.red,
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            _isConnected ? Icons.warning_rounded : Icons.wifi_off_rounded,
            color: _isConnected ? Colors.orange : Colors.red,
            size: 16,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              _errorMessage ?? (_isConnected ? 'Connection unstable' : 'Disconnected'),
              style: theme.textTheme.bodySmall?.copyWith(
                color: _isConnected ? Colors.orange : Colors.red,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Build enhanced game area with player grid (performant)
  Widget _buildGameArea(Size screenSize, ThemeData theme, ColorScheme colorScheme) {
    final isSmallScreen = screenSize.width < 600;
    final visiblePlayers = widget.lobby.players
        .where((p) => !_eliminatedThisRound.contains(p.id))
        .toList();

    return RepaintBoundary(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Phase indicator
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              decoration: BoxDecoration(
                color: _getPhaseColor().withOpacity(0.12),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: _getPhaseColor(), width: 1.5),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(_getPhaseIcon(), color: _getPhaseColor(), size: 22),
                  const SizedBox(width: 8),
                  Text(
                    _gamePhase,
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: _getPhaseColor(),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Players grid
            Expanded(
              child: GridView.builder(
                key: const PageStorageKey('players-grid'),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: isSmallScreen ? 2 : 3,
                  childAspectRatio: isSmallScreen ? 0.9 : 1.0,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
                itemCount: visiblePlayers.length,
                itemBuilder: (context, index) {
                  final player = visiblePlayers[index];
                  final isCurrentPlayer = player.id == widget.currentPlayerId;
                  final isSelected = _selectedPlayer == player.id;
                  final hasVoted = _playerVotes.containsKey(player.id);
                  final canSelect = _gamePhase == 'Voting' && !isCurrentPlayer;

                  final isImposterInRound = GameLogic.isPlayerImposterInRound(
                    roundSetups: _roundSetups,
                    roundNumber: _currentRound,
                    playerId: player.id,
                  );

                  return PlayerCard(
                    key: ValueKey(player.id),
                    name: player.name,
                    isCurrentPlayer: isCurrentPlayer,
                    isSelected: isSelected,
                    hasVoted: hasVoted,
                    canSelect: canSelect,
                    isImposterInRound: isImposterInRound,
                    onTap: canSelect ? () => _selectPlayer(player.id) : null,
                    theme: theme,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Build enhanced player avatar
  Widget _buildEnhancedPlayerAvatar(
    Player player, bool isCurrentPlayer, bool isSelected, bool hasVoted, 
    ThemeData theme, int index,
  ) {
    // Check if player is imposter in current round for display purposes
    final isImposterInRound = GameLogic.isPlayerImposterInRound(
      roundSetups: _roundSetups,
      roundNumber: _currentRound,
      playerId: player.id,
    );
    final role = isCurrentPlayer && isImposterInRound ? '🎭' : '';
    final canSelect = _gamePhase == 'Voting' && !isCurrentPlayer;
    
    return GestureDetector(
      onTap: canSelect ? () => _selectPlayer(player.id) : null,
      behavior: HitTestBehavior.opaque,
      child: Semantics(
        button: canSelect,
        enabled: canSelect,
        label: isCurrentPlayer 
          ? 'You: ${player.name}, Role: $role'
          : canSelect
            ? 'Select ${player.name} for voting${isSelected ? ', currently selected' : ''}'
            : '${player.name}${hasVoted ? ', has voted' : ''}',
        child: AnimatedBuilder(
          animation: _playerSelectAnimation,
          builder: (context, child) {
            return AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: 80,
              height: 100,
              transform: isSelected 
                ? (Matrix4.identity()..scale(_playerSelectAnimation.value))
                : Matrix4.identity(),
              child: Column(
                children: [
                  // Enhanced avatar
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: isCurrentPlayer
                            ? [Colors.amber, Colors.orange]
                            : isSelected
                                ? [Colors.red, Colors.pink]
                                : canSelect
                                    ? [Colors.blue, Colors.cyan]
                                    : [Colors.indigo, Colors.purple],
                      ),
                      border: Border.all(
                        color: hasVoted 
                            ? Colors.green 
                            : isSelected 
                                ? Colors.red 
                                : canSelect 
                                    ? Colors.white 
                                    : Colors.white30,
                        width: isSelected ? 4 : canSelect ? 3 : 2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: (isCurrentPlayer 
                              ? Colors.amber 
                              : isSelected 
                                  ? Colors.red 
                                  : canSelect 
                                      ? Colors.blue 
                                      : Colors.indigo)
                              .withOpacity(0.5),
                          blurRadius: isSelected ? 20 : canSelect ? 15 : 10,
                          spreadRadius: isSelected ? 2 : canSelect ? 1 : 0,
                        ),
                      ],
                    ),
                    child: Stack(
                      children: [
                        Center(
                          child: Text(
                            player.name.isNotEmpty ? player.name[0].toUpperCase() : '?',
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        
                        // Vote indicator
                        if (hasVoted)
                          Positioned(
                            bottom: -2,
                            right: -2,
                            child: Container(
                              width: 20,
                              height: 20,
                              decoration: BoxDecoration(
                                color: Colors.green,
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white, width: 2),
                              ),
                              child: Icon(Icons.check, size: 12, color: Colors.white),
                            ),
                          ),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 6),
                  
                  // Player name and role
                  Text(
                    player.name,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: isCurrentPlayer ? Colors.amber : Colors.white70,
                      fontWeight: isCurrentPlayer ? FontWeight.w600 : FontWeight.normal,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  
                  if (isCurrentPlayer)
                    Text(
                      role,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: Colors.amber,
                        fontSize: 10,
                      ),
                      textAlign: TextAlign.center,
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  /// Build enhanced game controls with responsive design
  Widget _buildGameControls(ThemeData theme, ColorScheme colorScheme) {
    final screenSize = MediaQuery.of(context).size;
    final isSmallScreen = screenSize.height < 600;
    
    return Container(
      margin: EdgeInsets.all(isSmallScreen ? 12 : 16),
      padding: EdgeInsets.all(isSmallScreen ? 16 : 20),
      decoration: BoxDecoration(
        color: Colors.black87,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _getPhaseColor().withOpacity(0.3)),
        boxShadow: [
          BoxShadow(
            color: _getPhaseColor().withOpacity(0.2),
            blurRadius: 20,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Phase-specific actions
          _buildPhaseActions(theme),
          
          const SizedBox(height: 16),
          
          // Game events log with responsive height
          Container(
            height: isSmallScreen ? 100 : 120,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.black54,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white10),
            ),
            child: Semantics(
              label: 'Game activity log',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '📜 Circle Chronicles',
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: Colors.white70,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: ListView.builder(
                      reverse: true,
                      itemCount: _gameEvents.length,
                      itemBuilder: (context, index) {
                        final event = _gameEvents[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Text(
                            event.message,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: event.color ?? Colors.white60,
                              fontSize: isSmallScreen ? 11 : 12,
                            ),
                            semanticsLabel: event.message,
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
    );
  }

  /// Build phase-specific action buttons
  Widget _buildPhaseActions(ThemeData theme) {
    switch (_gamePhase) {
      case 'HintSubmission':
        return Column(
          children: [
            // Phase instruction
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.cyan.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.cyan.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  Icon(Icons.people_rounded, color: Colors.cyan, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Waiting for all players to submit their hints...',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: Colors.cyan,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            // Hints progress
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.cyan.withOpacity(0.05),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Hints Submitted: ${_playerHints.length}/${widget.lobby.players.length}',
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: Colors.cyan,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: _playerHints.length / widget.lobby.players.length,
                    backgroundColor: Colors.white10,
                    valueColor: AlwaysStoppedAnimation(Colors.cyan),
                  ),
                ],
              ),
            ),
          ],
        );
        
      case 'Mystery':
        return Column(
          children: [
            // Phase instruction
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.amber.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.amber.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  Icon(Icons.lightbulb_outline, color: Colors.amber, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Study the circle. Someone harbors a secret...',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: Colors.amber,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Semantics(
                    button: true,
                    label: 'Contemplate the mystery and observe other players',
                    child: ElevatedButton.icon(
                      onPressed: () {
                        HapticFeedback.lightImpact();
                        _addGameEvent("🤔 You pondered the mystery...", "action", Colors.amber);
                      },
                      icon: Icon(Icons.psychology_rounded),
                      label: Text('Contemplate'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.amber.withOpacity(0.2),
                        foregroundColor: Colors.amber,
                        side: BorderSide(color: Colors.amber),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        );
        
      case 'Discussion':
        return Column(
          children: [
            // Phase instruction
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.blue.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  Icon(Icons.forum_outlined, color: Colors.blue, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Review hints and discuss suspicions',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: Colors.blue,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            // Show all hints
            if (_playerHints.isNotEmpty)
              Container(
                constraints: const BoxConstraints(maxHeight: 150),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.blue.withOpacity(0.2)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '💭 Everyone\'s Hints:',
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: Colors.blue,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: ListView.builder(
                        itemCount: _playerHints.length,
                        itemBuilder: (context, index) {
                          final playerId = _playerHints.keys.elementAt(index);
                          final hint = _playerHints[playerId]!;
                          final player = widget.lobby.players.firstWhere((p) => p.id == playerId);
                          final isCurrentPlayer = playerId == widget.currentPlayerId;

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: RichText(
                              text: TextSpan(
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: Colors.white70,
                                  fontSize: 11,
                                ),
                                children: [
                                  TextSpan(
                                    text: '${player.name}: ',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: isCurrentPlayer ? Colors.cyan : Colors.white,
                                    ),
                                  ),
                                  TextSpan(text: '"$hint"'),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Semantics(
                    button: true,
                    label: 'Share your thoughts and suspicions with other players',
                    child: ElevatedButton.icon(
                      onPressed: () {
                        HapticFeedback.lightImpact();
                        _addGameEvent("💬 You shared your thoughts", "action", Colors.blue);
                      },
                      icon: Icon(Icons.chat_rounded),
                      label: Text('Speak'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue.withOpacity(0.2),
                        foregroundColor: Colors.blue,
                        side: BorderSide(color: Colors.blue),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Semantics(
                    button: true,
                    label: 'Observe other players carefully for clues',
                    child: ElevatedButton.icon(
                      onPressed: () {
                        HapticFeedback.lightImpact();
                        _addGameEvent("👁️ You observed carefully", "action", Colors.purple);
                      },
                      icon: Icon(Icons.visibility_rounded),
                      label: Text('Observe'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.purple.withOpacity(0.2),
                        foregroundColor: Colors.purple,
                        side: BorderSide(color: Colors.purple),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        );
        
      case 'Voting':
        return Column(
          children: [
            // Phase instruction
            if (_selectedPlayer == null)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.orange.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.orange.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.touch_app_outlined, color: Colors.orange, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Tap a player above to select them for voting',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: Colors.orange,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            
            if (_selectedPlayer != null)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.red.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.how_to_vote_rounded, color: Colors.red),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Selected: ${widget.lobby.players.firstWhere((p) => p.id == _selectedPlayer).name}',
                        style: theme.textTheme.bodyMedium?.copyWith(color: Colors.red),
                      ),
                    ),
                  ],
                ),
              ),
            
            const SizedBox(height: 12),
            
            Row(
              children: [
                Expanded(
                  child: Semantics(
                    button: true,
                    label: _playerVotes.containsKey(widget.currentPlayerId) 
                        ? 'Vote has been cast'
                        : _selectedPlayer != null
                          ? 'Cast your vote for ${widget.lobby.players.firstWhere((p) => p.id == _selectedPlayer).name}'
                          : 'Select a player first to cast your vote',
                    child: ElevatedButton.icon(
                      onPressed: _selectedPlayer != null && !_playerVotes.containsKey(widget.currentPlayerId)
                          ? () {
                              HapticFeedback.heavyImpact();
                              _castVote();
                            }
                          : null,
                      icon: Icon(Icons.how_to_vote_rounded),
                      label: Text(_playerVotes.containsKey(widget.currentPlayerId) 
                          ? 'Vote Cast' 
                          : 'Cast Vote'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _playerVotes.containsKey(widget.currentPlayerId)
                            ? Colors.green.withOpacity(0.2)
                            : Colors.orange.withOpacity(0.2),
                        foregroundColor: _playerVotes.containsKey(widget.currentPlayerId)
                            ? Colors.green
                            : Colors.orange,
                        side: BorderSide(color: _playerVotes.containsKey(widget.currentPlayerId)
                            ? Colors.green
                            : Colors.orange),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        );
        
      default:
        return Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: _nextPhase,
                icon: Icon(Icons.skip_next_rounded),
                label: Text('Continue'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _getPhaseColor().withOpacity(0.2),
                  foregroundColor: _getPhaseColor(),
                  side: BorderSide(color: _getPhaseColor()),
                ),
              ),
            ),
          ],
        );
    }
  }

  /// Get color for current phase
  Color _getPhaseColor() {
    switch (_gamePhase) {
      case 'HintSubmission':
        return Colors.cyan;
      case 'Discussion':
        return Colors.blue;
      case 'Voting':
        return Colors.orange;
      case 'Reveal':
        return Colors.red;
      default:
        return Colors.indigo;
    }
  }

  /// Get icon for current phase
  IconData _getPhaseIcon() {
    switch (_gamePhase) {
      case 'HintSubmission':
        return Icons.lightbulb_rounded;
      case 'Discussion':
        return Icons.forum_rounded;
      case 'Voting':
        return Icons.how_to_vote_rounded;
      case 'Reveal':
        return Icons.visibility_rounded;
      default:
        return Icons.circle_outlined;
    }
  }

  /// Show hint submission dialog for current round
  void _showWordRevealDialog() async {
    final playerWord = GameLogic.getPlayerWordForRound(
      roundSetups: _roundSetups,
      roundNumber: _currentRound,
      playerId: widget.currentPlayerId,
    );

    final isImposter = GameLogic.isPlayerImposterInRound(
      roundSetups: _roundSetups,
      roundNumber: _currentRound,
      playerId: widget.currentPlayerId,
    );

    // Show hint submission dialog
    final hint = await showHintSubmissionDialog(
      context: context,
      word: playerWord,
      isImposter: isImposter,
      roundNumber: _currentRound,
    );

    if (hint != null && mounted) {
      // Store the player's hint
      setState(() {
        _playerHints[widget.currentPlayerId] = hint;
      });

      _addGameEvent("💭 You submitted your hint", "action", Colors.purple);

      // Simulate other players submitting hints
      _simulateOtherHints();

      // Start hint submission phase
      _startHintSubmissionPhase();
    }
  }

  /// Simulate other players submitting hints
  void _simulateOtherHints() {
    final hintTemplates = [
      'Something round',
      'Very common',
      'Found in nature',
      'Used daily',
      'Has multiple uses',
      'Can be large or small',
      'Made by humans',
      'Found everywhere',
      'Essential item',
      'Popular thing',
    ];

    final otherPlayers = widget.lobby.players
        .where((p) => p.id != widget.currentPlayerId && !_eliminatedThisRound.contains(p.id))
        .toList();

    for (int i = 0; i < otherPlayers.length; i++) {
      Future.delayed(Duration(seconds: 1 + i), () {
        if (mounted && _gamePhase == 'HintSubmission') {
          final hint = hintTemplates[i % hintTemplates.length];

          setState(() {
            _playerHints[otherPlayers[i].id] = hint;
          });

          _addGameEvent(
            "${otherPlayers[i].name} submitted a hint",
            "info",
            Colors.grey,
          );

          // Check if all players submitted hints
          if (_playerHints.length >= widget.lobby.players.length) {
            Future.delayed(const Duration(seconds: 1), () {
              if (mounted) {
                _startDiscussionPhase();
              }
            });
          }
        }
      });
    }
  }

  /// Start hint submission phase
  void _startHintSubmissionPhase() {
    setState(() {
      _gamePhase = 'HintSubmission';
      _timeRemaining = 60;
    });

    _addGameEvent("💭 Waiting for all hints...", "info", Colors.cyan);
  }

  /// Show end game dialog
  void _showEndGameDialog({required bool playerWin, required String imposterName}) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(
              playerWin ? Icons.celebration_rounded : Icons.warning_rounded,
              color: playerWin ? Colors.green : Colors.red,
              size: 32,
            ),
            const SizedBox(width: 12),
            Text(playerWin ? 'Victory!' : 'Game Over'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              playerWin
                  ? 'The group successfully identified the imposter!'
                  : 'The imposter survived all rounds!',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: playerWin
                    ? Colors.green.withOpacity(0.1)
                    : Colors.red.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: playerWin ? Colors.green : Colors.red,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.person_rounded,
                    color: playerWin ? Colors.green : Colors.red,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Imposter: $imposterName',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: playerWin ? Colors.green : Colors.red,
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
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.of(context).pop(); // Return to lobby/home
            },
            child: const Text('Leave'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.of(context).pop(); // Return to lobby/home
            },
            child: const Text('Back to Lobby'),
          ),
        ],
      ),
    );
  }

  /// Show phase transition overlay
  void _showPhaseTransitionOverlay(String text, IconData icon) {
    if (_showPhaseOverlay) return; // Prevent repeated show calls while overlay is active
    setState(() {
      _showPhaseOverlay = true;
      _phaseOverlayText = text;
      _phaseOverlayIcon = icon;
    });
    Future.delayed(const Duration(milliseconds: 2000), () {
      if (mounted) {
        setState(() { _showPhaseOverlay = false; });
      }
    });
  }

  /// Build phase overlay widget
  Widget _buildPhaseOverlay(ThemeData theme) {
    return AnimatedOpacity(
      opacity: _showPhaseOverlay ? 1.0 : 0.0,
      duration: const Duration(milliseconds: 500),
      child: Container(
        color: Colors.black.withOpacity(0.7),
        child: Center(
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.5, end: 1.0),
            duration: const Duration(milliseconds: 500),
            builder: (context, scale, child) {
              return Transform.scale(
                scale: scale,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 32),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: _gamePhase == 'Discussion'
                          ? [Colors.blue.withOpacity(0.9), Colors.cyan.withOpacity(0.9)]
                          : [Colors.orange.withOpacity(0.9), Colors.deepOrange.withOpacity(0.9)],
                    ),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.3),
                      width: 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: (_gamePhase == 'Discussion' ? Colors.blue : Colors.orange).withOpacity(0.5),
                        blurRadius: 30,
                        spreadRadius: 10,
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(_phaseOverlayIcon, size: 64, color: Colors.white),
                      const SizedBox(height: 16),
                      Text(
                        _phaseOverlayText,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.headlineMedium?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 28,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class PlayerCard extends StatelessWidget {
  final String name;
  final bool isCurrentPlayer;
  final bool isSelected;
  final bool hasVoted;
  final bool canSelect;
  final bool isImposterInRound;
  final VoidCallback? onTap;
  final ThemeData theme;

  const PlayerCard({
    super.key,
    required this.name,
    required this.isCurrentPlayer,
    required this.isSelected,
    required this.hasVoted,
    required this.canSelect,
    required this.isImposterInRound,
    required this.onTap,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isCurrentPlayer
                ? [Colors.amber.withOpacity(0.28), Colors.orange.withOpacity(0.28)]
                : isSelected
                    ? [Colors.red.withOpacity(0.36), Colors.pink.withOpacity(0.36)]
                    : canSelect
                        ? [Colors.blue.withOpacity(0.28), Colors.cyan.withOpacity(0.28)]
                        : [Colors.indigo.withOpacity(0.18), Colors.purple.withOpacity(0.18)],
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: hasVoted
                ? Colors.green
                : isSelected
                    ? Colors.red
                    : canSelect
                        ? Colors.white
                        : Colors.white30,
            width: isSelected ? 4 : canSelect ? 3 : 2,
          ),
          boxShadow: [
            BoxShadow(
              color: (isCurrentPlayer
                      ? Colors.amber
                      : isSelected
                          ? Colors.red
                          : canSelect
                              ? Colors.blue
                              : Colors.indigo)
                  .withOpacity(0.35),
              blurRadius: isSelected ? 16 : canSelect ? 12 : 8,
              spreadRadius: isSelected ? 2 : canSelect ? 1 : 0,
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Avatar
              Container(
                width: 70,
                height: 70,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: isCurrentPlayer
                        ? [Colors.amber, Colors.orange]
                        : isSelected
                            ? [Colors.red, Colors.pink]
                            : canSelect
                                ? [Colors.blue, Colors.cyan]
                                : [Colors.indigo, Colors.purple],
                  ),
                  border: Border.all(color: Colors.white, width: 3),
                ),
                child: Stack(
                  children: [
                    Center(
                      child: Text(
                        name.isNotEmpty ? name[0].toUpperCase() : '?',
                        style: theme.textTheme.headlineMedium?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    if (hasVoted)
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            color: Colors.green,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                          child: const Icon(Icons.check, size: 14, color: Colors.white),
                        ),
                      ),
                  ],
                ),
              ),

              const SizedBox(height: 10),

              // Name
              Text(
                name,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: isCurrentPlayer ? FontWeight.bold : FontWeight.w600,
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),

              const SizedBox(height: 4),

              // Badges
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (isCurrentPlayer)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.amber.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.amber),
                      ),
                      child: Text(
                        'YOU',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: Colors.amber,
                          fontWeight: FontWeight.bold,
                          fontSize: 10,
                        ),
                      ),
                    ),
                  if (isCurrentPlayer && isImposterInRound)
                    const SizedBox(width: 4),
                  if (isCurrentPlayer && isImposterInRound)
                    const Text('🎭', style: TextStyle(fontSize: 16)),
                  if (canSelect && !isCurrentPlayer)
                    Container(
                      margin: const EdgeInsets.only(left: 6),
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.blue.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.blue),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.touch_app, size: 12, color: Colors.blue),
                          const SizedBox(width: 4),
                          Text(
                            'TAP',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: Colors.blue,
                              fontWeight: FontWeight.bold,
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (isSelected)
                    Container(
                      margin: const EdgeInsets.only(left: 6),
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.red.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.red),
                      ),
                      child: Text(
                        'SELECTED',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: Colors.red,
                          fontWeight: FontWeight.bold,
                          fontSize: 10,
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Word reveal dialog widget (inline version)
class _WordRevealDialog extends StatefulWidget {
  final bool isImposter;
  final String word;
  final int roundNumber;
  final VoidCallback onDismiss;

  const _WordRevealDialog({
    required this.isImposter,
    required this.word,
    required this.roundNumber,
    required this.onDismiss,
  });

  @override
  State<_WordRevealDialog> createState() => _WordRevealDialogState();
}

class _WordRevealDialogState extends State<_WordRevealDialog>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  int _countdown = 5;
  Timer? _timer;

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
    HapticFeedback.heavyImpact();

    _startCountdown();
  }

  void _startCountdown() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }

      setState(() {
        _countdown--;
      });

      if (_countdown <= 0) {
        timer.cancel();
        _dismiss();
      }
    });
  }

  void _dismiss() {
    _controller.reverse().then((_) {
      if (mounted) {
        widget.onDismiss();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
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
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: widget.isImposter
                      ? [Colors.red.withOpacity(0.9), Colors.deepOrange.withOpacity(0.9)]
                      : [Colors.indigo.withOpacity(0.9), Colors.purple.withOpacity(0.9)],
                ),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: (widget.isImposter ? Colors.red : Colors.indigo).withOpacity(0.5),
                    blurRadius: 30,
                    spreadRadius: 10,
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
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
                  Icon(
                    widget.isImposter ? Icons.warning_rounded : Icons.auto_awesome_rounded,
                    size: 80,
                    color: Colors.white,
                  ),
                  const SizedBox(height: 24),
                  Text(
                    widget.isImposter ? 'You are the' : 'Your word is',
                    style: theme.textTheme.titleLarge?.copyWith(color: Colors.white70),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.white.withOpacity(0.5), width: 2),
                    ),
                    child: Text(
                      widget.isImposter ? 'IMPOSTER' : widget.word,
                      style: theme.textTheme.displaySmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        letterSpacing: widget.isImposter ? 4 : 2,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    widget.isImposter
                        ? 'Blend in with the group.\nDon\'t let them discover you!'
                        : 'Discuss with others.\nFind the imposter!',
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: Colors.white.withOpacity(0.9),
                      fontStyle: FontStyle.italic,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 32),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.timer_rounded, color: Colors.white70, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        'Starting in $_countdown...',
                        style: theme.textTheme.bodyMedium?.copyWith(color: Colors.white70),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: _dismiss,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: Colors.white, width: 2),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: const Text('Got it!', style: TextStyle(fontWeight: FontWeight.bold)),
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
