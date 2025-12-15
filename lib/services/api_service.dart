import 'dart:convert';
import 'package:http/http.dart' as http;
import 'storage_service.dart';

class ApiService {
  static const String baseUrl = 'http://127.0.0.1:8000/api';
  final StorageService _storage = StorageService();

  Future<Map<String, String>> _getHeaders({bool requiresAuth = true}) async {
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    if (requiresAuth) {
      final token = await _storage.getToken();
      if (token != null) {
        headers['Authorization'] = 'Bearer $token';
      }
    }

    return headers;
  }

  Future<Map<String, dynamic>> login(String email, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/login/parent'),
      headers: await _getHeaders(requiresAuth: false),
      body: jsonEncode({
        'email': email,
        'password': password,
      }),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception(jsonDecode(response.body)['message'] ?? 'Login failed');
    }
  }

  Future<Map<String, dynamic>> register(Map<String, dynamic> data) async {
    final response = await http.post(
      Uri.parse('$baseUrl/register/parent'),
      headers: await _getHeaders(requiresAuth: false),
      body: jsonEncode(data),
    );

    if (response.statusCode == 201) {
      return jsonDecode(response.body);
    } else {
      throw Exception(jsonDecode(response.body)['message'] ?? 'Registration failed');
    }
  }

  Future<void> logout() async {
    final response = await http.post(
      Uri.parse('$baseUrl/logout'),
      headers: await _getHeaders(),
    );


    if (response.statusCode != 200) {
      throw Exception('Logout failed');
    }
  }

  Future<Map<String, dynamic>> getMe() async {
    final response = await http.get(
      Uri.parse('$baseUrl/me'),
      headers: await _getHeaders(),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to get user data');
    }
  }


  Future<List<dynamic>> getChildren() async {
    final response = await http.get(
      Uri.parse('$baseUrl/parent/children'),
      headers: await _getHeaders(),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to fetch children');
    }
  }

  Future<Map<String, dynamic>> getChild(int id) async {
    final response = await http.get(
      Uri.parse('$baseUrl/parent/children/$id'),
      headers: await _getHeaders(),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to fetch child');
    }
  }

  Future<Map<String, dynamic>> addChild(Map<String, dynamic> data) async {
  try {
    print('=== ADD CHILD REQUEST ===');
    print('URL: $baseUrl/parent/children');
    print('Data: $data');
    
    final headers = await _getHeaders();
    print('Headers: $headers');
    
    final response = await http.post(
      Uri.parse('$baseUrl/parent/children'),
      headers: headers,
      body: jsonEncode(data),
    );

    print('=== ADD CHILD RESPONSE ===');
    print('Status Code: ${response.statusCode}');
    print('Response Body: ${response.body}');

    if (response.statusCode == 201) {
      return jsonDecode(response.body);
    } else if (response.statusCode == 422) {

      final errorBody = jsonDecode(response.body);
      

      if (errorBody.containsKey('errors')) {
        final errors = errorBody['errors'] as Map<String, dynamic>;
        final errorMessages = errors.entries
            .map((e) => '${e.key}: ${e.value is List ? (e.value as List).join(', ') : e.value}')
            .join('\n');
        throw Exception('Validation failed:\n$errorMessages');
      }
      
      throw Exception(errorBody['message'] ?? 'Validation failed');
    } else {
      final errorBody = jsonDecode(response.body);
      throw Exception(errorBody['message'] ?? 'Failed to add child');
    }
  } catch (e) {
    print('=== ADD CHILD ERROR ===');
    print('Error: $e');
    rethrow;
  }
}


  Future<Map<String, dynamic>> updateChild(int id, Map<String, dynamic> data) async {
    final response = await http.put(
      Uri.parse('$baseUrl/parent/children/$id'),
      headers: await _getHeaders(),
      body: jsonEncode(data),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to update child');
    }
  }


  Future<List<dynamic>> getVaccinationSchedules(int childId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/parent/children/$childId/schedules'),
      headers: await _getHeaders(),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to fetch schedules');
    }
  }

  Future<Map<String, dynamic>> getVaccinationHistory(int childId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/parent/children/$childId/vaccination-history'),
      headers: await _getHeaders(),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to fetch vaccination history');
    }
  }

  Future<List<dynamic>> getUpcomingVaccinations(int childId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/parent/children/$childId/upcoming-vaccinations'),
      headers: await _getHeaders(),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to fetch upcoming vaccinations');
    }
  }

  Future<List<dynamic>> getMissedVaccinations(int childId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/parent/children/$childId/missed-vaccinations'),
      headers: await _getHeaders(),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to fetch missed vaccinations');
    }
  }


  Future<List<dynamic>> getGrowthRecords(int childId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/parent/children/$childId/growth-records'),
      headers: await _getHeaders(),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to fetch growth records');
    }
  }

  Future<List<dynamic>> getNotifications() async {
    final response = await http.get(
      Uri.parse('$baseUrl/parent/notifications'),
      headers: await _getHeaders(),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to fetch notifications');
    }
  }

  Future<List<dynamic>> getUnreadNotifications() async {
    final response = await http.get(
      Uri.parse('$baseUrl/parent/notifications/unread'),
      headers: await _getHeaders(),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to fetch unread notifications');
    }
  }

  Future<void> markNotificationAsRead(int id) async {
    final response = await http.patch(
      Uri.parse('$baseUrl/parent/notifications/$id/read'),
      headers: await _getHeaders(),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to mark notification as read');
    }
  }

  Future<void> markAllNotificationsAsRead() async {
    final response = await http.post(
      Uri.parse('$baseUrl/parent/notifications/mark-all-read'),
      headers: await _getHeaders(),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to mark all notifications as read');
    }
  }

  Future<http.Response> downloadVaccinationHistory(int childId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/parent/children/$childId/download/vaccination-history'),
      headers: await _getHeaders(),
    );

    if (response.statusCode == 200) {
      return response;
    } else {
      throw Exception('Failed to download vaccination history');
    }
  }

  Future<http.Response> downloadGrowthChart(int childId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/parent/children/$childId/download/growth-chart'),
      headers: await _getHeaders(),
    );

    if (response.statusCode == 200) {
      return response;
    } else {
      throw Exception('Failed to download growth chart');
    }
  }

  Future<http.Response> downloadCompleteRecord(int childId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/parent/children/$childId/download/complete-record'),
      headers: await _getHeaders(),
    );

    if (response.statusCode == 200) {
      return response;
    } else {
      throw Exception('Failed to download complete record');
    }
  }
}