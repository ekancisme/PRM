import 'package:cloud_firestore/cloud_firestore.dart' as fs;
import '../models/user_model.dart';
import '../models/trainer_model.dart';
import '../models/booking_model.dart';
import '../models/package_model.dart';
import '../models/progress_model.dart';
import '../models/notification_model.dart';
import '../core/mock_data.dart';
import '../core/config.dart';

abstract class DatabaseRepository {
  Future<UserModel> getUserProfile(String uid);
  Future<void> updateUserProfile(UserModel user);
  Future<List<TrainerModel>> getTrainers();
  Future<List<BookingModel>> getBookings(String userId);
  Future<void> bookSession(BookingModel booking);
  Future<void> rescheduleSession(String bookingId, DateTime newDateTime);
  Future<void> cancelSession(String bookingId);
  Future<List<PackageModel>> getPackages();
  Future<List<ProgressModel>> getProgressLogs(String userId);
  Future<void> addProgressLog(ProgressModel log);
  Future<List<NotificationModel>> getNotifications(String userId);
  Future<void> markNotificationAsRead(String notifId);
}

class MockDatabaseRepository implements DatabaseRepository {
  // In-memory collections populated from MockData
  final Map<String, UserModel> _users = {
    MockData.defaultUser.uid: MockData.defaultUser,
  };
  final List<TrainerModel> _trainers = List.from(MockData.trainers);
  final List<BookingModel> _bookings = List.from(MockData.bookings);
  final List<PackageModel> _packages = List.from(MockData.packages);
  final List<ProgressModel> _progressLogs = List.from(MockData.progressLogs);
  final List<NotificationModel> _notifications = List.from(MockData.notifications);

  @override
  Future<UserModel> getUserProfile(String uid) async {
    await Future.delayed(const Duration(milliseconds: 300));
    if (_users.containsKey(uid)) {
      return _users[uid]!;
    }
    // Return a default new profile if not found
    final newProfile = UserModel(
      uid: uid,
      name: "New Gymmate",
      email: "gymmate.user@example.com",
      phone: "",
      memberTier: "Starter Core",
      joinDate: DateTime.now(),
      expiryDate: DateTime.now().add(const Duration(days: 30)),
    );
    _users[uid] = newProfile;
    return newProfile;
  }

  @override
  Future<void> updateUserProfile(UserModel user) async {
    await Future.delayed(const Duration(milliseconds: 400));
    _users[user.uid] = user;
  }

  @override
  Future<List<TrainerModel>> getTrainers() async {
    await Future.delayed(const Duration(milliseconds: 400));
    return _trainers;
  }

  @override
  Future<List<BookingModel>> getBookings(String userId) async {
    await Future.delayed(const Duration(milliseconds: 400));
    return _bookings.where((b) => b.userId == userId).toList()
      ..sort((a, b) => b.dateTime.compareTo(a.dateTime));
  }

  @override
  Future<void> bookSession(BookingModel booking) async {
    await Future.delayed(const Duration(milliseconds: 500));
    // Add to in-memory list
    _bookings.add(booking);
    // Auto-generate a notification
    _notifications.add(NotificationModel(
      id: "notif_booking_${DateTime.now().millisecondsSinceEpoch}",
      userId: booking.userId,
      title: "Booking Confirmed",
      body: "You booked a session with ${booking.trainerName} for ${booking.dateTime.month}/${booking.dateTime.day}.",
      date: DateTime.now(),
      isRead: false,
    ));
  }

