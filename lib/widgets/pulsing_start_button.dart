import 'package:flutter/material.dart';

/// Animated start game button with pulsing glow effect
class PulsingStartButton extends StatefulWidget {
  /// Whether the button is enabled
  final bool isEnabled;
  
  /// Callback when the button is pressed
  final VoidCallback? onPressed;
  
  /// Button text
  final String text;
  
  /// Button width (null for full width)
  final double? width;

  const PulsingStartButton({
    super.key,
    required this.isEnabled,
    required this.onPressed,
    this.text = 'Start Game',
    this.width,
  });

  @override
  State<PulsingStartButton> createState() => _PulsingStartButtonState();
}

class _PulsingStartButtonState extends State<PulsingStartButton>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _glowController;
  late Animation<double> _pulseAnimation;
  late Animation<double> _glowAnimation;

  @override
  void initState() {
    super.initState();
    
    // Pulse animation for the button scale
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    
    _pulseAnimation = Tween<double>(
      begin: 1.0,
      end: 1.05,
    ).animate(CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    ));

    // Glow animation for the shadow effect
    _glowController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );
    
    _glowAnimation = Tween<double>(
      begin: 0.3,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _glowController,
      curve: Curves.easeInOut,
    ));

    // Start animations if button is enabled
    if (widget.isEnabled) {
      _startAnimations();
    }
  }

  @override
  void didUpdateWidget(PulsingStartButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    
    // Handle enabled state changes
    if (oldWidget.isEnabled != widget.isEnabled) {
      if (widget.isEnabled) {
        _startAnimations();
      } else {
        _stopAnimations();
      }
    }
  }

  void _startAnimations() {
    _pulseController.repeat(reverse: true);
    _glowController.repeat(reverse: true);
  }

  void _stopAnimations() {
    _pulseController.reset();
    _glowController.reset();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _glowController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final screenWidth = MediaQuery.of(context).size.width;

    return AnimatedBuilder(
      animation: Listenable.merge([_pulseAnimation, _glowAnimation]),
      builder: (context, child) {
        return Transform.scale(
          scale: widget.isEnabled ? _pulseAnimation.value : 1.0,
          child: Container(
            width: widget.width ?? screenWidth * 0.8,
            height: 60,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(30),
              gradient: widget.isEnabled
                  ? LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        colorScheme.primary,
                        colorScheme.secondary,
                        colorScheme.tertiary,
                      ],
                    )
                  : LinearGradient(
                      colors: [
                        colorScheme.outline.withOpacity(0.3),
                        colorScheme.outline.withOpacity(0.3),
                      ],
                    ),
              boxShadow: widget.isEnabled
                  ? [
                      BoxShadow(
                        color: colorScheme.primary.withOpacity(
                          0.3 + (_glowAnimation.value * 0.4),
                        ),
                        blurRadius: 20 + (_glowAnimation.value * 10),
                        spreadRadius: 2 + (_glowAnimation.value * 3),
                        offset: const Offset(0, 4),
                      ),
                      BoxShadow(
                        color: colorScheme.secondary.withOpacity(
                          0.2 + (_glowAnimation.value * 0.3),
                        ),
                        blurRadius: 15 + (_glowAnimation.value * 8),
                        spreadRadius: 1 + (_glowAnimation.value * 2),
                        offset: const Offset(0, 2),
                      ),
                    ]
                  : [
                      BoxShadow(
                        color: colorScheme.shadow.withOpacity(0.1),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: widget.isEnabled ? widget.onPressed : null,
                borderRadius: BorderRadius.circular(30),
                splashColor: colorScheme.onPrimary.withOpacity(0.2),
                highlightColor: colorScheme.onPrimary.withOpacity(0.1),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Center(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Play icon
                        Icon(
                          Icons.play_arrow_rounded,
                          size: 28,
                          color: widget.isEnabled
                              ? colorScheme.onPrimary
                              : colorScheme.onSurfaceVariant,
                        ),
                        
                        const SizedBox(width: 8),
                        
                        // Button text
                        Text(
                          widget.text,
                          style: theme.textTheme.titleLarge?.copyWith(
                            color: widget.isEnabled
                                ? colorScheme.onPrimary
                                : colorScheme.onSurfaceVariant,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Smaller variant of the pulsing button for secondary actions
class PulsingSecondaryButton extends StatefulWidget {
  /// Whether the button is enabled
  final bool isEnabled;
  
  /// Callback when the button is pressed
  final VoidCallback? onPressed;
  
  /// Button text
  final String text;
  
  /// Button icon
  final IconData? icon;

  const PulsingSecondaryButton({
    super.key,
    required this.isEnabled,
    required this.onPressed,
    required this.text,
    this.icon,
  });

  @override
  State<PulsingSecondaryButton> createState() => _PulsingSecondaryButtonState();
}

class _PulsingSecondaryButtonState extends State<PulsingSecondaryButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );
    
    _animation = Tween<double>(
      begin: 1.0,
      end: 1.03,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    ));

    if (widget.isEnabled) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(PulsingSecondaryButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    
    if (oldWidget.isEnabled != widget.isEnabled) {
      if (widget.isEnabled) {
        _controller.repeat(reverse: true);
      } else {
        _controller.reset();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Transform.scale(
          scale: widget.isEnabled ? _animation.value : 1.0,
          child: Container(
            height: 48,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: widget.isEnabled
                    ? colorScheme.primary
                    : colorScheme.outline,
                width: 2,
              ),
              color: widget.isEnabled
                  ? colorScheme.primaryContainer.withOpacity(0.3)
                  : Colors.transparent,
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: widget.isEnabled ? widget.onPressed : null,
                borderRadius: BorderRadius.circular(24),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (widget.icon != null) ...[
                        Icon(
                          widget.icon,
                          size: 20,
                          color: widget.isEnabled
                              ? colorScheme.primary
                              : colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 8),
                      ],
                      Text(
                        widget.text,
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: widget.isEnabled
                              ? colorScheme.primary
                              : colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
