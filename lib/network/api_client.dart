import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiClient {
  // For Windows app (running on same PC as Go):
  static const String baseUrl = 'http://localhost:8080';

  // If you test on Android emulator later, change to:
  // static const String baseUrl = 'http://10.0.2.2:8080';

  Future<Map<String, dynamic>> postJson(
      String path, Map<String, dynamic> body) async {
    final uri = Uri.parse('$baseUrl$path');
    print('POST -> $uri');
    print('Body: $body');

    final res = await http.post(
      uri,
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode(body),
    );

    print('Response status: ${res.statusCode}');
    print('Response body: ${res.body}');

    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception('POST $path failed: ${res.statusCode} ${res.body}');
    }

    if (res.body.isEmpty) {
      return {};
    }
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> putJson(
      String path, Map<String, dynamic> body) async {
    final uri = Uri.parse('$baseUrl$path');
    print('PUT -> $uri');
    print('Body: $body');

    final res = await http.put(
      uri,
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode(body),
    );

    print('Response status: ${res.statusCode}');
    print('Response body: ${res.body}');

    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception('PUT $path failed: ${res.statusCode} ${res.body}');
    }

    if (res.body.isEmpty) {
      return {};
    }
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  // 👇 NEW: generic GET helper
Future<dynamic> getJson(String path) async {
  final uri = Uri.parse('$baseUrl$path');
  print('GET -> $uri');

  final res = await http.get(uri);

  print('Response status: ${res.statusCode}');
  print('Response body: ${res.body}');

  if (res.statusCode < 200 || res.statusCode >= 300) {
    throw Exception('GET $path failed: ${res.statusCode} ${res.body}');
  }

  if (res.body.isEmpty) return null;
  return jsonDecode(res.body);
}

}
