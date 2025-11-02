import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:health_wellness/core/theme/app_theme.dart';
import 'package:health_wellness/providers/auth_provider.dart';

class SOSScreen extends StatefulWidget {
  const SOSScreen({Key? key}) : super(key: key);

  @override
  State<SOSScreen> createState() => _SOSScreenState();
}

class _SOSScreenState extends State<SOSScreen>
    with SingleTickerProviderStateMixin {
  bool _isPressed = false;
  int _countdown = 3;
  bool _isSending = false;
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _triggerSOS() async {
    setState(() {
      _isPressed = true;
      _countdown = 3;
    });

    _controller.repeat(reverse: true);

    for (int i = 3; i > 0; i--) {
      if (!_isPressed) break;
      setState(() => _countdown = i);
      await Future.delayed(const Duration(seconds: 1));
    }

    _controller.stop();

    if (_isPressed) {
      await _sendSOS();
    }

    setState(() {
      _isPressed = false;
      _countdown = 3;
    });
  }

  Future<void> _sendSOS() async {
    setState(() => _isSending = true);

    try {
      // TODO: Implement actual SOS sending
      await Future.delayed(const Duration(seconds: 2));

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Row(
              children: [
                Icon(Icons.check_circle, color: Colors.white),
                SizedBox(width: 12),
                Text('SOS sent to all emergency contacts!'),
              ],
            ),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to send SOS: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() => _isSending = false);
    }
  }

  void _cancelSOS() {
    setState(() {
      _isPressed = false;
      _countdown = 3;
    });
    _controller.stop();
  }

  @override
  Widget build(BuildContext context) {
    final user = context
        .watch<AuthProvider>()
        .currentUser;
    final hasEmergencyContacts = user?.emergencyContacts?.isNotEmpty ?? false;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Emergency SOS'),
        actions: [
          IconButton(
            icon: const Icon(Icons.contacts),
            onPressed: () {
              // TODO: Navigate to emergency contacts
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Warning Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.orange.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.orange),
            ),
            child: Row(
              children: [
                const Icon(Icons.warning, color: Colors.orange, size: 32),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Emergency Use Only',
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'This will send your location and alert all emergency contacts.',
                        style: TextStyle(color: Colors.grey[700], fontSize: 13),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),

          // SOS Button
          if (!hasEmergencyContacts)
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  const Icon(Icons.error_outline, color: Colors.red, size: 48),
                  const SizedBox(height: 16),
                  const Text(
                    'No Emergency Contacts',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Please add emergency contacts before using SOS',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: () {
                      // TODO: Navigate to add emergency contacts
                    },
                    icon: const Icon(Icons.add),
                    label: const Text('Add Emergency Contacts'),
                  ),
                ],
              ),
            )
          else
            ...[
              Center(
                child: GestureDetector(
                  onLongPress: _isPressed || _isSending ? null : _triggerSOS,
                  onLongPressEnd: (_) => _cancelSOS(),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    width: _isPressed ? 220 : 200,
                    height: _isPressed ? 220 : 200,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [
                          Colors.red.shade600,
                          Colors.red.shade800,
                        ],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.red.withOpacity(0.5),
                          blurRadius: _isPressed ? 30 : 20,
                          spreadRadius: _isPressed ? 10 : 5,
                        ),
                      ],
                    ),
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (_isSending)
                            const CircularProgressIndicator(color: Colors.white)
                          else
                            if (_isPressed) ...[
                              Text(
                                '$_countdown',
                                style: const TextStyle(
                                  fontSize: 72,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              const Text(
                                'Release to cancel',
                                style: TextStyle(
                                    color: Colors.white70, fontSize: 12),
                              ),
                            ] else
                              ...[
                                const Icon(Icons.emergency, size: 64,
                                    color: Colors.white),
                                const SizedBox(height: 8),
                                const Text(
                                  'SOS',
                                  style: TextStyle(
                                    fontSize: 32,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                const Text(
                                  'Hold for 3 seconds',
                                  style: TextStyle(
                                      color: Colors.white70, fontSize: 12),
                                ),
                              ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 48),

              // Instructions
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'How to use SOS',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 12),
                      _InstructionRow(
                        number: '1',
                        text: 'Press and hold the SOS button for 3 seconds',
                      ),
                      _InstructionRow(
                        number: '2',
                        text: 'Your location and emergency alert will be sent',
                      ),
                      _InstructionRow(
                        number: '3',
                        text: 'All emergency contacts will be notified',
                      ),
                      _InstructionRow(
                        number: '4',
                        text: 'Release before 3 seconds to cancel',
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Emergency Contacts List
              const Text(
                'Emergency Contacts',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              if (user?.emergencyContacts != null)
                ...user!.emergencyContacts!.map((contact) =>
                    Card(
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.red.withOpacity(0.1),
                          child: const Icon(Icons.person, color: Colors.red),
                        ),
                        title: Text(contact.name),
                        subtitle: Text(
                            '${contact.relation} • ${contact.phone}'),
                        trailing: IconButton(
                          icon: const Icon(Icons.phone),
                          color: AppTheme.primaryColor,
                          onPressed: () {
                            // TODO: Implement call
                          },
                        ),
                      ),
                    )),
            ],
        ],
      ),
    );
  }
}

class _InstructionRow extends StatelessWidget {
  final String number;
  final String text;

  const _InstructionRow({required this.number, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 12,
            backgroundColor: AppTheme.primaryColor,
            child: Text(
              number,
              style: const TextStyle(color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(text, style: const TextStyle(fontSize: 14)),
          ),
        ],
      ),
    );
  }
}