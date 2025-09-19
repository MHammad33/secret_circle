import 'package:flutter/material.dart';
import 'home_screen.dart';
import 'friends_screen.dart';
import 'history_screen.dart';
import 'profile_screen.dart';
import '../models/lobby.dart';
import '../models/player.dart';

/// Main navigation wrapper with bottom navigation bar
class MainNavigation extends StatefulWidget {
  /// Current user ID
  final String currentUserId;
  
  /// Current user name
  final String currentUserName;

  const MainNavigation({
    super.key,
    required this.currentUserId,
    required this.currentUserName,
  });

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation>
    with TickerProviderStateMixin {
  int _currentIndex = 0;
  late AnimationController _slideController;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    
    // Slide animation for tab transitions
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0.0, 0.0),
      end: const Offset(0.0, 0.0),
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _slideController.dispose();
    super.dispose();
  }

  /// Handles tab changes with animation
  void _onTabChanged(int index) {
    if (index != _currentIndex) {
      // Animate slide transition
      _slideAnimation = Tween<Offset>(
        begin: Offset(index > _currentIndex ? -1.0 : 1.0, 0.0),
        end: const Offset(0.0, 0.0),
      ).animate(CurvedAnimation(
        parent: _slideController,
        curve: Curves.easeInOut,
      ));

      setState(() {
        _currentIndex = index;
      });

      _slideController.reset();
      _slideController.forward();
    }
  }

  /// Gets the current screen based on selected tab
  Widget _getCurrentScreen() {
    switch (_currentIndex) {
      case 0:
        return const HomeScreen(key: ValueKey('home_screen'));
      case 1:
        return const FriendsScreen(key: ValueKey('friends_screen'));
      case 2:
        return const HistoryScreen(key: ValueKey('history_screen'));
      case 3:
        return ProfileScreen(
          key: const ValueKey('profile_screen'),
          currentUserId: widget.currentUserId,
          currentUserName: widget.currentUserName,
        );
      default:
        return const HomeScreen(key: ValueKey('home_screen'));
    }
  }


  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      body: SlideTransition(
        position: _slideAnimation,
        child: _getCurrentScreen(),
      ),
      
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: colorScheme.shadow.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: _onTabChanged,
          type: BottomNavigationBarType.fixed,
          backgroundColor: colorScheme.surface,
          selectedItemColor: colorScheme.primary,
          unselectedItemColor: colorScheme.onSurfaceVariant,
          selectedLabelStyle: theme.textTheme.labelSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
          unselectedLabelStyle: theme.textTheme.labelSmall,
          elevation: 0,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_rounded),
              activeIcon: Icon(Icons.home),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.people_outline_rounded),
              activeIcon: Icon(Icons.people_rounded),
              label: 'Friends',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.history_rounded),
              activeIcon: Icon(Icons.history),
              label: 'History',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline_rounded),
              activeIcon: Icon(Icons.person_rounded),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}
