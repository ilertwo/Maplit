import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../data/repositories/auth_repository.dart';
import '../data/repositories/storage_repository.dart';

class AuthProvider extends ChangeNotifier {
  final AuthRepository _repo;
  final StorageRepository? _storageRepo;
  StreamSubscription<User?>? _sub;

  User? _user;
  bool _isLoading = false;
  String? _error;

  AuthProvider(this._repo, [this._storageRepo]) {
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

  Future<bool> updateProfile(String? name, String? photoUrl) =>
      _run(() async {
        if (name != null) await _repo.updateDisplayName(name);
        if (photoUrl != null) await _repo.updatePhotoUrl(photoUrl);
      });

  // Завантаження аватара у Supabase Storage та оновлення профілю
  Future<bool> uploadAndSetAvatar(Uint8List bytes, String fileName) =>
      _run(() async {
        final storage = _storageRepo;
        final uid = _user?.uid;
        if (storage == null || uid == null) return;

        final publicUrl = await storage.uploadImage(
          bytes: bytes,
          folder: 'avatars/$uid',
          fileName: fileName,
        );
        await _repo.updatePhotoUrl(publicUrl);
      });

  Future<bool> changePassword(String current, String next) => _run(() =>
      _repo.changePassword(currentPassword: current, newPassword: next));

  Future<void> signOut() => _repo.signOut();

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