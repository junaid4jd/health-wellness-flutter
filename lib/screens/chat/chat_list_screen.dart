import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:health_wellness/core/theme/app_theme.dart';
import 'package:health_wellness/providers/auth_provider.dart';

class ChatListScreen extends StatelessWidget {
  const ChatListScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final user = context
        .watch<AuthProvider>()
        .currentUser;
    final isPatient = user?.role == 'patient';

    return Scaffold(
      appBar: AppBar(
        title: Text(isPatient ? 'My Doctors' : 'My Patients'),
        actions: [
          if (isPatient)
            IconButton(
              icon: const Icon(Icons.search),
              onPressed: () {
                // TODO: Navigate to doctor search
              },
            ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.chat_bubble_outline, size: 80, color: Colors.grey[400]),
            const SizedBox(height: 16),
            const Text(
              'No conversations yet',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Text(
              isPatient
                  ? 'Connect with doctors to start chatting'
                  : 'Wait for patients to connect with you',
              style: TextStyle(color: Colors.grey[600]),
              textAlign: TextAlign.center,
            ),
            if (isPatient) ...[
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () {
                  // TODO: Navigate to doctor search
                },
                icon: const Icon(Icons.add),
                label: const Text('Find Doctors'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}