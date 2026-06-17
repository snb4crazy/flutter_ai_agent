import 'dart:convert';

import 'package:http/http.dart' as http;

import '../constants/api_endpoints.dart';

// This service file is a placeholder for backend API integration.
// It uses environment-based configuration for different deployments.

class ApiService {
  static String get baseUrl => ApiEndpoints.baseUrl;

  static const Map<String, String> _jsonHeaders = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  /// Login user with email and password
  /// Returns access token on success.
  static Future<String> login(
    String email,
    String password, {
    String deviceName = 'flutter',
  }) async {
    final response = await http.post(
      Uri.parse(ApiEndpoints.authToken),
      headers: _jsonHeaders,
      body: jsonEncode({
        'email': email,
        'password': password,
        'device_name': deviceName,
      }),
    );

    final body = _ensureSuccess(response);

    final accessToken = body['access_token'] as String?;
    if (accessToken == null || accessToken.isEmpty) {
      throw ApiException('Missing access_token in login response.');
    }

    return accessToken;
  }

  /// Logout user
  static Future<void> logout(String token) async {
    final response = await http.post(
      Uri.parse(ApiEndpoints.logout),
      headers: _authHeaders(token),
    );

    _ensureSuccess(response);
  }

  /// Create a new task
  /// Requires authentication token
  static Future<Map<String, dynamic>> createTask(
    String prompt,
    String token, {
    String type = 'chat.completion',
    String source = 'flutter',
  }) async {
    final response = await http.post(
      Uri.parse(ApiEndpoints.taskCreate),
      headers: _authHeaders(token),
      body: jsonEncode({
        'type': type,
        'input': {'prompt': prompt},
        'meta': {'source': source},
      }),
    );

    final body = _ensureSuccess(response);

    return body;
  }

  /// Get a single task by ID
  /// Requires authentication token
  static Future<Map<String, dynamic>> getTask(String taskId, String token) async {
    final response = await http.get(
      Uri.parse(ApiEndpoints.taskDetail(taskId)),
      headers: _authHeaders(token),
    );

    final body = _ensureSuccess(response);

    return body;
  }

  /// Fetch list of user tasks
  /// Requires authentication token
  static Future<List<Map<String, dynamic>>> listTasks(String token) async {
    final response = await http.get(
      Uri.parse(ApiEndpoints.taskList),
      headers: _authHeaders(token),
    );

    final body = _ensureSuccess(response);
    final tasks = body['tasks'] ?? body['data'];

    if (tasks is List) {
      return tasks
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    }

    throw ApiException('Unexpected tasks response format.');
  }

  /// Update an existing task
  /// Requires authentication token
  static Future<void> updateTask(
    String taskId,
    String prompt,
    String token,
  ) async {
    final response = await http.put(
      Uri.parse(ApiEndpoints.taskUpdate(taskId)),
      headers: _authHeaders(token),
      body: jsonEncode({
        'input': {'prompt': prompt},
      }),
    );

    _ensureSuccess(response);
  }

  /// Delete a task
  /// Requires authentication token
  static Future<void> deleteTask(String taskId, String token) async {
    final response = await http.delete(
      Uri.parse(ApiEndpoints.taskDelete(taskId)),
      headers: _authHeaders(token),
    );

    _ensureSuccess(response);
  }

  static Map<String, String> _authHeaders(String token) {
    return {
      ..._jsonHeaders,
      'Authorization': 'Bearer $token',
    };
  }

  static Map<String, dynamic> _decodeObject(String body) {
    if (body.isEmpty) {
      return <String, dynamic>{};
    }

    final decoded = jsonDecode(body);
    if (decoded is Map<String, dynamic>) {
      return decoded;
    }
    return <String, dynamic>{'data': decoded};
  }

  static Map<String, dynamic> _ensureSuccess(http.Response response) {
    final body = _decodeObject(response.body);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return body;
    }

    final message = _extractErrorMessage(body, response.body);
    final code = _extractErrorCode(body);

    if (response.statusCode == 401 || code == 'UNAUTHENTICATED') {
      throw UnauthenticatedApiException(
        message,
        statusCode: response.statusCode,
        errorCode: code,
      );
    }

    throw ApiException(
      message,
      statusCode: response.statusCode,
      errorCode: code,
    );
  }

  static String? _extractErrorCode(Map<String, dynamic> body) {
    final nestedError = body['error'];
    if (nestedError is Map<String, dynamic>) {
      final nestedCode = nestedError['code'];
      if (nestedCode is String && nestedCode.isNotEmpty) {
        return nestedCode;
      }
    }

    final code = body['code'];
    if (code is String && code.isNotEmpty) {
      return code;
    }

    return null;
  }

  static String _extractErrorMessage(Map<String, dynamic> body, String fallback) {
    final nestedError = body['error'];
    if (nestedError is Map<String, dynamic>) {
      final nestedMessage = nestedError['message'];
      if (nestedMessage is String && nestedMessage.isNotEmpty) {
        return nestedMessage;
      }
    }

    final message = body['message'];
    if (message is String && message.isNotEmpty) {
      return message;
    }

    final errors = body['errors'];
    if (errors is Map<String, dynamic> && errors.isNotEmpty) {
      return errors.values.first.toString();
    }

    return fallback.isEmpty ? 'Request failed.' : fallback;
  }
}

class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode, this.errorCode});

  final String message;
  final int? statusCode;
  final String? errorCode;

  @override
  String toString() => 'ApiException: $message';
}

class UnauthenticatedApiException extends ApiException {
  const UnauthenticatedApiException(
    super.message, {
    super.statusCode,
    super.errorCode,
  });
}



