import 'package:flutter/foundation.dart';

/// Simple authentication service for demo purposes
class AuthService extends ChangeNotifier {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  String? _currentUserId;
  String? _currentUserName;
  String? _currentUserEmail;
  bool _isAuthenticated = false;

  // Getters
  bool get isAuthenticated => _isAuthenticated;
  String? get currentUserId => _currentUserId;
  String? get currentUserName => _currentUserName;
  String? get currentUserEmail => _currentUserEmail;

  /// Dummy login function
  Future<bool> login(String email, String password) async {
    // Simulate network delay
    await Future.delayed(const Duration(seconds: 2));

    // Simple validation for demo
    if (email.isNotEmpty && password.length >= 6) {
      _isAuthenticated = true;
      _currentUserId = 'user_${DateTime.now().millisecondsSinceEpoch}';
      _currentUserName = _extractNameFromEmail(email);
      _currentUserEmail = email;
      notifyListeners();
      return true;
    }
    
    return false;
  }

  /// Dummy signup function
  Future<bool> signup(String name, String email, String password) async {
    // Simulate network delay
    await Future.delayed(const Duration(seconds: 2));

    // Simple validation for demo
    if (name.isNotEmpty && email.isNotEmpty && password.length >= 8) {
      _isAuthenticated = true;
      _currentUserId = 'user_${DateTime.now().millisecondsSinceEpoch}';
      _currentUserName = name;
      _currentUserEmail = email;
      notifyListeners();
      return true;
    }
    
    return false;
  }

  /// Social login (Google/Apple) dummy implementation
  Future<bool> socialLogin(String provider) async {
    // Simulate network delay
    await Future.delayed(const Duration(seconds: 1));

    _isAuthenticated = true;
    _currentUserId = 'user_${DateTime.now().millisecondsSinceEpoch}';
    _currentUserName = 'Demo User ($provider)';
    _currentUserEmail = 'demo@${provider.toLowerCase()}.com';
    notifyListeners();
    return true;
  }

  /// Logout function
  Future<void> logout() async {
    _isAuthenticated = false;
    _currentUserId = null;
    _currentUserName = null;
    _currentUserEmail = null;
    notifyListeners();
  }

  /// Extract name from email for demo purposes
  String _extractNameFromEmail(String email) {
    final username = email.split('@')[0];
    return username.split('.').map((part) => 
      part.isEmpty ? '' : part[0].toUpperCase() + part.substring(1)
    ).join(' ');
  }

  /// Check if user is logged in (for app startup)
  Future<void> checkAuthStatus() async {
    // In a real app, this would check stored tokens/session
    // For demo, we'll start logged out
    _isAuthenticated = false;
    notifyListeners();
  }
}

/// Auth state enum for UI
enum AuthState {
  initial,
  loading,
  authenticated,
  unauthenticated,
  error,
}
