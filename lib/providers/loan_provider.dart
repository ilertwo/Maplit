import 'dart:async';
import 'package:flutter/foundation.dart';
import '../data/repositories/loan_repository.dart';
import '../data/repositories/storage_repository.dart';
import '../data/storage/settings_storage.dart';
import '../models/loan_item.dart';

enum LoanSort { dueDate, title, recent }

class LoanProvider extends ChangeNotifier {
  final SettingsStorage _storage;
  final LoanRepository _loanRepo;
  final StorageRepository _storageRepo;

  LoanProvider(this._storage, this._loanRepo, this._storageRepo) {
    _sort = LoanSort.values.firstWhere(
          (s) => s.name == _storage.sortName,
      orElse: () => LoanSort.dueDate,
    );
  }

  final List<LoanItem> _items = [];
  StreamSubscription<List<LoanItem>>? _sub;
  String? _userId;

  bool _isLoading = false;
  String? _error;
  String _query = '';
  LoanSort _sort = LoanSort.dueDate;

  bool get isLoading => _isLoading;
  String? get error => _error;
  LoanSort get sort => _sort;
  String get query => _query;

  int count(LoanType type) =>
      _items.where((i) => i.type == type && !i.isReturned).length;

  int get dueSoonCount {
    final limit = DateTime.now().add(const Duration(days: 7));
    return _items
        .where((i) => !i.isReturned && i.dueDate.isBefore(limit))
        .length;
  }

  List<LoanItem> byType(LoanType type) {
    final q = _query.trim().toLowerCase();
    final list = _items
        .where((i) => i.type == type && !i.isReturned)
        .where((i) =>
    q.isEmpty ||
        i.title.toLowerCase().contains(q) ||
        i.contact.toLowerCase().contains(q))
        .toList();

    switch (_sort) {
      case LoanSort.dueDate:
        list.sort((a, b) => a.dueDate.compareTo(b.dueDate));
      case LoanSort.title:
        list.sort((a, b) =>
            a.title.toLowerCase().compareTo(b.title.toLowerCase()));
      case LoanSort.recent:
        list.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    }
    return list;
  }

  LoanItem? byId(String id) {
    for (final i in _items) {
      if (i.id == id) return i;
    }
    return null;
  }

  // Підписка на колекцію позик поточного користувача у Cloud Firestore
  void bindUser(String? userId) {
    if (_userId == userId) return;
    _userId = userId;
    _sub?.cancel();
    _items.clear();
    _error = null;

    if (userId == null) {
      _isLoading = false;
      notifyListeners();
      return;
    }

    _isLoading = true;
    notifyListeners();

    _sub = _loanRepo.watchLoans(userId).listen(
          (remoteItems) {
        _items
          ..clear()
          ..addAll(remoteItems);
        _isLoading = false;
        _error = null;
        notifyListeners();
      },
      onError: (e) {
        _error = e.toString();
        _isLoading = false;
        notifyListeners();
      },
    );
  }

  void setQuery(String value) {
    if (value == _query) return;
    _query = value;
    notifyListeners();
  }

  Future<void> setSort(LoanSort value) async {
    _sort = value;
    notifyListeners();
    await _storage.setSortName(value.name);
  }

  // Завантаження фото предмета у Supabase Storage
  Future<String> uploadItemImage(Uint8List bytes, String fileName) {
    final uid = _userId ?? 'guest';
    return _storageRepo.uploadImage(
      bytes: bytes,
      folder: 'items/$uid',
      fileName: fileName,
    );
  }

  Future<void> add({
    required String title,
    required String contact,
    required LoanType type,
    required DateTime dueDate,
    required String imageAsset,
  }) async {
    final uid = _userId;
    if (uid == null) return;

    final item = LoanItem(
      id: '',
      title: title.trim(),
      contact: contact.trim(),
      type: type,
      dueDate: dueDate,
      updatedAt: DateTime.now(),
      imageUrl: imageAsset,
    );
    await _loanRepo.addLoan(uid, item);
  }

  Future<void> update(LoanItem updated) async {
    final uid = _userId;
    if (uid == null) return;
    await _loanRepo.updateLoan(uid, updated);
  }

  Future<void> delete(String id) async {
    final uid = _userId;
    if (uid == null) return;
    await _loanRepo.deleteLoan(uid, id);
  }

  Future<void> markReturned(String id) async {
    final item = byId(id);
    if (item == null) return;
    await update(item.copyWith(isReturned: true));
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}