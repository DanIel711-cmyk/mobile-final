import 'package:flutter/foundation.dart';
import '../services/api_service.dart';
import '../models/growth_record_model.dart';

class GrowthProvider with ChangeNotifier {
  final ApiService _apiService;

  List<GrowthRecordModel> _growthRecords = [];
  bool _isLoading = false;
  String? _error;

  GrowthProvider({required ApiService apiService}) : _apiService = apiService;

  List<GrowthRecordModel> get growthRecords => _growthRecords;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchGrowthRecords(int childId) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final response = await _apiService.getGrowthRecords(childId);
      _growthRecords = response.map((json) => GrowthRecordModel.fromJson(json)).toList();

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}