import 'package:flutter/material.dart';
import '../models/trainer_model.dart';
import '../repositories/database_repository.dart';

class TrainerProvider with ChangeNotifier {
  final DatabaseRepository _db = databaseRepositoryInstance;

  List<TrainerModel> _trainers = [];
  String _selectedCategory = "All Coaches";
  bool _isLoading = false;
  String? _error;

  List<TrainerModel> get trainers => _trainers;
  String get selectedCategory => _selectedCategory;
  bool get isLoading => _isLoading;
  String? get error => _error;

  List<TrainerModel> get filteredTrainers {
    if (_selectedCategory == "All Coaches") {
      return _trainers;
    }
    return _trainers.where((t) => t.categories.contains(_selectedCategory)).toList();
  }

  Future<void> fetchTrainers() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _trainers = await _db.getTrainers();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void filterCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }
}
