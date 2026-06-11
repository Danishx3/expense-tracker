class TransactionModel {
  final String? id;
  final String title;
  final double amount;
  final DateTime date;
  final bool isExpense;

  TransactionModel({
    this.id,
    required this.title,
    required this.amount,
    required this.date,
    required this.isExpense,
  });

  // Convert a TransactionModel into a Map for the database
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'amount': amount,
      'date': date.toIso8601String(),
      'isExpense': isExpense ? 1 : 0,
    };
  }

  // Extract a TransactionModel object from a Map object
  factory TransactionModel.fromMap(Map<String, dynamic> map) {
    return TransactionModel(
      id: map['id']?.toString(),
      title: map['title'],
      amount: map['amount'],
      date: DateTime.parse(map['date']),
      isExpense: map['isExpense'] == 1,
    );
  }

  TransactionModel copyWith({
    String? id,
    String? title,
    double? amount,
    DateTime? date,
    bool? isExpense,
  }) {
    return TransactionModel(
      id: id ?? this.id,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      isExpense: isExpense ?? this.isExpense,
    );
  }
}
