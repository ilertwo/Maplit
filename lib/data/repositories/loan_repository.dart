import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/loan_item.dart';

class LoanRepository {
  final FirebaseFirestore _firestore;

  LoanRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference _userLoansRef(String userId) {
    return _firestore.collection('users').doc(userId).collection('loans');
  }

  // Потік даних у реальному часі для головного екрана
  Stream<List<LoanItem>> watchLoans(String userId) {
    return _userLoansRef(userId).snapshots().map(
          (snapshot) => snapshot.docs
          .map((doc) => LoanItem.fromFirestore(doc))
          .toList(),
    );
  }

  // Одноразове зчитування списку позик
  Future<List<LoanItem>> getLoans(String userId) async {
    final snapshot = await _userLoansRef(userId).get();
    return snapshot.docs.map((doc) => LoanItem.fromFirestore(doc)).toList();
  }

  // Створення нового запису у Firestore
  Future<void> addLoan(String userId, LoanItem item) async {
    await _userLoansRef(userId).add(item.toFirestore());
  }

  // Оновлення існуючого запису
  Future<void> updateLoan(String userId, LoanItem item) async {
    await _userLoansRef(userId).doc(item.id).update(item.toFirestore());
  }

  // Видалення запису
  Future<void> deleteLoan(String userId, String loanId) async {
    await _userLoansRef(userId).doc(loanId).delete();
  }
}