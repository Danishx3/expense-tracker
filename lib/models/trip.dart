class TripModel {
  final String? id;
  final String name;
  final DateTime date;

  TripModel({
    this.id,
    required this.name,
    required this.date,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'date': date.toIso8601String(),
    };
  }

  factory TripModel.fromMap(Map<String, dynamic> map) {
    return TripModel(
      id: map['id'],
      name: map['name'],
      date: DateTime.parse(map['date']),
    );
  }

  TripModel copyWith({
    String? id,
    String? name,
    DateTime? date,
  }) {
    return TripModel(
      id: id ?? this.id,
      name: name ?? this.name,
      date: date ?? this.date,
    );
  }
}
