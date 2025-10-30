import 'package:flutter/material.dart';
import '../models/lobby.dart';
import '../models/player.dart';
import '../widgets/lobby_info_card.dart';
import '../widgets/animated_player_card.dart';
import '../widgets/pulsing_start_button.dart';
import 'enhanced_game_screen.dart';
import 'word_submission_screen.dart';

/// Main lobby dashboard screen with player grid and game controls
class LobbyScreen extends StatefulWidget {
  /// The current lobby data
  final Lobby lobby;
  
  /// Current user's player ID
  final String currentPlayerId;

  const LobbyScreen({
    super.key,
    required this.lobby,
    required this.currentPlayerId,
  });

  @override
  State<LobbyScreen> createState() => _LobbyScreenState();
}

class _LobbyScreenState extends State<LobbyScreen>
    with TickerProviderStateMixin {
  late Lobby _currentLobby;
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;
  bool _isAutoStarting = false;
  bool _isSimulationRunning = false;

  @override
  void initState() {
    super.initState();
    _currentLobby = widget.lobby;
    
    // Fade animation for screen transitions
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeInOut,
    ));

    _fadeController.forward();
    
    // Start player simulation if we're the host and lobby isn't full
    if (_getCurrentPlayer()?.isHost == true && _currentLobby.players.length < _currentLobby.maxPlayers) {
      _startPlayerSimulation();
    }
  }

  @override
  void dispose() {
    _stopSimulation();
    _fadeController.dispose();
    super.dispose();
  }

  /// Toggles the current player's ready state
  void _togglePlayerReady() {
    setState(() {
      _currentLobby = _currentLobby.updatePlayerReady(
        widget.currentPlayerId,
        !_getCurrentPlayer()!.isReady,
      );
    });
    
    // Check if all players are ready and start auto-countdown
    _checkAutoStart();
  }

  /// Check if game should auto-start
  void _checkAutoStart() {
    if (_currentLobby.canStartGame && 
        _currentLobby.allPlayersReady && 
        !_isAutoStarting &&
        _getCurrentPlayer()?.isHost == true) {
      _startAutoStartCountdown();
    }
  }

  /// Start auto-start countdown
  void _startAutoStartCountdown() {
    setState(() => _isAutoStarting = true);
    
    // Show countdown dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => _buildAutoStartDialog(),
    );
    
    // Auto start after 5 seconds
    Future.delayed(const Duration(seconds: 5), () {
      if (mounted && _isAutoStarting) {
        Navigator.of(context).pop(); // Close dialog
        _startGame();
      }
    });
  }

  /// Build auto-start countdown dialog
  Widget _buildAutoStartDialog() {
    return AlertDialog(
      title: const Text('🎮 All Players Ready!'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('Game will start automatically in 5 seconds...'),
          const SizedBox(height: 20),
          LinearProgressIndicator(
            backgroundColor: Theme.of(context).colorScheme.surfaceVariant,
            valueColor: AlwaysStoppedAnimation<Color>(
              Theme.of(context).colorScheme.primary,
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () {
            setState(() => _isAutoStarting = false);
            Navigator.of(context).pop();
          },
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            Navigator.of(context).pop();
            _startGame();
          },
          child: const Text('Start Now!'),
        ),
      ],
    );
  }

  /// Start simulating players joining and getting ready
  void _startPlayerSimulation() {
    if (_isSimulationRunning) return;
    _isSimulationRunning = true;
    
    _simulatePlayersJoining();
  }

  /// Simulate players joining the lobby over time
  Future<void> _simulatePlayersJoining() async {
    final playerNames = [
      'Alex', 'Jordan', 'Sam', 'Taylor', 'Casey', 'Riley', 'Morgan', 'Avery'
    ];
    
    int playerIndex = 0;
    
    while (_currentLobby.players.length < _currentLobby.maxPlayers && 
           _isSimulationRunning && 
           mounted) {
      
      // Wait 2-5 seconds before next player joins
      await Future.delayed(Duration(seconds: 2 + (playerIndex % 3)));
      
      if (!mounted || !_isSimulationRunning) break;
      
      // Add a new player
      final newPlayer = Player(
        id: 'sim_player_$playerIndex',
        name: playerNames[playerIndex % playerNames.length],
        avatarUrl: '',
        isHost: false,
        status: PlayerStatus.online,
        isReady: false,
      );
      
      setState(() {
        _currentLobby = _currentLobby.addPlayer(newPlayer);
      });
      
      // Show join notification
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${newPlayer.name} joined the lobby!'),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 2),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
      
      // Wait a bit, then make them ready
      await Future.delayed(Duration(seconds: 1 + (playerIndex % 2)));
      
      if (!mounted || !_isSimulationRunning) break;
      
      setState(() {
        _currentLobby = _currentLobby.updatePlayerReady(newPlayer.id, true);
      });
      
      playerIndex++;
      
      // Check if we should auto-start after this player gets ready
      _checkAutoStart();
    }
  }

  /// Stop the player simulation
  void _stopSimulation() {
    _isSimulationRunning = false;
  }

  /// Simulate all current AI players getting ready
  void _simulateAllReady() {
    setState(() {
      final updatedPlayers = _currentLobby.players.map((player) {
        // Don't change the current player's ready state
        if (player.id == widget.currentPlayerId) return player;
        // Make all other players ready
        return player.copyWith(isReady: true);
      }).toList();
      
      _currentLobby = _currentLobby.copyWith(players: updatedPlayers);
    });
    
    // Show notification
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('All players are now ready!'),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
    
    _checkAutoStart();
  }

  /// Gets the current player from the lobby
  Player? _getCurrentPlayer() {
    try {
      return _currentLobby.players.firstWhere(
        (player) => player.id == widget.currentPlayerId,
      );
    } catch (e) {
      return null;
    }
  }

  /// Handles starting the game
  void _startGame() {
    if (_currentLobby.canStartGame) {
      setState(() => _isAutoStarting = false);
      
      // Navigate to word submission screen first
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => WordSubmissionScreen(
            lobby: _currentLobby,
            currentPlayerId: widget.currentPlayerId,
            onAllWordsSubmitted: (updatedLobby) {
              // Navigate to game with updated lobby
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(
                  builder: (context) => EnhancedGameScreen(
                    lobby: updatedLobby,
                    currentPlayerId: widget.currentPlayerId,
                  ),
                ),
              );
            },
          ),
        ),
      );
    }
  }

  /// Handles leaving the lobby
  void _leaveLobby() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Leave Lobby'),
        content: const Text('Are you sure you want to leave this lobby?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop(); // Close dialog
              Navigator.of(context).pop(); // Go back to home
            },
            child: Text(
              'Leave',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  /// Shows lobby settings (host only)
  void _showLobbySettings() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        maxChildSize: 0.9,
        minChildSize: 0.3,
        expand: false,
        builder: (context, scrollController) => _buildLobbySettingsSheet(scrollController),
      ),
    );
  }

  /// Shares the lobby invite code
  void _shareLobby() {
    // TODO: Implement actual sharing functionality
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Lobby code: ${_currentLobby.inviteCode}'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        action: SnackBarAction(
          label: 'Copy',
          textColor: Colors.white,
          onPressed: () {
            // Copy to clipboard logic is already in LobbyInfoCard
          },
        ),
      ),
    );
  }

  /// Builds the lobby settings bottom sheet
  Widget _buildLobbySettingsSheet(ScrollController scrollController) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Handle bar
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: colorScheme.outline,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          
          const SizedBox(height: 20),
          
          Text(
            'Lobby Settings',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          
          const SizedBox(height: 24),
          
          // Settings options
          ListTile(
            leading: Icon(Icons.people_rounded, color: colorScheme.primary),
            title: const Text('Max Players'),
            subtitle: Text('${_currentLobby.maxPlayers} players'),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () {
              // TODO: Implement max players setting
            },
          ),
          
          ListTile(
            leading: Icon(Icons.timer_rounded, color: colorScheme.primary),
            title: const Text('Game Timer'),
            subtitle: const Text('10 minutes per round'),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () {
              // TODO: Implement timer setting
            },
          ),
          
          ListTile(
            leading: Icon(Icons.security_rounded, color: colorScheme.primary),
            title: const Text('Privacy'),
            subtitle: const Text('Friends only'),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () {
              // TODO: Implement privacy setting
            },
          ),
          
          const SizedBox(height: 20),
          
          // Close button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Close'),
            ),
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
    final currentPlayer = _getCurrentPlayer();
    final isHost = currentPlayer?.isHost ?? false;

    return FadeTransition(
      opacity: _fadeAnimation,
      child: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              colorScheme.background,
              colorScheme.primary.withOpacity(0.05),
              colorScheme.secondary.withOpacity(0.03),
            ],
            stops: const [0.0, 0.7, 1.0],
          ),
        ),
        child: Scaffold(
          backgroundColor: Colors.transparent,
        
          // App bar with game title and profile avatar
          appBar: AppBar(
          backgroundColor: colorScheme.surface,
          elevation: 0,
          leading: IconButton(
            onPressed: () => Navigator.of(context).pop(),
            icon: Icon(
              Icons.arrow_back_rounded,
              color: colorScheme.onSurface,
            ),
            tooltip: 'Back to Home',
          ),
          title: Row(
            children: [
              // Game logo/icon
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [colorScheme.primary, colorScheme.secondary],
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.security_rounded,
                  color: colorScheme.onPrimary,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'Secret Circle',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: colorScheme.onSurface,
                ),
              ),
            ],
          ),
          actions: [
            // Lobby settings (only for host)
            if (isHost)
              IconButton(
                onPressed: _showLobbySettings,
                icon: Icon(
                  Icons.settings_rounded,
                  color: colorScheme.onSurfaceVariant,
                ),
                tooltip: 'Lobby Settings',
              ),
            
            // Leave lobby option
            PopupMenuButton<String>(
              icon: Icon(
                Icons.more_vert_rounded,
                color: colorScheme.onSurfaceVariant,
              ),
              onSelected: (value) {
                switch (value) {
                  case 'leave':
                    _leaveLobby();
                    break;
                  case 'invite':
                    _shareLobby();
                    break;
                }
              },
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: 'invite',
                  child: Row(
                    children: [
                      Icon(Icons.share_rounded, size: 20, color: colorScheme.primary),
                      const SizedBox(width: 12),
                      const Text('Share Lobby'),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'leave',
                  child: Row(
                    children: [
                      Icon(Icons.exit_to_app_rounded, size: 20, color: Colors.red),
                      const SizedBox(width: 12),
                      const Text('Leave Lobby'),
                    ],
                  ),
                ),
              ],
            ),
            
            const SizedBox(width: 8),
          ],
        ),

        body: SafeArea(
          child: Column(
            children: [
              // Lobby info section
              LobbyInfoCard(lobby: _currentLobby),
              
              // Players grid section
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 8),
                      
                      // Section header
                      Text(
                        'Players',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: colorScheme.onBackground,
                        ),
                      ),
                      
                      const SizedBox(height: 16),
                      
                      // Players grid
                      Expanded(
                        child: _buildPlayersGrid(screenSize),
                      ),
                    ],
                  ),
                ),
              ),
              
              // Bottom action buttons
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: colorScheme.surface,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(20),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: colorScheme.shadow.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, -4),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                  // Ready toggle and simulation buttons
                  if (currentPlayer != null)
                    Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: PulsingSecondaryButton(
                                isEnabled: true,
                                onPressed: _togglePlayerReady,
                                text: currentPlayer.isReady ? 'Not Ready' : 'Ready Up',
                                icon: currentPlayer.isReady 
                                    ? Icons.cancel_rounded 
                                    : Icons.check_circle_rounded,
                              ),
                            ),
                          ],
                        ),
                        
                        // Simulation controls (only for host)
                        if (isHost) ...[
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: _simulateAllReady,
                                  icon: Icon(Icons.flash_on_rounded, size: 18),
                                  label: Text('All Ready'),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: colorScheme.tertiary,
                                    side: BorderSide(color: colorScheme.tertiary),
                                    padding: const EdgeInsets.symmetric(vertical: 8),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: _isSimulationRunning ? _stopSimulation : _startPlayerSimulation,
                                  icon: Icon(
                                    _isSimulationRunning ? Icons.stop_rounded : Icons.person_add_rounded, 
                                    size: 18
                                  ),
                                  label: Text(_isSimulationRunning ? 'Stop' : 'Add Players'),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: _isSimulationRunning ? Colors.red : colorScheme.secondary,
                                    side: BorderSide(color: _isSimulationRunning ? Colors.red : colorScheme.secondary),
                                    padding: const EdgeInsets.symmetric(vertical: 8),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                    
                    const SizedBox(height: 16),
                    
                    // Start game button (only for host)
                    if (isHost)
                      PulsingStartButton(
                        isEnabled: _currentLobby.canStartGame && _currentLobby.allPlayersReady,
                        onPressed: _startGame,
                        text: 'Start Game',
                      )
                    else
                      // Waiting message for non-hosts
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        decoration: BoxDecoration(
                          color: colorScheme.surfaceVariant.withOpacity(0.5),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          _currentLobby.allPlayersReady
                              ? 'Waiting for host to start...'
                              : 'Waiting for all players to be ready...',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

  /// Builds the responsive players grid
  Widget _buildPlayersGrid(Size screenSize) {
    // Determine grid layout based on screen size
    int crossAxisCount;
    double childAspectRatio;
    
    if (screenSize.width > 600) {
      // Tablet/desktop layout
      crossAxisCount = 3;
      childAspectRatio = 0.8;
    } else {
      // Mobile layout
      crossAxisCount = 2;
      childAspectRatio = 0.75;
    }

    // Create player cards including empty slots
    final List<Widget> playerCards = [];
    
    // Add existing players
    for (int i = 0; i < _currentLobby.players.length; i++) {
      final player = _currentLobby.players[i];
      final isCurrentPlayer = player.id == widget.currentPlayerId;
      
      playerCards.add(
        AnimatedPlayerCard(
          key: ValueKey(player.id),
          player: player,
          showBounceAnimation: false, // Set to true for new joins
          onReadyToggle: isCurrentPlayer ? _togglePlayerReady : null,
          isInteractive: isCurrentPlayer,
        ),
      );
    }
    
    // Add empty slots
    for (int i = _currentLobby.players.length; i < _currentLobby.maxPlayers; i++) {
      playerCards.add(
        _buildEmptyPlayerSlot(i),
      );
    }

    return GridView.builder(
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        childAspectRatio: childAspectRatio,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemCount: playerCards.length,
      itemBuilder: (context, index) {
        return playerCards[index];
      },
    );
  }

  /// Builds an empty player slot
  Widget _buildEmptyPlayerSlot(int index) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      width: double.infinity,
      height: double.infinity,
      margin: const EdgeInsets.all(8.0),
      decoration: BoxDecoration(
        color: colorScheme.surfaceVariant.withOpacity(0.3),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: colorScheme.outline.withOpacity(0.3),
          style: BorderStyle.solid,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.max,
        children: [
          Icon(
            Icons.person_add_rounded,
            size: 40,
            color: colorScheme.onSurfaceVariant.withOpacity(0.5),
          ),
          const SizedBox(height: 8),
          Text(
            'Waiting...',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant.withOpacity(0.7),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
