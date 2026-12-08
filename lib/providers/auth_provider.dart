import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../data/repositories/auth_repository.dart';

class AuthProvider extends ChangeNotifier {
  final AuthRepository _repo;
  StreamSubscription<User?>? _sub;
  User? _user;
  bool _isLoading = false;
  String? _error;

  AuthProvider(this._repo) {
    _user = _repo.currentUser;
    _sub = _repo.userChanges.listen((u) {
      _user = u;
      notifyListeners();
    });
  }

  User? get user => _user;
  bool get isLoggedIn => _user != null;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get email => _user?.email ?? '';
  String? get photoUrl => _user?.photoURL;
  String get displayName {
    final n = _user?.displayName?.trim();
    return (n == null || n.isEmpty) ? 'User' : n;
  }

  Future<bool> signIn(String email, String password) =>
      _run(() => _repo.signIn(email: email, password: password));

  Future<bool> signUp(String name, String email, String password) => _run(
          () => _repo.signUp(email: email, password: password, displayName: name));

  Future<bool> sendPasswordReset(String email) =>
      _run(() => _repo.sendPasswordReset(email));

  Future<bool> updateProfile({String? name, String? photoUrl}) => _run(() async {
    if (name != null) await _repo.updateDisplayName(name);
    if (photoUrl != null) await _repo.updatePhotoUrl(photoUrl);
  });

  Future<bool> changePassword(String current, String next) => _run(() =>
      _repo.changePassword(currentPassword: current, newPassword: next));

  Future<void> signOut() => _repo.signOut();

  // Єдине місце, де керуємо станом "завантаження / помилка"
  Future<bool> _run(Future<void> Function() action) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      await action();
      return true;
    } on AuthFailure catch (e) {
      _error = e.message;
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}