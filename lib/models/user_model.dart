class UserModel {
  final String uid;
  final String name;
  final String email;
  final String phone;
  final String memberTier;
  final DateTime joinDate;
  final DateTime expiryDate;

  UserModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.phone,
    required this.memberTier,
    required this.joinDate,
    required this.expiryDate,
  });

  int get daysRemaining {
    final difference = expiryDate.difference(DateTime.now()).inDays;
    return difference < 0 ? 0 : difference;
  }

  factory UserModel.fromMap(Map<String, dynamic> map, String id) {
    return UserModel(
      uid: id,
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      phone: map['phone'] ?? '',
      memberTier: map['memberTier'] ?? 'Regular Member',
      joinDate: map['joinDate'] != null 
          ? (map['joinDate'] is DateTime ? map['joinDate'] as DateTime : DateTime.parse(map['joinDate'])) 
          : DateTime.now(),
      expiryDate: map['expiryDate'] != null 
          ? (map['expiryDate'] is DateTime ? map['expiryDate'] as DateTime : DateTime.parse(map['expiryDate'])) 
          : DateTime.now().add(const Duration(days: 30)),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'phone': phone,
      'memberTier': memberTier,
      'joinDate': joinDate.toIso8601String(),
      'expiryDate': expiryDate.toIso8601String(),
    };
  }

  UserModel copyWith({
    String? name,
    String? email,
    String? phone,
    String? memberTier,
    DateTime? joinDate,
    DateTime? expiryDate,
  }) {
    return UserModel(
      uid: uid,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      memberTier: memberTier ?? this.memberTier,
      joinDate: joinDate ?? this.joinDate,
      expiryDate: expiryDate ?? this.expiryDate,
    );
  }
}
