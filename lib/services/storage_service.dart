import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'dart:convert';

class StorageService {
  static final StorageService _instance = StorageService._internal();
  factory StorageService() => _instance;
  StorageService._internal();

  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();
  SharedPreferences? _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }


  Future<void> saveToken(String token) async {
    await _secureStorage.write(key: 'auth_token', value: token);
  }

  Future<String?> getToken() async {
    return await _secureStorage.read(key: 'auth_token');
  }

  Future<void> deleteToken() async {
    await _secureStorage.delete(key: 'auth_token');
  }


  Future<void> saveUser(Map<String, dynamic> user) async {
    await _prefs?.setString('user_data', jsonEncode(user));
  }

  Map<String, dynamic>? getUser() {
    final userData = _prefs?.getString('user_data');
    if (userData != null) {
      return jsonDecode(userData);
    }
    return null;
  }

  Future<void> deleteUser() async {
    await _prefs?.remove('user_data');
  }


  Future<void> clearAll() async {
    await deleteToken();
    await deleteUser();
    await _prefs?.clear();
  }


  Future<void> setRememberMe(bool value) async {
    await _prefs?.setBool('remember_me', value);
  }

  bool getRememberMe() {
    return _prefs?.getBool('remember_me') ?? false;
  }


  Future<void> saveLastEmail(String email) async {
    await _prefs?.setString('last_email', email);
  }

  String? getLastEmail() {
    return _prefs?.getString('last_email');
  }
}
