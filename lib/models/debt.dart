import 'dart:convert';

class DebtModel {
  final String? id;
  final String personName;
  final String? description;
  final double amount;
  final double amountPaid;
  final bool isOwedToMe; // true = I lent it to them (Get back), false = I borrowed it
  final DateTime date;
  final bool isSettled;
  final List<Map<String, dynamic>> paymentHistory;

  DebtModel({
    this.id,
    required this.personName,
    this.description,
    required this.amount,
    this.amountPaid = 0.0,
    required this.isOwedToMe,
    required this.date,
    this.isSettled = false,
    this.paymentHistory = const [],
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'personName': personName,
      'description': description ?? '',
      'amount': amount,
      'amountPaid': amountPaid,
      'isOwedToMe': isOwedToMe ? 1 : 0,
      'date': date.toIso8601String(),
      'isSettled': isSettled ? 1 : 0,
      'paymentHistory': jsonEncode(paymentHistory),
    };
  }

  factory DebtModel.fromMap(Map<String, dynamic> map) {
    return DebtModel(
      id: map['id'],
      personName: map['personName'],
      description: map['description'],
      amount: map['amount'],
      amountPaid: map['amountPaid'] ?? 0.0,
      isOwedToMe: map['isOwedToMe'] == 1,
      date: DateTime.parse(map['date']),
      isSettled: map['isSettled'] == 1,
      paymentHistory: map['paymentHistory'] != null 
          ? List<Map<String, dynamic>>.from(jsonDecode(map['paymentHistory']))
          : [],
    );
  }

  DebtModel copyWith({
    String? id,
    String? personName,
    String? description,
    double? amount,
    double? amountPaid,
    bool? isOwedToMe,
    DateTime? date,
    bool? isSettled,
    List<Map<String, dynamic>>? paymentHistory,
  }) {
    return DebtModel(
      id: id ?? this.id,
      personName: personName ?? this.personName,
      description: description ?? this.description,
      amount: amount ?? this.amount,
      amountPaid: amountPaid ?? this.amountPaid,
      isOwedToMe: isOwedToMe ?? this.isOwedToMe,
      date: date ?? this.date,
      isSettled: isSettled ?? this.isSettled,
      paymentHistory: paymentHistory ?? this.paymentHistory,
    );
  }
}
