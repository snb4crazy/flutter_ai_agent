# Environment Configuration Guide

## Overview

The app now supports multiple environment configurations using `flutter_dotenv`. Currently configured environments are:

- **local**: Development environment using local backend
- **production**: Production environment using live backend

## Environment Files

### `.env.local`
```
BACKEND_HOST=http://localhost:8000
```
Used during development. Connect to your local Laravel backend.

### `.env.production`
```
BACKEND_HOST=https://api.your-domain.com
```
Used for production builds. Update with your actual production domain.

## Switching Environments

### Development (Local)

In `lib/main.dart`:
```dart
void main() async {
  await Environment.initialize(AppEnvironment.local);
  runApp(const MyApp());
}
```

Then run:
```bash
flutter run
```

### Production Build

In `lib/main.dart`:
```dart
void main() async {
  await Environment.initialize(AppEnvironment.production);
  runApp(const MyApp());
}
```

Or use build flavors for automatic switching (see Advanced section below).

## Using Environment Variables in Code

```dart
import 'config/environment.dart';

// Get the backend URL
String apiUrl = Environment.backendHost;  // e.g., "http://localhost:8000"

// Check current environment
if (Environment.isProduction) {
  // Production-only code
}

if (Environment.isLocal) {
  // Development-only code
}

// Get environment name
String envName = Environment.environmentName;  // "local" or "production"
```

## In API Service

The `ApiService` automatically uses the configured environment:

```dart
// Example: This will use the BACKEND_HOST from the active environment
String fullUrl = ApiService.baseUrl;  // e.g., "http://localhost:8000/api"
```

## Advanced: Using Build Flavors (Optional)

For automatic environment switching based on build flavor, you can use Flutter's flavor system:

### 1. Define flavors in `pubspec.yaml`:

```yaml
flutter:
  # Define build flavors
  flavors:
    development:
      env: .env.local
    production:
      env: .env.production
```

### 2. Build with flavor:

```bash
# Development build
flutter run --flavor development

# Production build (iOS)
flutter run --flavor production -t lib/main_prod.dart

# Production build (Android)
flutter build apk --flavor production
```

### 3. Main files can be split:

```
lib/
├── main.dart          # Development entry point
├── main_prod.dart     # Production entry point
└── config/
    └── environment.dart
```

## Important Notes

⚠️ **Do NOT commit actual production secrets to version control!**

Instead:
1. Add `.env.production` to `.gitignore` in production
2. Load production env vars from environment variables or secure CI/CD system
3. Use CI/CD secrets management for sensitive data

```bash
# .gitignore
.env.production
```

## Testing Environment Configuration

Create a test to verify environment loading:

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:ai_agent/config/environment.dart';

void main() {
  group('Environment Configuration', () {
    test('Local environment loads correct host', () async {
      await Environment.initialize(AppEnvironment.local);
      expect(Environment.backendHost, contains('localhost'));
    });

    test('Production environment loads correct host', () async {
      await Environment.initialize(AppEnvironment.production);
      expect(Environment.backendHost, contains('api.'));
    });
  });
}
```

## Adding More Variables

To add more environment variables:

1. Add to `.env.local`:
```
BACKEND_HOST=http://localhost:8000
API_KEY=your-dev-api-key
TIMEOUT=30
```

2. Add to `.env.production`:
```
BACKEND_HOST=https://api.your-domain.com
API_KEY=your-prod-api-key
TIMEOUT=60
```

3. Access in code:
```dart
String apiKey = dotenv.env['API_KEY'] ?? '';
int timeout = int.parse(dotenv.env['TIMEOUT'] ?? '30');
```

Or add convenience getters to `Environment` class:
```dart
static String get apiKey => dotenv.env['API_KEY'] ?? '';
static int get timeout => int.parse(dotenv.env['TIMEOUT'] ?? '30');
```

---

**Environment configuration is now ready!** 🚀

