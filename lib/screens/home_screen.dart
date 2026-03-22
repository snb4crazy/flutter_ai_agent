import 'package:flutter/material.dart';
import 'package:ai_agent/services/local_storage_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // TODO: Replace with actual user data from backend
  final String _userEmail = 'user@example.com';
  List<Map<String, dynamic>> _createdTasks = <Map<String, dynamic>>[];

  @override
  void initState() {
    super.initState();
    _loadCreatedTasks();
  }

  Future<void> _loadCreatedTasks() async {
    final tasks = await LocalStorageService.getCreatedTasks();
    if (!mounted) {
      return;
    }

    setState(() {
      _createdTasks = tasks;
    });
  }
  
  Future<void> _logout() async {
    await LocalStorageService.clearToken();
    Navigator.of(context).pushReplacementNamed('/login');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Agent Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _logout,
          ),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.home,
                size: 100,
                color: Colors.blue,
              ),
              const SizedBox(height: 32),
              const Text(
                'Welcome Back!',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                _userEmail,
                style: const TextStyle(
                  fontSize: 16,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 48),
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.of(context).pushNamed('/task');
                },
                icon: const Icon(Icons.send),
                label: const Text('Create New Task'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 16,
                  ),
                ),
              ),
              const SizedBox(height: 48),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.blue.shade200),
                ),
                child: Column(
                  children: [
                    const Text(
                      'Recent Tasks',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (_createdTasks.isEmpty)
                      const Text(
                        'No tasks yet. Create one to get started!',
                        style: TextStyle(
                          color: Colors.grey,
                        ),
                      )
                    else
                      ..._createdTasks.take(3).map(
                        (task) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            children: [
                              const Icon(Icons.task_alt, size: 16),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  (task['prompt'] as String?) ??
                                      (task['task_public_id'] as String?) ??
                                      'Task created',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}