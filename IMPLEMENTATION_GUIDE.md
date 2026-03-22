# AI Agent Frontend - Flutter App

A Flutter application with 3 screens for your AI agent system with Laravel backend.

## Screens

### 1. **Login Screen** (`lib/screens/login_screen.dart`)
- Email and password input fields
- Form validation (email format, password length)
- Loading state during authentication
- Redirects to home screen on successful login

### 2. **Home Screen** (`lib/screens/home_screen.dart`)
- Welcome message with user email
- Recent tasks placeholder (ready for backend integration)
- "Create New Task" button to navigate to task screen
- Logout button to return to login

### 3. **Task Screen** (`lib/screens/task_screen.dart`)
- Text input for task description (4-6 lines, max 5000 characters)
- Character counter
- Form validation
- Submit and cancel buttons
- Success confirmation message

## Project Structure

```
lib/
├── main.dart                 # App entry point and routing
├── screens/
│   ├── login_screen.dart    # Login screen
│   ├── home_screen.dart     # Home/dashboard screen
│   └── task_screen.dart     # Task submission screen
└── services/
    └── api_service.dart     # API integration (stub/template)
```

## Next Steps - Backend Integration

### 1. Install HTTP Package
```bash
flutter pub add http
```

### 2. Update `api_service.dart`

Replace the stub methods with actual HTTP calls:

```dart
import 'package:http/http.dart' as http;
import 'dart:convert';

class ApiService {
  static const String baseUrl = 'https://your-laravel-api.com/api';

  static Future<String> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email,
          'password': password,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['token']; // Store this token in SharedPreferences
      } else {
        throw Exception('Login failed');
      }
    } catch (e) {
      rethrow;
    }
  }

  static Future<String> submitTask(String taskDescription, String token) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/tasks'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'description': taskDescription,
        }),
      );

      if (response.statusCode == 201) {
        final data = jsonDecode(response.body);
        return data['task_id'];
      } else {
        throw Exception('Failed to submit task');
      }
    } catch (e) {
      rethrow;
    }
  }

  // Implement getTasks and logout similarly...
}
```

### 3. Update Screen Files

**In `login_screen.dart`**, replace the placeholder login:
```dart
void _login() async {
  if (_formKey.currentState!.validate()) {
    setState(() => _isLoading = true);
    try {
      final token = await ApiService.login(
        _emailController.text,
        _passwordController.text,
      );
      // Save token (use SharedPreferences or your state management)
      if (mounted) {
        Navigator.of(context).pushReplacementNamed('/home');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Login failed: $e')),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }
}
```

**In `task_screen.dart`**, replace the placeholder submission:
```dart
void _submitTask() async {
  if (_formKey.currentState!.validate()) {
    setState(() => _isSubmitting = true);
    try {
      final token = 'user_token'; // Get from storage/state
      await ApiService.submitTask(_taskController.text, token);
      _taskController.clear();
      // Show success message...
    } catch (e) {
      // Show error message...
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }
}
```

### 4. State Management (Optional)

For a production app, consider using:
- **Provider** - Simple and lightweight
- **Riverpod** - Enhanced Provider with better DX
- **GetX** - All-in-one solution
- **BLoC** - For larger apps

### 5. Token Storage

For storing authentication tokens, add:
```bash
flutter pub add shared_preferences
```

Then create a simple auth manager:
```dart
import 'package:shared_preferences/shared_preferences.dart';

class AuthManager {
  static const String _tokenKey = 'auth_token';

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
}
```

## Running the App

```bash
# Development
flutter run

# iOS
flutter run -d ios

# Android
flutter run -d android

# Web
flutter run -d chrome
```

## Testing

The app includes basic form validation. Add tests with:
```bash
flutter pub add dev:flutter_test
```

## Environment Configuration

For different API endpoints (dev, staging, prod), create a config file:
```dart
// lib/config/environment.dart
class Environment {
  static const String dev = 'https://dev-api.example.com/api';
  static const String staging = 'https://staging-api.example.com/api';
  static const String prod = 'https://api.example.com/api';
}
```

---

**Ready to build!** 🚀

