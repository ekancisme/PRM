import 'package:flutter/material.dart';
import '../models/progress_model.dart';
import '../repositories/database_repository.dart';

class ProgressProvider with ChangeNotifier {
  final DatabaseRepository _db = databaseRepositoryInstance;

  List<ProgressModel> _progressLogs = [];
  bool _isLoading = false;
  String? _error;
  int _consecutiveDaysHitGoal = 12; // Initial mockup seed

  List<ProgressModel> get progressLogs => _progressLogs;
  bool get isLoading => _isLoading;
  String? get error => _error;
  int get consecutiveDaysHitGoal => _consecutiveDaysHitGoal;

  double get currentWeight {
    if (_progressLogs.isEmpty) return 78.5; // Fallback to stitch placeholder
    return _progressLogs.first.weight;
  }

  double get currentBmi {
    if (_progressLogs.isEmpty) return 23.4; // Fallback to stitch placeholder
    return _progressLogs.first.bmi;
  }

  double get currentBodyFat {
    if (_progressLogs.isEmpty) return 16.2; // Fallback to stitch placeholder
    return _progressLogs.first.bodyFat;
  }

  String get bmiRange {
    final bmi = currentBmi;
    if (bmi < 18.5) return "Underweight";
    if (bmi < 25.0) return "Normal Range";
    if (bmi < 30.0) return "Overweight";
    return "Obese";
  }

  // Calculate weight difference from previous logs
  double get weightDifferenceThisMonth {
    if (_progressLogs.length < 2) return -1.2; // Fallback placeholder
    // Compare first log (latest) with second log
    return _progressLogs[0].weight - _progressLogs[1].weight;
  }

  double get bodyFatDifferenceSinceJan {
    if (_progressLogs.isEmpty) return -0.8; // Fallback placeholder
    // Compare latest body fat percentage with the earliest one
    final latest = _progressLogs.first.bodyFat;
    final earliest = _progressLogs.last.bodyFat;
    return latest - earliest;
  }

  Future<void> fetchProgressLogs(String userId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _progressLogs = await _db.getProgressLogs(userId);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addProgressLog({
    required String userId,
    required double weight,
    required double bmi,
    required double bodyFat,
    required String notes,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final newLog = ProgressModel(
        id: "log_${DateTime.now().millisecondsSinceEpoch}",
        userId: userId,
        weight: weight,
        bmi: bmi,
        bodyFat: bodyFat,
        notes: notes,
        date: DateTime.now(),
      );

      await _db.addProgressLog(newLog);
      _progressLogs.insert(0, newLog);
      
      // Dynamic milestone logic increment
      _consecutiveDaysHitGoal += 1;
      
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
