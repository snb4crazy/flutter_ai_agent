import 'package:ai_agent/config/environment.dart';

/// Central location for all API endpoints
/// Endpoints are constructed using BACKEND_HOST from environment
class ApiEndpoints {
  static const String _apiVersion = '/api/v1';

  // Base URL
  static String get baseUrl => '${Environment.backendHost}$_apiVersion';

  // Auth endpoints
  static String get authToken => '$baseUrl/auth/token';
  static String get logout => '$baseUrl/auth/logout';

  // Backward-compatible alias if older call sites use `login`.
  static String get login => authToken;

  // Task endpoints
  static String get tasks => '$baseUrl/tasks';
  static String taskDetail(String taskId) => '$baseUrl/tasks/$taskId';
  static String get taskCreate => '$baseUrl/tasks';
  static String get taskList => '$baseUrl/tasks';
  static String taskUpdate(String taskId) => '$baseUrl/tasks/$taskId';
  static String taskDelete(String taskId) => '$baseUrl/tasks/$taskId';
}

