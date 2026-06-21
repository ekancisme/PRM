import 'package:flutter/material.dart';
import '../models/package_model.dart';
import '../repositories/database_repository.dart';

class PackageProvider with ChangeNotifier {
  final DatabaseRepository _db = databaseRepositoryInstance;

  List<PackageModel> _packages = [];
  String _selectedInterval = "Monthly"; // Monthly, Quarterly, Yearly
  bool _isLoading = false;
  String? _error;

  List<PackageModel> get packages => _packages;
  String get selectedInterval => _selectedInterval;
  bool get isLoading => _isLoading;
  String? get error => _error;

  List<PackageModel> get packagesForSelectedInterval {
    return _packages.where((p) => p.interval == _selectedInterval).toList();
  }

  Future<void> fetchPackages() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _packages = await _db.getPackages();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void selectInterval(String interval) {
    _selectedInterval = interval;
    notifyListeners();
  }

  // Purchases are executed on the AuthProvider state to update the member tier
  Future<bool> simulatePurchase(String packageTitle) async {
    _isLoading = true;
    notifyListeners();
    // Simulate payment gateway delay
    await Future.delayed(const Duration(milliseconds: 1500));
    _isLoading = false;
    notifyListeners();
    return true;
  }
}
