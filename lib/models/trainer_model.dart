class TrainerModel {
  final String id;
  final String name;
  final String specialty;
  final double rating;
  final String status;
  final List<String> categories;
  final String avatarUrl;

  TrainerModel({
    required this.id,
    required this.name,
    required this.specialty,
    required this.rating,
    required this.status,
    required this.categories,
    required this.avatarUrl,
  });

  factory TrainerModel.fromMap(Map<String, dynamic> map, String id) {
    return TrainerModel(
      id: id,
      name: map['name'] ?? '',
      specialty: map['specialty'] ?? '',
      rating: (map['rating'] ?? 0.0) as double,
      status: map['status'] ?? 'Off-duty',
      categories: List<String>.from(map['categories'] ?? []),
      avatarUrl: map['avatarUrl'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'specialty': specialty,
      'rating': rating,
      'status': status,
      'categories': categories,
      'avatarUrl': avatarUrl,
    };
  }
}
