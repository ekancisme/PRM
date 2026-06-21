class BookingModel {
  final String id;
  final String userId;
  final String trainerId;
  final String trainerName;
  final String specialty;
  final DateTime dateTime;
  final String status; // Upcoming, Completed, Cancelled

  BookingModel({
    required this.id,
    required this.userId,
    required this.trainerId,
    required this.trainerName,
    required this.specialty,
    required this.dateTime,
    required this.status,
  });

  factory BookingModel.fromMap(Map<String, dynamic> map, String id) {
    return BookingModel(
      id: id,
      userId: map['userId'] ?? '',
      trainerId: map['trainerId'] ?? '',
      trainerName: map['trainerName'] ?? '',
      specialty: map['specialty'] ?? '',
      dateTime: map['dateTime'] != null
          ? (map['dateTime'] is DateTime ? map['dateTime'] as DateTime : DateTime.parse(map['dateTime']))
          : DateTime.now(),
      status: map['status'] ?? 'Upcoming',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'trainerId': trainerId,
      'trainerName': trainerName,
      'specialty': specialty,
      'dateTime': dateTime.toIso8601String(),
      'status': status,
    };
  }

  BookingModel copyWith({
    String? status,
    DateTime? dateTime,
  }) {
    return BookingModel(
      id: id,
      userId: userId,
      trainerId: trainerId,
      trainerName: trainerName,
      specialty: specialty,
      dateTime: dateTime ?? this.dateTime,
      status: status ?? this.status,
    );
  }
}