  @override
  Future<void> rescheduleSession(String bookingId, DateTime newDateTime) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final index = _bookings.indexWhere((b) => b.id == bookingId);
    if (index != -1) {
      final oldBooking = _bookings[index];
      _bookings[index] = oldBooking.copyWith(dateTime: newDateTime);
      
      _notifications.add(NotificationModel(
        id: "notif_reschedule_${DateTime.now().millisecondsSinceEpoch}",
        userId: oldBooking.userId,
        title: "Session Rescheduled",
        body: "Your session with ${oldBooking.trainerName} was moved to ${newDateTime.month}/${newDateTime.day}.",
        date: DateTime.now(),
        isRead: false,
      ));
    }
  }

  @override
  Future<void> cancelSession(String bookingId) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final index = _bookings.indexWhere((b) => b.id == bookingId);
    if (index != -1) {
      final oldBooking = _bookings[index];
      // Keep booking in list but update status to Cancelled (or remove)
      _bookings[index] = oldBooking.copyWith(status: "Cancelled");
      
      _notifications.add(NotificationModel(
        id: "notif_cancel_${DateTime.now().millisecondsSinceEpoch}",
        userId: oldBooking.userId,
        title: "Session Cancelled",
        body: "Your session with ${oldBooking.trainerName} has been cancelled.",
        date: DateTime.now(),
        isRead: false,
      ));
    }
  }

  @override
  Future<List<PackageModel>> getPackages() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _packages;
  }

  @override
  Future<List<ProgressModel>> getProgressLogs(String userId) async {
    await Future.delayed(const Duration(milliseconds: 400));
    return _progressLogs.where((p) => p.userId == userId).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  @override
  Future<void> addProgressLog(ProgressModel log) async {
    await Future.delayed(const Duration(milliseconds: 400));
    _progressLogs.add(log);
  }

  @override
  Future<List<NotificationModel>> getNotifications(String userId) async {
    await Future.delayed(const Duration(milliseconds: 200));
    return _notifications.where((n) => n.userId == userId).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  @override
  Future<void> markNotificationAsRead(String notifId) async {
    final index = _notifications.indexWhere((n) => n.id == notifId);
    if (index != -1) {
      _notifications[index] = _notifications[index].copyWith(isRead: true);
    }
  }
}

class FirestoreDatabaseRepository implements DatabaseRepository {
  final fs.FirebaseFirestore _db = fs.FirebaseFirestore.instance;

  @override
  Future<UserModel> getUserProfile(String uid) async {
    final doc = await _db.collection('users').doc(uid).get();
    if (doc.exists && doc.data() != null) {
      return UserModel.fromMap(doc.data()!, uid);
    }
    throw Exception("User profile does not exist in Firestore.");
  }

  @override
  Future<void> updateUserProfile(UserModel user) async {
    await _db.collection('users').doc(user.uid).set(user.toMap(), fs.SetOptions(merge: true));
  }

  @override
  Future<List<TrainerModel>> getTrainers() async {
    final snap = await _db.collection('trainers').get();
    return snap.docs.map((doc) => TrainerModel.fromMap(doc.data(), doc.id)).toList();
  }

  @override
  Future<List<BookingModel>> getBookings(String userId) async {
    final snap = await _db.collection('bookings')
        .where('userId', isEqualTo: userId)
        .orderBy('dateTime', descending: true)
        .get();
    return snap.docs.map((doc) => BookingModel.fromMap(doc.data(), doc.id)).toList();
  }

  @override
  Future<void> bookSession(BookingModel booking) async {
    final docRef = _db.collection('bookings').doc();
    await docRef.set(booking.toMap());
    
    // Send firestore notification document
    await _db.collection('notifications').add({
      'userId': booking.userId,
      'title': "Booking Confirmed",
      'body': "You booked a session with ${booking.trainerName}.",
      'date': fs.FieldValue.serverTimestamp(),
      'isRead': false,
    });
  }

  @override
  Future<void> rescheduleSession(String bookingId, DateTime newDateTime) async {
    final doc = _db.collection('bookings').doc(bookingId);
    await doc.update({
      'dateTime': newDateTime.toIso8601String(),
    });
    
    final bookingSnap = await doc.get();
    if (bookingSnap.exists) {
      final userId = bookingSnap.data()?['userId'];
      final trainerName = bookingSnap.data()?['trainerName'];
      if (userId != null) {
        await _db.collection('notifications').add({
          'userId': userId,
          'title': "Session Rescheduled",
          'body': "Your session with $trainerName was moved.",
          'date': fs.FieldValue.serverTimestamp(),
          'isRead': false,
        });
      }
    }
  }

  @override
  Future<void> cancelSession(String bookingId) async {
    final doc = _db.collection('bookings').doc(bookingId);
    await doc.update({'status': 'Cancelled'});
    
    final bookingSnap = await doc.get();
    if (bookingSnap.exists) {
      final userId = bookingSnap.data()?['userId'];
      final trainerName = bookingSnap.data()?['trainerName'];
      if (userId != null) {
        await _db.collection('notifications').add({
          'userId': userId,
          'title': "Session Cancelled",
          'body': "Your session with $trainerName has been cancelled.",
          'date': fs.FieldValue.serverTimestamp(),
          'isRead': false,
        });
      }
    }
  }

  @override
  Future<List<PackageModel>> getPackages() async {
    final snap = await _db.collection('packages').get();
    return snap.docs.map((doc) => PackageModel.fromMap(doc.data(), doc.id)).toList();
  }

  @override
  Future<List<ProgressModel>> getProgressLogs(String userId) async {
    final snap = await _db.collection('progress_logs')
        .where('userId', isEqualTo: userId)
        .orderBy('date', descending: true)
        .get();
    return snap.docs.map((doc) => ProgressModel.fromMap(doc.data(), doc.id)).toList();
  }

  @override
  Future<void> addProgressLog(ProgressModel log) async {
    await _db.collection('progress_logs').add(log.toMap());
  }

  @override
  Future<List<NotificationModel>> getNotifications(String userId) async {
    final snap = await _db.collection('notifications')
        .where('userId', isEqualTo: userId)
        .orderBy('date', descending: true)
        .get();
    return snap.docs.map((doc) => NotificationModel.fromMap(doc.data(), doc.id)).toList();
  }

  @override
  Future<void> markNotificationAsRead(String notifId) async {
    await _db.collection('notifications').doc(notifId).update({'isRead': true});
  }
}

// Global Singleton pattern for database repository
final DatabaseRepository databaseRepositoryInstance = AppConfig.useFirebaseBackend 
    ? FirestoreDatabaseRepository() 
    : MockDatabaseRepository();
