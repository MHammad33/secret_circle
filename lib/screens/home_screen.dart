import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../models/lobby.dart';
import '../models/player.dart';
import 'lobby_screen.dart';

/// Main home/dashboard screen - the real entry point after login
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;
  
  final List<Lobby> _availableLobbies = [];
  bool _isCreatingLobby = false;

  @override
  void initState() {
    super.initState();
    
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 600),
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
    _loadAvailableLobbies();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  /// Load available lobbies (dummy implementation)
  Future<void> _loadAvailableLobbies() async {
    // Simulate loading delay
    await Future.delayed(const Duration(seconds: 1));
    
    if (mounted) {
      setState(() {
        // Add some dummy lobbies for demonstration
        _availableLobbies.addAll([
          Lobby(
            id: 'lobby_public_1',
            inviteCode: 'PUB123',
            name: 'Quick Game',
            maxPlayers: 6,
            minPlayers: 4,
            players: [
              const Player(id: 'p1', name: 'Zaryab', avatarUrl: '', isHost: true, status: PlayerStatus.online, isReady: true),
              const Player(id: 'p2', name: 'Qasim', avatarUrl: '', status: PlayerStatus.online, isReady: true),
              const Player(id: 'p3', name: 'Zeeshan', avatarUrl: '', status: PlayerStatus.online, isReady: false),
            ],
            status: LobbyStatus.waiting,
            createdAt: DateTime.now().subtract(const Duration(minutes: 2)),
          ),
          Lobby(
            id: 'lobby_public_2',
            inviteCode: 'FUN456',
            name: 'Mystery Masters',
            maxPlayers: 6,
            minPlayers: 4,
            players: [
              const Player(id: 'p4', name: 'Charlie', avatarUrl: '', isHost: true, status: PlayerStatus.online, isReady: true),
              const Player(id: 'p5', name: 'Diana', avatarUrl: '', status: PlayerStatus.online, isReady: true),
              const Player(id: 'p6', name: 'Eve', avatarUrl: '', status: PlayerStatus.online, isReady: true),
              const Player(id: 'p7', name: 'Frank', avatarUrl: '', status: PlayerStatus.online, isReady: true),
            ],
            status: LobbyStatus.ready,
            createdAt: DateTime.now().subtract(const Duration(minutes: 5)),
          ),
        ]);
      });
    }
  }

  /// Creates a new lobby
  Future<void> _createLobby() async {
    setState(() => _isCreatingLobby = true);
    
    // Simulate lobby creation
    await Future.delayed(const Duration(seconds: 2));
    
    if (mounted) {
      setState(() => _isCreatingLobby = false);
      
      final authService = AuthService();
      final newLobby = Lobby(
        id: 'lobby_${DateTime.now().millisecondsSinceEpoch}',
        inviteCode: _generateInviteCode(),
        name: "${authService.currentUserName ?? 'Player'}'s Game",
        maxPlayers: 6,
        minPlayers: 4,
        players: [
          Player(
            id: authService.currentUserId ?? 'user_001',
            name: authService.currentUserName ?? 'You',
            avatarUrl: '',
            isHost: true,
            status: PlayerStatus.online,
            isReady: false,
          ),
          // Add some AI players for testing
          const Player(
            id: 'ai_1',
            name: 'AI Alice',
            avatarUrl: '',
            isHost: false,
            status: PlayerStatus.online,
            isReady: false,
          ),
          const Player(
            id: 'ai_2',
            name: 'AI Bob',
            avatarUrl: '',
            isHost: false,
            status: PlayerStatus.online,
            isReady: false,
          ),
          const Player(
            id: 'ai_3',
            name: 'AI Carol',
            avatarUrl: '',
            isHost: false,
            status: PlayerStatus.online,
            isReady: false,
          ),
        ],
        status: LobbyStatus.waiting,
        createdAt: DateTime.now(),
      );
      
      // Navigate to the new lobby
      _joinLobby(newLobby);
    }
  }

  /// Joins an existing lobby
  void _joinLobby(Lobby lobby) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => LobbyScreen(
          lobby: lobby,
          currentPlayerId: AuthService().currentUserId ?? 'user_001',
        ),
      ),
    );
  }

  /// Shows join lobby dialog
  void _showJoinLobbyDialog() {
    final codeController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Join Lobby'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Enter the lobby invite code:'),
            const SizedBox(height: 16),
            TextField(
              controller: codeController,
              decoration: const InputDecoration(
                labelText: 'Invite Code',
                hintText: 'e.g. ABC123',
                border: OutlineInputBorder(),
              ),
              textCapitalization: TextCapitalization.characters,
              maxLength: 6,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              _joinLobbyWithCode(codeController.text.trim());
            },
            child: const Text('Join'),
          ),
        ],
      ),
    );
  }

  /// Joins lobby with invite code
  void _joinLobbyWithCode(String code) {
    if (code.isEmpty) return;
    
    // Find lobby with matching code (dummy implementation)
    final lobby = _availableLobbies.firstWhere(
      (l) => l.inviteCode.toUpperCase() == code.toUpperCase(),
      orElse: () => _createDummyLobby(code),
    );
    
    _joinLobby(lobby);
  }

  /// Creates a dummy lobby for invalid codes (for demo purposes)
  Lobby _createDummyLobby(String code) {
    final authService = AuthService();
    return Lobby(
      id: 'lobby_$code',
      inviteCode: code.toUpperCase(),
      name: 'Found Game',
      maxPlayers: 6,
      minPlayers: 4,
      players: [
        Player(
          id: authService.currentUserId ?? 'user_001',
          name: authService.currentUserName ?? 'You',
          avatarUrl: '',
          isHost: false,
          status: PlayerStatus.online,
        ),
        const Player(id: 'host', name: 'Game Host', avatarUrl: '', isHost: true, status: PlayerStatus.online),
      ],
      status: LobbyStatus.waiting,
      createdAt: DateTime.now(),
    );
  }

  /// Generates a random invite code
  String _generateInviteCode() {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    return String.fromCharCodes(
      Iterable.generate(6, (_) => chars.codeUnitAt((chars.length * (DateTime.now().millisecondsSinceEpoch % 1000) / 1000).floor() % chars.length))
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final authService = AuthService();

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
              colorScheme.primary.withOpacity(0.03),
              colorScheme.secondary.withOpacity(0.02),
            ],
          ),
        ),
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            title: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [colorScheme.primary, colorScheme.secondary],
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.security_rounded,
                    color: colorScheme.onPrimary,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  'Secret Circle',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: colorScheme.onBackground,
                  ),
                ),
              ],
            ),
            actions: [
              // User profile
              CircleAvatar(
                radius: 18,
                backgroundColor: colorScheme.primary,
                child: Text(
                  (authService.currentUserName?.isNotEmpty == true) 
                      ? authService.currentUserName![0].toUpperCase()
                      : 'U',
                  style: TextStyle(
                    color: colorScheme.onPrimary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 16),
            ],
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Welcome section
                  _buildWelcomeSection(theme, colorScheme, authService),
                  
                  const SizedBox(height: 32),
                  
                  // Quick actions
                  _buildQuickActions(theme, colorScheme),
                  
                  const SizedBox(height: 32),
                  
                  // Available lobbies
                  _buildAvailableLobbies(theme, colorScheme),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Builds the welcome section
  Widget _buildWelcomeSection(ThemeData theme, ColorScheme colorScheme, AuthService authService) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            colorScheme.primaryContainer.withOpacity(0.3),
            colorScheme.secondaryContainer.withOpacity(0.2),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: colorScheme.primary.withOpacity(0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Welcome back, ${authService.currentUserName ?? 'Player'}!',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: colorScheme.onBackground,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Ready to uncover some secrets?',
            style: theme.textTheme.bodyLarge?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  /// Builds the quick actions section
  Widget _buildQuickActions(ThemeData theme, ColorScheme colorScheme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Actions',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
            color: colorScheme.onBackground,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            // Create lobby button
            Expanded(
              child: Container(
                height: 120,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      colorScheme.primary,
                      colorScheme.secondary,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: colorScheme.primary.withOpacity(0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: _isCreatingLobby ? null : _createLobby,
                    borderRadius: BorderRadius.circular(16),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (_isCreatingLobby)
                            SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                color: colorScheme.onPrimary,
                                strokeWidth: 2,
                              ),
                            )
                          else
                            Icon(
                              Icons.add_circle_rounded,
                              size: 32,
                              color: colorScheme.onPrimary,
                            ),
                          const SizedBox(height: 8),
                          Text(
                            _isCreatingLobby ? 'Creating...' : 'Create Lobby',
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: colorScheme.onPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            
            const SizedBox(width: 16),
            
            // Join lobby button
            Expanded(
              child: Container(
                height: 120,
                decoration: BoxDecoration(
                  color: colorScheme.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: colorScheme.outline.withOpacity(0.3),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: colorScheme.shadow.withOpacity(0.1),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: _showJoinLobbyDialog,
                    borderRadius: BorderRadius.circular(16),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.login_rounded,
                            size: 32,
                            color: colorScheme.primary,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Join Lobby',
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: colorScheme.onSurface,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// Builds the available lobbies section
  Widget _buildAvailableLobbies(ThemeData theme, ColorScheme colorScheme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Available Lobbies',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
                color: colorScheme.onBackground,
              ),
            ),
            TextButton.icon(
              onPressed: _loadAvailableLobbies,
              icon: Icon(Icons.refresh_rounded, size: 18),
              label: Text('Refresh'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (_availableLobbies.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: colorScheme.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: colorScheme.outline.withOpacity(0.2),
              ),
            ),
            child: Column(
              children: [
                Icon(
                  Icons.search_rounded,
                  size: 48,
                  color: colorScheme.onSurfaceVariant.withOpacity(0.5),
                ),
                const SizedBox(height: 16),
                Text(
                  'No lobbies available',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Create your own or refresh to find games',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant.withOpacity(0.7),
                  ),
                ),
              ],
            ),
          )
        else
          ...(_availableLobbies.map((lobby) => _buildLobbyCard(lobby, theme, colorScheme))),
      ],
    );
  }

  /// Builds a lobby card
  Widget _buildLobbyCard(Lobby lobby, ThemeData theme, ColorScheme colorScheme) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: colorScheme.outline.withOpacity(0.2),
        ),
        boxShadow: [
          BoxShadow(
            color: colorScheme.shadow.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _joinLobby(lobby),
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // Lobby info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        lobby.name,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${lobby.currentPlayerCount}/${lobby.maxPlayers} players',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                
                // Status and join button
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.green.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'Open',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: Colors.green,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 16,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

}
