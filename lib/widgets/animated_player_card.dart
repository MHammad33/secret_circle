import 'package:flutter/material.dart';
import '../models/player.dart';

/// Animated player card widget with bounce-in animation and ready state indicator
class AnimatedPlayerCard extends StatefulWidget {
  /// The player to display
  final Player player;
  
  /// Whether to show the bounce-in animation
  final bool showBounceAnimation;
  
  /// Callback when the ready state is toggled
  final VoidCallback? onReadyToggle;
  
  /// Whether this card allows interaction
  final bool isInteractive;

  const AnimatedPlayerCard({
    super.key,
    required this.player,
    this.showBounceAnimation = false,
    this.onReadyToggle,
    this.isInteractive = true,
  });

  @override
  State<AnimatedPlayerCard> createState() => _AnimatedPlayerCardState();
}

class _AnimatedPlayerCardState extends State<AnimatedPlayerCard>
    with TickerProviderStateMixin {
  late AnimationController _bounceController;
  late AnimationController _pulseController;
  late Animation<double> _bounceAnimation;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    
    // Bounce animation for when player joins
    _bounceController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    
    _bounceAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _bounceController,
      curve: Curves.elasticOut,
    ));

    // Pulse animation for ready state
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    
    _pulseAnimation = Tween<double>(
      begin: 1.0,
      end: 1.1,
    ).animate(CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    ));

    // Start bounce animation if requested
    if (widget.showBounceAnimation) {
      _bounceController.forward();
    } else {
      _bounceController.value = 1.0;
    }

    // Start pulse animation if player is ready
    if (widget.player.isReady) {
      _pulseController.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(AnimatedPlayerCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    
    // Handle ready state changes
    if (oldWidget.player.isReady != widget.player.isReady) {
      if (widget.player.isReady) {
        _pulseController.repeat(reverse: true);
      } else {
        _pulseController.reset();
      }
    }
  }

  @override
  void dispose() {
    _bounceController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return AnimatedBuilder(
      animation: Listenable.merge([_bounceAnimation, _pulseAnimation]),
      builder: (context, child) {
        // Cache the scale calculation
        final scale = _bounceAnimation.value * 
                     (widget.player.isReady ? _pulseAnimation.value : 1.0);
        return Transform.scale(
          scale: scale,
          child: GestureDetector(
            onTap: widget.isInteractive ? widget.onReadyToggle : null,
            child: Container(
              width: double.infinity,
              height: double.infinity,
              margin: const EdgeInsets.all(8.0),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: widget.player.isReady
                      ? [
                          colorScheme.primaryContainer,
                          colorScheme.secondaryContainer,
                        ]
                      : [
                          colorScheme.surface,
                          colorScheme.surfaceVariant,
                        ],
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: widget.player.isReady
                      ? colorScheme.primary
                      : colorScheme.outline,
                  width: widget.player.isReady ? 2 : 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: colorScheme.shadow.withOpacity(0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Player avatar with status indicator
                    Stack(
                      children: [
                        CircleAvatar(
                          radius: 30,
                          backgroundColor: colorScheme.primary,
                          backgroundImage: widget.player.avatarUrl.isNotEmpty
                              ? NetworkImage(widget.player.avatarUrl)
                              : null,
                          child: widget.player.avatarUrl.isEmpty
                              ? Text(
                                  widget.player.name.isNotEmpty
                                      ? widget.player.name[0].toUpperCase()
                                      : '?',
                                  style: theme.textTheme.titleLarge?.copyWith(
                                    color: colorScheme.onPrimary,
                                    fontWeight: FontWeight.bold,
                                  ),
                                )
                              : null,
                        ),
                        
                        // Host crown indicator
                        if (widget.player.isHost)
                          Positioned(
                            top: -5,
                            right: -5,
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: colorScheme.tertiary,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: colorScheme.surface,
                                  width: 2,
                                ),
                              ),
                              child: Icon(
                                Icons.star_rounded,
                                size: 16,
                                color: colorScheme.onTertiary,
                              ),
                            ),
                          ),
                        
                        // Status indicator
                        Positioned(
                          bottom: -2,
                          right: -2,
                          child: Container(
                            width: 16,
                            height: 16,
                            decoration: BoxDecoration(
                              color: _getStatusColor(widget.player.status, colorScheme),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: colorScheme.surface,
                                width: 2,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 12),
                    
                    // Player name
                    Text(
                      widget.player.name,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    
                    const SizedBox(height: 8),
                    
                    // Ready status indicator
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: widget.player.isReady
                            ? colorScheme.primary
                            : colorScheme.outline.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            widget.player.isReady
                                ? Icons.check_circle
                                : Icons.radio_button_unchecked,
                            size: 16,
                            color: widget.player.isReady
                                ? colorScheme.onPrimary
                                : colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            widget.player.isReady ? 'Ready' : 'Not Ready',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: widget.player.isReady
                                  ? colorScheme.onPrimary
                                  : colorScheme.onSurfaceVariant,
                              fontWeight: FontWeight.w500,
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
      },
    );
  }

  /// Gets the appropriate color for the player status
  Color _getStatusColor(PlayerStatus status, ColorScheme colorScheme) {
    switch (status) {
      case PlayerStatus.online:
        return Colors.green;
      case PlayerStatus.away:
        return Colors.orange;
      case PlayerStatus.offline:
        return Colors.grey;
      case PlayerStatus.inGame:
        return colorScheme.tertiary;
    }
  }
}
