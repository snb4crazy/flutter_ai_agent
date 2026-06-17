import 'package:flutter/material.dart';
import 'package:ai_agent/services/api_service.dart';
import 'package:ai_agent/services/local_storage_service.dart';

class TaskScreen extends StatefulWidget {
  const TaskScreen({super.key});

  @override
  State<TaskScreen> createState() => _TaskScreenState();
}

class _TaskScreenState extends State<TaskScreen> {
  final _formKey = GlobalKey<FormState>();
  final _taskController = TextEditingController();
  bool _isSubmitting = false;
  String? _responseMessage;

  @override
  void dispose() {
    _taskController.dispose();
    super.dispose();
  }

  Future<void> _submitTask() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isSubmitting = true;
        _responseMessage = null;
      });

      try {
        final token = await LocalStorageService.getToken();
        if (token == null || token.isEmpty) {
          throw const UnauthenticatedApiException(
            'Please login again. Missing auth token.',
          );
        }

        final prompt = _taskController.text.trim();
        final response = await ApiService.createTask(prompt, token);

        await LocalStorageService.appendCreatedTask({
          'prompt': prompt,
          'created_at': DateTime.now().toIso8601String(),
          ...response,
        });

        if (!mounted) {
          return;
        }

        setState(() {
          _isSubmitting = false;
          _responseMessage =
              'Task queued: ${response['task_public_id'] ?? 'created'}';
          _taskController.clear();
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Task submitted successfully!'),
            duration: Duration(seconds: 2),
          ),
        );
      } on UnauthenticatedApiException catch (error) {
        if (!mounted) {
          return;
        }

        setState(() {
          _isSubmitting = false;
          _responseMessage = null;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.message)),
        );

        await LocalStorageService.clearToken();

        if (!mounted) {
          return;
        }

        Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
      } on ApiException catch (error) {
        if (!mounted) {
          return;
        }

        setState(() {
          _isSubmitting = false;
          _responseMessage = null;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.message)),
        );
      } catch (_) {
        if (!mounted) {
          return;
        }

        setState(() {
          _isSubmitting = false;
          _responseMessage = null;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to submit task.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Submit Task'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.assignment,
                size: 80,
                color: Colors.blue,
              ),
              const SizedBox(height: 24),
              const Text(
                'Create a New Task',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Describe what you want the AI agent to do',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 32),
              const Text(
                'Task Description',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _taskController,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'Enter your task here...',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  contentPadding: const EdgeInsets.all(16),
                ),
                maxLines: 6,
                minLines: 4,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a task description';
                  }
                  if (value.length < 10) {
                    return 'Task description must be at least 10 characters';
                  }
                  if (value.length > 5000) {
                    return 'Task description cannot exceed 5000 characters';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 8),
              Text(
                '${_taskController.text.length}/5000 characters',
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isSubmitting ? null : _submitTask,
                  child: _isSubmitting
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                          ),
                        )
                      : const Text(
                          'Submit Task',
                          style: TextStyle(fontSize: 16),
                        ),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  child: const Text('Cancel'),
                ),
              ),
              if (_responseMessage != null) ...[
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.green.shade300),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.check_circle, color: Colors.green.shade700),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          _responseMessage!,
                          style: TextStyle(
                            color: Colors.green.shade700,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

