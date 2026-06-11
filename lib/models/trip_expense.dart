class TripExpenseModel {
  final String? id;
  final String tripId;
  final String memberId;
  final double amount;
  final String description;
  final DateTime date;

  TripExpenseModel({
    this.id,
    required this.tripId,
    required this.memberId,
    required this.amount,
    required this.description,
    required this.date,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'tripId': tripId,
      'memberId': memberId,
      'amount': amount,
      'description': description,
      'date': date.toIso8601String(),
    };
  }

  factory TripExpenseModel.fromMap(Map<String, dynamic> map) {
    return TripExpenseModel(
      id: map['id'],
      tripId: map['tripId'],
      memberId: map['memberId'],
      amount: map['amount'],
      description: map['description'],
      date: DateTime.parse(map['date']),
    );
  }

  TripExpenseModel copyWith({
    String? id,
    String? tripId,
    String? memberId,
    double? amount,
    String? description,
    DateTime? date,
  }) {
    return TripExpenseModel(
      id: id ?? this.id,
      tripId: tripId ?? this.tripId,
      memberId: memberId ?? this.memberId,
      amount: amount ?? this.amount,
      description: description ?? this.description,
      date: date ?? this.date,
    );
  }
}
