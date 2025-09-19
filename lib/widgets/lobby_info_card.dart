import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/lobby.dart';

/// Information card displaying lobby details like invite code and player count
class LobbyInfoCard extends StatefulWidget {
  /// The lobby to display information for
  final Lobby lobby;
  
  /// Callback when the invite code is copied
  final VoidCallback? onInviteCodeCopied;

  const LobbyInfoCard({
    super.key,
    required this.lobby,
    this.onInviteCodeCopied,
  });

  @override
  State<LobbyInfoCard> createState() => _LobbyInfoCardState();
}

class _LobbyInfoCardState extends State<LobbyInfoCard>
    with TickerProviderStateMixin {
  late AnimationController _countController;
  late Animation<int> _countAnimation;
  int _previousCount = 0;

  @override
  void initState() {
    super.initState();
    
    _countController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    
    _previousCount = widget.lobby.currentPlayerCount;
    _countAnimation = IntTween(
      begin: _previousCount,
      end: widget.lobby.currentPlayerCount,
    ).animate(CurvedAnimation(
      parent: _countController,
      curve: Curves.easeOutBack,
    ));
  }

  @override
  void didUpdateWidget(LobbyInfoCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    
    // Animate player count changes
    if (oldWidget.lobby.currentPlayerCount != widget.lobby.currentPlayerCount) {
      _previousCount = oldWidget.lobby.currentPlayerCount;
      _countAnimation = IntTween(
        begin: _previousCount,
        end: widget.lobby.currentPlayerCount,
      ).animate(CurvedAnimation(
        parent: _countController,
        curve: Curves.easeOutBack,
      ));
      
      _countController.reset();
      _countController.forward();
    }
  }

  @override
  void dispose() {
    _countController.dispose();
    super.dispose();
  }

  /// Copies the invite code to clipboard
  Future<void> _copyInviteCode() async {
    await Clipboard.setData(ClipboardData(text: widget.lobby.inviteCode));
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Invite code copied to clipboard!'),
          backgroundColor: Theme.of(context).colorScheme.primary,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          duration: const Duration(seconds: 2),
        ),
      );
      
      widget.onInviteCodeCopied?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            colorScheme.primary.withOpacity(0.1),
            colorScheme.secondary.withOpacity(0.1),
            colorScheme.tertiary.withOpacity(0.05),
          ],
          stops: const [0.0, 0.6, 1.0],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: colorScheme.primary.withOpacity(0.2),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: colorScheme.primary.withOpacity(0.15),
            blurRadius: 20,
            spreadRadius: 2,
            offset: const Offset(0, 8),
          ),
          BoxShadow(
            color: colorScheme.secondary.withOpacity(0.1),
            blurRadius: 15,
            spreadRadius: 1,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Lobby name and status
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.lobby.name,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: _getStatusColor(widget.lobby.status, colorScheme),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          widget.lobby.status.displayName,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 20),
            
            // Main info row
            Row(
              children: [
                // Invite code section
                Expanded(
                  flex: 2,
                  child: GestureDetector(
                    onTap: _copyInviteCode,
                    child: Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            colorScheme.surface,
                            colorScheme.surface.withOpacity(0.8),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: colorScheme.primary.withOpacity(0.3),
                          width: 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: colorScheme.primary.withOpacity(0.1),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.share_rounded,
                                size: 18,
                                color: colorScheme.primary,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Invite Code',
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  widget.lobby.inviteCode,
                                  style: theme.textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 2,
                                    color: colorScheme.primary,
                                  ),
                                ),
                              ),
                              Icon(
                                Icons.copy_rounded,
                                size: 18,
                                color: colorScheme.primary,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                
                const SizedBox(width: 16),
                
                // Player count section
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          colorScheme.secondaryContainer.withOpacity(0.3),
                          colorScheme.surface,
                        ],
                      ),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: colorScheme.secondary.withOpacity(0.3),
                        width: 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: colorScheme.secondary.withOpacity(0.1),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.people_rounded,
                              size: 18,
                              color: colorScheme.secondary,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Players',
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        AnimatedBuilder(
                          animation: _countAnimation,
                          builder: (context, child) {
                            return RichText(
                              text: TextSpan(
                                children: [
                                  TextSpan(
                                    text: '${_countAnimation.value}',
                                    style: theme.textTheme.headlineMedium?.copyWith(
                                      fontWeight: FontWeight.w700,
                                      color: colorScheme.secondary,
                                    ),
                                  ),
                                  TextSpan(
                                    text: '/${widget.lobby.maxPlayers}',
                                    style: theme.textTheme.titleMedium?.copyWith(
                                      color: colorScheme.onSurfaceVariant,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            
            // Ready players indicator
            if (widget.lobby.players.isNotEmpty) ...[
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: colorScheme.tertiaryContainer.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.check_circle_outline_rounded,
                      size: 18,
                      color: colorScheme.tertiary,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${widget.lobby.readyPlayerCount} of ${widget.lobby.currentPlayerCount} players ready',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onTertiaryContainer,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// Gets the appropriate color for the lobby status
  Color _getStatusColor(LobbyStatus status, ColorScheme colorScheme) {
    switch (status) {
      case LobbyStatus.waiting:
        return Colors.orange;
      case LobbyStatus.ready:
        return Colors.green;
      case LobbyStatus.starting:
        return colorScheme.tertiary;
      case LobbyStatus.inProgress:
        return colorScheme.primary;
      case LobbyStatus.finished:
        return Colors.grey;
      case LobbyStatus.closed:
        return Colors.red;
    }
  }
}
