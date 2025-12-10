import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/user_provider.dart';

/// Debug screen to test API and show detailed errors
class DebugScreen extends StatefulWidget {
  const DebugScreen({super.key});

  @override
  State<DebugScreen> createState() => _DebugScreenState();
}

class _DebugScreenState extends State<DebugScreen> {
  String _debugInfo = 'Tap button to test API';

  Future<void> _testApi() async {
    setState(() {
      _debugInfo = 'Testing API...';
    });

    try {
      final userProvider = context.read<UserProvider>();
      await userProvider.fetchUsers();
      
      if (userProvider.hasError) {
        setState(() {
          _debugInfo = 'ERROR:\n${userProvider.errorMessage}';
        });
      } else {
        setState(() {
          _debugInfo = 'SUCCESS!\n'
              'Total users: ${userProvider.allUsers.length}\n'
              'Displayed users: ${userProvider.displayedUsers.length}\n'
              'Blocked: ${userProvider.blockedUsers.length}\n'
              'Unblocked: ${userProvider.unblockedUsers.length}';
        });
      }
    } catch (e) {
      setState(() {
        _debugInfo = 'EXCEPTION:\n$e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('API Debug'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ElevatedButton(
              onPressed: _testApi,
              child: const Text('Test API'),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: SingleChildScrollView(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    _debugInfo,
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'API URL:\nhttps://69391cabc8d59937aa068757.mockapi.io/users',
              style: TextStyle(fontSize: 10, fontFamily: 'monospace'),
            ),
          ],
        ),
      ),
    );
  }
}
