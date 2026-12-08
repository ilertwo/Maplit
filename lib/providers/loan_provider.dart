import 'package:flutter/foundation.dart';
import '../data/storage/settings_storage.dart';
import '../models/loan_item.dart';
import '../core/widgets/loan_image.dart';

enum LoanSort { dueDate, title, recent }

class LoanProvider extends ChangeNotifier {
  final SettingsStorage _storage;

  LoanProvider(this._storage) {
    _sort = LoanSort.values.firstWhere(
          (s) => s.name == _storage.sortName,
      orElse: () => LoanSort.dueDate,
    );
  }

  final List<LoanItem> _items = [];
  bool _isLoading = false;
  String _query = '';
  LoanSort _sort = LoanSort.dueDate;

  bool get isLoading => _isLoading;
  LoanSort get sort => _sort;
  String get query => _query;

  // Лічильники для головного екрана та профілю
  int count(LoanType type) =>
      _items.where((i) => i.type == type && !i.isReturned).length;

  // Список для вкладки: пошук + сортування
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

  // Імітація завантаження з сервера
  Future<void> load() async {
    _isLoading = true;
    notifyListeners();
    await Future.delayed(const Duration(milliseconds: 600));
    if (_items.isEmpty) _items.addAll(_seed());
    _isLoading = false;
    notifyListeners();
  }

  Future<void> setSort(LoanSort value) async {
    _sort = value;
    notifyListeners();
    await _storage.setSortName(value.name);
  }

  void add({
    required String title,
    required String contact,
    required LoanType type,
    required DateTime dueDate,
    required String imageAsset,
  }) {
    _items.add(LoanItem(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      title: title.trim(),
      contact: contact.trim(),
      type: type,
      dueDate: dueDate,
      updatedAt: DateTime.now(),
      imageAsset: imageAsset,
    ));
    notifyListeners();
  }

  void update(LoanItem updated) {
    final index = _items.indexWhere((i) => i.id == updated.id);
    if (index == -1) return;
    _items[index] = updated;
    notifyListeners();
  }

  void delete(String id) {
    _items.removeWhere((i) => i.id == id);
    notifyListeners();
  }

  void markReturned(String id) {
    final item = byId(id);
    if (item == null) return;
    update(item.copyWith(isReturned: true));
  }

  List<LoanItem> _seed() {
    final now = DateTime.now();
    LoanItem make(String id, String title, String contact, LoanType type,
        int dueInDays, int updatedDaysAgo, int image) =>
        LoanItem(
          id: id,
          title: title,
          contact: contact,
          type: type,
          dueDate: now.add(Duration(days: dueInDays)),
          updatedAt: now.subtract(Duration(days: updatedDaysAgo)),
          imageAsset: 'assets/images/$image.png',
        );
    return [
      make('1', 'Pen', 'Olha', LoanType.borrowed, 5, 2, 1),
      make('2', 'Zhytomyr', 'Andrii', LoanType.borrowed, 12, 9, 2),
      make('3', 'Hair dryer', 'Sofia', LoanType.borrowed, 20, 30, 6),
      make('4', 'Hair dryer', 'Roma', LoanType.lent, 0, 3, 3),
      make('5', 'left sock', 'Olena', LoanType.lent, 3, 1, 4),
      make('6', 'Jabka', 'Ivan', LoanType.lent, 15, 14, 5),
    ];
  }
  int get dueSoonCount {
    final limit = DateTime.now().add(const Duration(days: 7));
    return _items.where((i) => !i.isReturned && i.dueDate.isBefore(limit)).length;
  }
  void setQuery(String value) {
    if (value == _query) return;
    _query = value;
    notifyListeners();
  }
}