class NotificationModel {
  final String id;
  final String userId;
  final String title;
  final String body;
  final DateTime date;
  final bool isRead;

  NotificationModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.body,
    required this.date,
    required this.isRead,
  });

  factory NotificationModel.fromMap(Map<String, dynamic> map, String id) {
    return NotificationModel(
      id: id,
      userId: map['userId'] ?? '',
      title: map['title'] ?? '',
      body: map['body'] ?? '',
      date: map['date'] != null
          ? (map['date'] is DateTime ? map['date'] as DateTime : DateTime.parse(map['date']))
          : DateTime.now(),
      isRead: map['isRead'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'title': title,
      'body': body,
      'date': date.toIso8601String(),
      'isRead': isRead,
    };
  }

  NotificationModel copyWith({
    bool? isRead,
  }) {
    return NotificationModel(
      id: id,
      userId: userId,
      title: title,
      body: body,
      date: date,
      isRead: isRead ?? this.isRead,
    );
  }
}
