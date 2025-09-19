import 'package:flutter/material.dart';
import '../services/auth_service.dart';

/// Profile screen for user settings and information
class ProfileScreen extends StatefulWidget {
  /// Current user ID
  final String currentUserId;
  
  /// Current user name
  final String currentUserName;

  const ProfileScreen({
    super.key,
    required this.currentUserId,
    required this.currentUserName,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  bool _isDarkMode = false;

  @override
  void initState() {
    super.initState();
    
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));

    _animationController.forward();
    
    // Initialize dark mode state - will be updated in didChangeDependencies
    _isDarkMode = false;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Now it's safe to access Theme.of(context)
    _isDarkMode = Theme.of(context).brightness == Brightness.dark;
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  /// Toggles between light and dark theme
  void _toggleTheme() {
    setState(() {
      _isDarkMode = !_isDarkMode;
    });
    
    // TODO: Implement actual theme switching
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Theme switching functionality coming soon!'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return FadeTransition(
      opacity: _fadeAnimation,
      child: Scaffold(
        backgroundColor: colorScheme.background,
        appBar: AppBar(
          backgroundColor: colorScheme.surface,
          elevation: 0,
          title: Text(
            'Profile',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
              color: colorScheme.onSurface,
            ),
          ),
          actions: [
            IconButton(
              onPressed: () {
                // TODO: Edit profile
              },
              icon: Icon(
                Icons.edit_rounded,
                color: colorScheme.primary,
              ),
              tooltip: 'Edit Profile',
            ),
          ],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // Profile header
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      colorScheme.primaryContainer.withOpacity(0.3),
                      colorScheme.secondaryContainer.withOpacity(0.3),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  children: [
                    // Profile avatar
                    CircleAvatar(
                      radius: 50,
                      backgroundColor: colorScheme.primary,
                      child: Text(
                        'U',
                        style: theme.textTheme.headlineLarge?.copyWith(
                          color: colorScheme.onPrimary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    
                    const SizedBox(height: 16),
                    
                    // User name
                    Text(
                      widget.currentUserName,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: colorScheme.onBackground,
                      ),
                    ),
                    
                    const SizedBox(height: 8),
                    
                    // User stats
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildStatItem('Games', '0', colorScheme, theme),
                        _buildStatItem('Wins', '0', colorScheme, theme),
                        _buildStatItem('Rank', '-', colorScheme, theme),
                      ],
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 24),
              
              // Settings section
              _buildSettingsSection(colorScheme, theme),
              
              const SizedBox(height: 24),
              
              // About section
              _buildAboutSection(colorScheme, theme),
            ],
          ),
        ),
      ),
    );
  }

  /// Handles logout process
  Future<void> _handleLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(
              'Logout',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final authService = AuthService();
      await authService.logout();
      
      if (mounted) {
        // Navigate back to login screen
        Navigator.of(context).pushNamedAndRemoveUntil(
          '/login',
          (route) => false,
        );
      }
    }
  }

  /// Builds a stat item widget
  Widget _buildStatItem(String label, String value, ColorScheme colorScheme, ThemeData theme) {
    return Column(
      children: [
        Text(
          value,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
            color: colorScheme.primary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  /// Builds the settings section
  Widget _buildSettingsSection(ColorScheme colorScheme, ThemeData theme) {
    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: colorScheme.outline.withOpacity(0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'Settings',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: colorScheme.onSurface,
              ),
            ),
          ),
          
          // Theme toggle
          ListTile(
            leading: Icon(
              _isDarkMode ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
              color: colorScheme.primary,
            ),
            title: Text(
              'Dark Mode',
              style: theme.textTheme.bodyLarge?.copyWith(
                color: colorScheme.onSurface,
              ),
            ),
            trailing: Switch(
              value: _isDarkMode,
              onChanged: (value) => _toggleTheme(),
              activeColor: colorScheme.primary,
            ),
          ),
          
          // Notifications
          ListTile(
            leading: Icon(
              Icons.notifications_rounded,
              color: colorScheme.primary,
            ),
            title: Text(
              'Notifications',
              style: theme.textTheme.bodyLarge?.copyWith(
                color: colorScheme.onSurface,
              ),
            ),
            trailing: Icon(
              Icons.chevron_right_rounded,
              color: colorScheme.onSurfaceVariant,
            ),
            onTap: () {
              // TODO: Open notifications settings
            },
          ),
          
          // Privacy
          ListTile(
            leading: Icon(
              Icons.privacy_tip_rounded,
              color: colorScheme.primary,
            ),
            title: Text(
              'Privacy',
              style: theme.textTheme.bodyLarge?.copyWith(
                color: colorScheme.onSurface,
              ),
            ),
            trailing: Icon(
              Icons.chevron_right_rounded,
              color: colorScheme.onSurfaceVariant,
            ),
            onTap: () {
              // TODO: Open privacy settings
            },
          ),
        ],
      ),
    );
  }

  /// Builds the about section
  Widget _buildAboutSection(ColorScheme colorScheme, ThemeData theme) {
    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: colorScheme.outline.withOpacity(0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'About',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: colorScheme.onSurface,
              ),
            ),
          ),
          
          // Help & Support
          ListTile(
            leading: Icon(
              Icons.help_rounded,
              color: colorScheme.primary,
            ),
            title: Text(
              'Help & Support',
              style: theme.textTheme.bodyLarge?.copyWith(
                color: colorScheme.onSurface,
              ),
            ),
            trailing: Icon(
              Icons.chevron_right_rounded,
              color: colorScheme.onSurfaceVariant,
            ),
            onTap: () {
              // TODO: Open help
            },
          ),
          
          // Terms of Service
          ListTile(
            leading: Icon(
              Icons.description_rounded,
              color: colorScheme.primary,
            ),
            title: Text(
              'Terms of Service',
              style: theme.textTheme.bodyLarge?.copyWith(
                color: colorScheme.onSurface,
              ),
            ),
            trailing: Icon(
              Icons.chevron_right_rounded,
              color: colorScheme.onSurfaceVariant,
            ),
            onTap: () {
              // TODO: Open terms
            },
          ),
          
          // App version
          ListTile(
            leading: Icon(
              Icons.info_rounded,
              color: colorScheme.primary,
            ),
            title: Text(
              'App Version',
              style: theme.textTheme.bodyLarge?.copyWith(
                color: colorScheme.onSurface,
              ),
            ),
            trailing: Text(
              '1.0.0',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          
          // Logout
          ListTile(
            leading: Icon(
              Icons.logout_rounded,
              color: Colors.red,
            ),
            title: Text(
              'Logout',
              style: theme.textTheme.bodyLarge?.copyWith(
                color: Colors.red,
              ),
            ),
            trailing: Icon(
              Icons.chevron_right_rounded,
              color: colorScheme.onSurfaceVariant,
            ),
            onTap: _handleLogout,
          ),
        ],
      ),
    );
  }
}
