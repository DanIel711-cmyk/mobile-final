import 'package:flutter/foundation.dart';
import '../services/api_service.dart';
import '../models/child_model.dart';

class ChildProvider with ChangeNotifier {
  final ApiService _apiService;

  List<ChildModel> _children = [];
  ChildModel? _selectedChild;
  bool _isLoading = false;
  String? _error;

  ChildProvider({required ApiService apiService}) : _apiService = apiService;

  List<ChildModel> get children => _children;
  ChildModel? get selectedChild => _selectedChild;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchChildren() async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final response = await _apiService.getChildren();
      _children = response.map((json) => ChildModel.fromJson(json)).toList();

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchChild(int id) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final response = await _apiService.getChild(id);
      _selectedChild = ChildModel.fromJson(response);

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addChild(Map<String, dynamic> data) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final response = await _apiService.addChild(data);
      final newChild = ChildModel.fromJson(response['data']);
      _children.add(newChild);

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateChild(int id, Map<String, dynamic> data) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final response = await _apiService.updateChild(id, data);
      final updatedChild = ChildModel.fromJson(response['data']);
      
      final index = _children.indexWhere((c) => c.id == id);
      if (index != -1) {
        _children[index] = updatedChild;
      }

      if (_selectedChild?.id == id) {
        _selectedChild = updatedChild;
      }

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  void selectChild(ChildModel child) {
    _selectedChild = child;
    notifyListeners();
  }

  void clearSelectedChild() {
    _selectedChild = null;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
