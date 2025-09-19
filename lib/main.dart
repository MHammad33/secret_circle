import 'package:flutter/material.dart';
import 'themes/app_theme.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/signup_screen.dart';
import 'screens/main_navigation.dart';
import 'screens/splash_screen.dart';
import 'services/auth_service.dart';
import 'models/lobby.dart';
import 'models/player.dart';

void main() {
  runApp(const SecretCircleApp());
}

/// Main application widget with theme configuration and routing
class SecretCircleApp extends StatelessWidget {
  const SecretCircleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Secret Circle',
      debugShowCheckedModeBanner: false,
      
      // Use our custom themes
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system, // Follows system theme
      
      // Start with splash screen to check auth status
      home: const SplashScreen(),
      routes: {
        '/splash': (context) => const SplashScreen(),
        '/login': (context) => const LoginScreen(),
        '/signup': (context) => const SignupScreen(),
        '/main': (context) {
          final authService = AuthService();
          return MainNavigation(
            currentUserId: authService.currentUserId ?? 'user_001',
            currentUserName: authService.currentUserName ?? 'Demo User',
          );
        },
      },
    );
  }

}
