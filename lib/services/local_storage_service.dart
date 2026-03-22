import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class LocalStorageService {
  static const String _tokenKey = 'auth_token';
  static const String _createdTasksKey = 'created_tasks';

  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  static Future<void> clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
  }

  static Future<List<Map<String, dynamic>>> getCreatedTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getStringList(_createdTasksKey) ?? <String>[];

    return stored
        .map((jsonItem) => jsonDecode(jsonItem))
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  static Future<void> appendCreatedTask(Map<String, dynamic> task) async {
    final prefs = await SharedPreferences.getInstance();
    final existing = prefs.getStringList(_createdTasksKey) ?? <String>[];

    final next = <String>[jsonEncode(task), ...existing];
    await prefs.setStringList(_createdTasksKey, next);
  }

  static Future<void> clearCreatedTasks() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_createdTasksKey);
  }
}

