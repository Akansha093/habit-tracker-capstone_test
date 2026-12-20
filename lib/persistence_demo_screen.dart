import 'package:flutter/material.dart';
import 'local_storage_service.dart';

class PersistenceDemoScreen extends StatefulWidget {
  const PersistenceDemoScreen({super.key});

  @override
  State<PersistenceDemoScreen> createState() => _PersistenceDemoScreenState();
}

class _PersistenceDemoScreenState extends State<PersistenceDemoScreen> {
  // 1. State fields
  Map<String, dynamic>? _profile;
  List<String> _actions = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPersistedData();
  }

  // 2. Load saved data from SharedPreferences
  Future<void> _loadPersistedData() async {
    final profile = await LocalStorageService.getUserProfile();
    final actions = await LocalStorageService.getUserActions();
    if (!mounted) return;
    setState(() {
      _profile = profile;
      _actions = actions;
      _isLoading = false;
    });
  }

  // Optional: quick test buttons to populate local storage
  Future<void> _saveSampleData() async {
    await LocalStorageService.saveUserProfile({'name': 'testuser'});
    await LocalStorageService.saveUserAction('Gym');
    await _loadPersistedData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Local Storage Check')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 3. Conditional rendering for profile
                  _profile == null
                      ? const Text('No profile saved yet.')
                      : Text('User: ${_profile!['name'] ?? 'testuser'}'),
                  const SizedBox(height: 16),

                  // 3. Conditional rendering for actions
                  _actions.isEmpty
                      ? const Text('No actions stored yet.')
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: _actions.map((a) => Text(a)).toList(),
                        ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: _saveSampleData,
                    child: const Text('Save Sample Profile & Action'),
                  ),
                ],
              ),
      ),
    );
  }
}