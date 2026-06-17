import 'package:flutter_dotenv/flutter_dotenv.dart';

enum AppEnvironment { local, production }

class Environment {
  static late AppEnvironment _environment;
  
  static AppEnvironment get environment => _environment;
  
  static String get backendHost {
    final host = dotenv.env['BACKEND_HOST'];
    if (host == null || host.isEmpty) {
      throw Exception('BACKEND_HOST is not defined in environment');
    }
    return host;
  }

  /// Initialize environment based on the provided environment type
  static Future<void> initialize(AppEnvironment env) async {
    _environment = env;
    
    final envFileName = env == AppEnvironment.local 
        ? 'config/.env.local' 
        : 'config/.env.production';
    
    await dotenv.load(fileName: envFileName);
  }

  /// Get the environment name as string
  static String get environmentName {
    return _environment == AppEnvironment.local ? 'local' : 'production';
  }

  /// Check if running in production
  static bool get isProduction => _environment == AppEnvironment.production;

  /// Check if running in local
  static bool get isLocal => _environment == AppEnvironment.local;
}

