enum LoanType { lent, borrowed }

class LoanItem {
  final String id;
  final String title;
  final String contact;
  final LoanType type;
  final String imageAsset;
  final DateTime dueDate;
  final DateTime updatedAt;
  final bool isReturned;

  const LoanItem({
    required this.id,
    required this.title,
    required this.contact,
    required this.type,
    required this.imageAsset,
    required this.dueDate,
    required this.updatedAt,
    this.isReturned = false,
  });

  bool get isOverdue => !isReturned && DateTime.now().isAfter(dueDate);

  LoanItem copyWith({
    String? id,
    String? title,
    String? contact,
    LoanType? type,
    String? imageAsset,
    DateTime? dueDate,
    DateTime? updatedAt,
    bool? isReturned,
  }) {
    return LoanItem(
      id: id ?? this.id,
      title: title ?? this.title,
      contact: contact ?? this.contact,
      type: type ?? this.type,
      imageAsset: imageAsset ?? this.imageAsset,
      dueDate: dueDate ?? this.dueDate,
      updatedAt: updatedAt ?? DateTime.now(),
      isReturned: isReturned ?? this.isReturned,
    );
  }
}