class TripMemberModel {
  final String? id;
  final String tripId;
  final String name;
  final bool isSettled;

  TripMemberModel({
    this.id,
    required this.tripId,
    required this.name,
    this.isSettled = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'tripId': tripId,
      'name': name,
      'isSettled': isSettled ? 1 : 0,
    };
  }

  factory TripMemberModel.fromMap(Map<String, dynamic> map) {
    return TripMemberModel(
      id: map['id'],
      tripId: map['tripId'],
      name: map['name'],
      isSettled: map['isSettled'] == 1,
    );
  }

  TripMemberModel copyWith({
    String? id,
    String? tripId,
    String? name,
    bool? isSettled,
  }) {
    return TripMemberModel(
      id: id ?? this.id,
      tripId: tripId ?? this.tripId,
      name: name ?? this.name,
      isSettled: isSettled ?? this.isSettled,
    );
  }
}
