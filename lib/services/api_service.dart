import 'dart:convert';
import 'package:ai_et_concierge/models/auth_response.dart';
import 'package:ai_et_concierge/models/session_item.dart';
import 'package:ai_et_concierge/services/storage_service.dart';
import 'package:http/http.dart' as http;

class ApiService {
  // Change this when you deploy backend
  static const String baseUrl = 'http://127.0.0.1:8000';

  static Map<String, String> get _jsonHeaders => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      };

  static Future<Map<String, String>> _authHeaders() async {
    final token = await StorageService.getToken();
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  static Future<AuthResponse> signup({
    required String fullName,
    required String email,
    required String password,
  }) async {
    final res = await http.post(
      Uri.parse('$baseUrl/api/auth/signup'),
      headers: _jsonHeaders,
      body: jsonEncode({
        'full_name': fullName,
        'email': email,
        'password': password,
      }),
    );

    if (res.statusCode != 200) {
      final body = jsonDecode(res.body);
      throw Exception(body['detail'] ?? 'Signup failed');
    }

    return AuthResponse.fromJson(jsonDecode(res.body));
  }

  static Future<AuthResponse> login({
    required String email,
    required String password,
  }) async {
    final res = await http.post(
      Uri.parse('$baseUrl/api/auth/login'),
      headers: _jsonHeaders,
      body: jsonEncode({
        'email': email,
        'password': password,
      }),
    );

    if (res.statusCode != 200) {
      final body = jsonDecode(res.body);
      throw Exception(body['detail'] ?? 'Login failed');
    }

    return AuthResponse.fromJson(jsonDecode(res.body));
  }

  static Future<List<SessionItem>> getSessions() async {
    final headers = await _authHeaders();

    final res = await http.get(
      Uri.parse('$baseUrl/api/history/sessions'),
      headers: headers,
    );

    if (res.statusCode != 200) {
      throw Exception('Could not load sessions');
    }

    final list = jsonDecode(res.body) as List;
    return list.map((e) => SessionItem.fromJson(e)).toList();
  }

  static Future<Map<String, dynamic>> getSessionDetail(String sessionId) async {
    final headers = await _authHeaders();

    final res = await http.get(
      Uri.parse('$baseUrl/api/history/sessions/$sessionId'),
      headers: headers,
    );

    if (res.statusCode != 200) {
      throw Exception('Could not load session');
    }

    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  static Future<List<dynamic>> getCatalog() async {
    final res = await http.get(
      Uri.parse('$baseUrl/api/catalog'),
      headers: _jsonHeaders,
    );

    if (res.statusCode != 200) {
      throw Exception('Could not load catalog');
    }

    final body = jsonDecode(res.body) as Map<String, dynamic>;
    return body['products'] as List<dynamic>;
  }

  static Future<Map<String, dynamic>> sendChat({
    required List<Map<String, dynamic>> conversationHistory,
    required String currentMessage,
    String? sessionId,
    bool stream = false,
  }) async {
    final headers = await _authHeaders();

    final res = await http.post(
      Uri.parse('$baseUrl/api/chat'),
      headers: headers,
      body: jsonEncode({
        'conversation_history': conversationHistory,
        'current_message': currentMessage,
        'session_id': sessionId,
        'stream': stream,
      }),
    );

    if (res.statusCode != 200) {
      final body = jsonDecode(res.body);
      throw Exception(body['detail'] ?? 'Chat failed');
    }

    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  static Future<void> resetConversation() async {
    await http.post(
      Uri.parse('$baseUrl/api/reset'),
      headers: _jsonHeaders,
    );
  }
}