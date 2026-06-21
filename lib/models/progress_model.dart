class ProgressModel {
  final String id;
  final String userId;
  final double weight;
  final double bmi;
  final double bodyFat;
  final String notes;
  final DateTime date;

  ProgressModel({
    required this.id,
    required this.userId,
    required this.weight,
    required this.bmi,
    required this.bodyFat,
    required this.notes,
    required this.date,
  });

  factory ProgressModel.fromMap(Map<String, dynamic> map, String id) {
    return ProgressModel(
      id: id,
      userId: map['userId'] ?? '',
      weight: (map['weight'] ?? 0.0) as double,
      bmi: (map['bmi'] ?? 0.0) as double,
      bodyFat: (map['bodyFat'] ?? 0.0) as double,
      notes: map['notes'] ?? '',
      date: map['date'] != null
          ? (map['date'] is DateTime ? map['date'] as DateTime : DateTime.parse(map['date']))
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'weight': weight,
      'bmi': bmi,
      'bodyFat': bodyFat,
      'notes': notes,
      'date': date.toIso8601String(),
    };
  }
}
