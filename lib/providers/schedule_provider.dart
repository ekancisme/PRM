import 'package:flutter/material.dart';
import '../models/booking_model.dart';
import '../repositories/database_repository.dart';

class ScheduleProvider with ChangeNotifier {
  final DatabaseRepository _db = databaseRepositoryInstance;

  List<BookingModel> _bookings = [];
  bool _isLoading = false;
  String? _error;

  List<BookingModel> get bookings => _bookings;
  bool get isLoading => _isLoading;
  String? get error => _error;

  List<BookingModel> get upcomingBookings => _bookings
      .where((b) => b.status == "Upcoming" && b.dateTime.isAfter(DateTime.now()))
      .toList()
    ..sort((a, b) => a.dateTime.compareTo(b.dateTime));

  List<BookingModel> get completedBookings => _bookings
      .where((b) => b.status == "Completed" || (b.status == "Upcoming" && b.dateTime.isBefore(DateTime.now())))
      .toList()
    ..sort((a, b) => b.dateTime.compareTo(a.dateTime));

  Future<void> fetchBookings(String userId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _bookings = await _db.getBookings(userId);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> bookSession({
    required String userId,
    required String trainerId,
    required String trainerName,
    required String specialty,
    required DateTime dateTime,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final newBooking = BookingModel(
        id: "booking_${DateTime.now().millisecondsSinceEpoch}",
        userId: userId,
        trainerId: trainerId,
        trainerName: trainerName,
        specialty: specialty,
        dateTime: dateTime,
        status: "Upcoming",
      );

      await _db.bookSession(newBooking);
      _bookings.add(newBooking);
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> rescheduleSession(String bookingId, DateTime newDateTime) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _db.rescheduleSession(bookingId, newDateTime);
      final index = _bookings.indexWhere((b) => b.id == bookingId);
      if (index != -1) {
        _bookings[index] = _bookings[index].copyWith(dateTime: newDateTime);
      }
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> cancelSession(String bookingId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _db.cancelSession(bookingId);
      final index = _bookings.indexWhere((b) => b.id == bookingId);
      if (index != -1) {
        _bookings[index] = _bookings[index].copyWith(status: "Cancelled");
      }
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
