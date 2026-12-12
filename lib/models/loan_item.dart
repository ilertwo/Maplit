import 'package:cloud_firestore/cloud_firestore.dart';

enum LoanType { borrowed, lent } // borrowed = I borrowed, lent = Give this to me

class LoanItem {
  final String id;
  final String title;
  final String contact;
  final LoanType type;
  final DateTime dueDate;
  final DateTime updatedAt;
  final String imageUrl;
  final bool isReturned;

  const LoanItem({
    required this.id,
    required this.title,
    required this.contact,
    required this.type,
    required this.dueDate,
    required this.updatedAt,
    required this.imageUrl,
    this.isReturned = false,
  });

  String get imageAsset => imageUrl;

  bool get isOverdue {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return !isReturned && dueDate.isBefore(today);
  }

  factory LoanItem.fromFirestore(DocumentSnapshot doc) {
    final data = (doc.data() as Map<String, dynamic>?) ?? {};
  return LoanItem(
  id: doc.id,
  title: data['title'] as String? ?? '',
  contact: data['contact'] as String? ?? '',
  type: LoanType.values.firstWhere(
  (e) => e.name == data['type'],
  orElse: () => LoanType.borrowed,
  ),
  dueDate: (data['dueDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
  updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
  imageUrl: data['imageUrl'] as String? ?? 'assets/images/1.png',
  isReturned: data['isReturned'] as bool? ?? false,
  );
  }

  Map<String, dynamic> toFirestore() {
  return {
  'title': title,
  'contact': contact,
  'type': type.name,
  'dueDate': Timestamp.fromDate(dueDate),
  'updatedAt': Timestamp.fromDate(updatedAt),
  'imageUrl': imageUrl,
  'isReturned': isReturned,
  };
  }

  LoanItem copyWith({
  String? title,
  String? contact,
  LoanType? type,
  DateTime? dueDate,
  String? imageUrl,
  bool? isReturned,
  }) =>
  LoanItem(
  id: id,
  title: title ?? this.title,
  contact: contact ?? this.contact,
  type: type ?? this.type,
  dueDate: dueDate ?? this.dueDate,
  updatedAt: DateTime.now(),
  imageUrl: imageUrl ?? this.imageUrl,
  isReturned: isReturned ?? this.isReturned,
  );
}