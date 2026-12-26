import 'package:flutter/foundation.dart';

import '../models/app_user.dart';

/// User-friendly authentication exception thrown by [AuthService].
class AuthException implements Exception {
  const AuthException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Abstract authentication contract for the Califnco app.
///
/// Using an abstract class lets the UI stay clean and makes it easy to swap
/// [MockAuthService] for a Firebase-backed implementation in Phase B.
abstract class AuthService extends ChangeNotifier {
  AppUser? get currentUser;

  bool get isLoggedIn => currentUser != null;

  Future<AppUser> login({
    required String email,
    required String password,
  });

  Future<AppUser> register({
    required String fullName,
    required String email,
    required String phone,
    required String password,
  });

  Future<void> sendPasswordReset({required String email});

  Future<void> logout();
}

/// In-memory mock implementation used during Phase A (no Firebase yet).
///
/// Pre-seeded demo credentials:
/// - Email: `demo@califnco.com`
/// - Password: `Password123`
class MockAuthService extends AuthService {
  MockAuthService({
    this.simulatedDelay = const Duration(milliseconds: 450),
  }) {
    _accounts[demoEmail] = _MockAccount(
      user: AppUser(
        uid: 'demo-user-001',
        fullName: 'Aarav Sharma',
        email: demoEmail,
        phone: '+91 98765 43210',
        createdAt: DateTime(2026, 1, 15),
      ),
      password: demoPassword,
    );
  }

  static const String demoEmail = 'demo@califnco.com';
  static const String demoPassword = 'Password123';

  final Duration simulatedDelay;
  final Map<String, _MockAccount> _accounts = {};

  AppUser? _currentUser;

  @override
  AppUser? get currentUser => _currentUser;

  @override
  Future<AppUser> login({
    required String email,
    required String password,
  }) async {
    await _delay();
    final key = email.trim().toLowerCase();
    final account = _accounts[key];
    if (account == null || account.password != password) {
      throw const AuthException(
        'Invalid email or password. Please check your details and try again.',
      );
    }
    _currentUser = account.user;
    notifyListeners();
    return account.user;
  }

  @override
  Future<AppUser> register({
    required String fullName,
    required String email,
    required String phone,
    required String password,
  }) async {
    await _delay();
    final key = email.trim().toLowerCase();
    if (_accounts.containsKey(key)) {
      throw const AuthException(
        'An account with this email already exists. Please sign in instead.',
      );
    }

    final user = AppUser(
      uid: 'local-user-${_accounts.length + 1}',
      fullName: fullName.trim(),
      email: key,
      phone: phone.trim(),
      createdAt: DateTime.now(),
    );
    _accounts[key] = _MockAccount(user: user, password: password);
    _currentUser = user;
    notifyListeners();
    return user;
  }

  @override
  Future<void> sendPasswordReset({required String email}) async {
    await _delay();
    // Phase A simulates a successful password reset request without sending
    // a real email. We also avoid revealing whether an email is registered.
  }

  @override
  Future<void> logout() async {
    await _delay();
    _currentUser = null;
    notifyListeners();
  }

  Future<void> _delay() async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }
  }
}

class _MockAccount {
  const _MockAccount({
    required this.user,
    required this.password,
  });

  final AppUser user;
  final String password;
}
