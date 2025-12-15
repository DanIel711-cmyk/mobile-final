import 'package:flutter/foundation.dart';
import '../services/api_service.dart';
import '../models/vaccination_schedule_model.dart';

class VaccinationProvider with ChangeNotifier {
  final ApiService _apiService;

  List<VaccinationScheduleModel> _schedules = [];
  List<VaccinationScheduleModel> _upcomingVaccinations = [];
  List<VaccinationScheduleModel> _missedVaccinations = [];
  Map<String, dynamic>? _vaccinationHistory;
  bool _isLoading = false;
  String? _error;

  VaccinationProvider({required ApiService apiService}) : _apiService = apiService;

  List<VaccinationScheduleModel> get schedules => _schedules;
  List<VaccinationScheduleModel> get upcomingVaccinations => _upcomingVaccinations;
  List<VaccinationScheduleModel> get missedVaccinations => _missedVaccinations;
  Map<String, dynamic>? get vaccinationHistory => _vaccinationHistory;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchSchedules(int childId) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final response = await _apiService.getVaccinationSchedules(childId);
      _schedules = response.map((json) => VaccinationScheduleModel.fromJson(json)).toList();

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchVaccinationHistory(int childId) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      _vaccinationHistory = await _apiService.getVaccinationHistory(childId);

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchUpcomingVaccinations(int childId) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final response = await _apiService.getUpcomingVaccinations(childId);
      _upcomingVaccinations = response.map((json) => VaccinationScheduleModel.fromJson(json)).toList();

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchMissedVaccinations(int childId) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final response = await _apiService.getMissedVaccinations(childId);
      _missedVaccinations = response.map((json) => VaccinationScheduleModel.fromJson(json)).toList();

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
