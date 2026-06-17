import 'package:flutter/material.dart';
import 'config/environment.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'screens/task_screen.dart';
import 'services/local_storage_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Initialize environment (default to local)
  // Change to AppEnvironment.production for production builds
  await Environment.initialize(AppEnvironment.local);
  final token = await LocalStorageService.getToken();
  
  runApp(MyApp(hasToken: token != null && token.isNotEmpty));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, required this.hasToken});

  final bool hasToken;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AI Agent',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: hasToken ? const HomeScreen() : const LoginScreen(),
      routes: {
        '/login': (context) => const LoginScreen(),
        '/home': (context) => const HomeScreen(),
        '/task': (context) => const TaskScreen(),
      },
    );
  }
}
