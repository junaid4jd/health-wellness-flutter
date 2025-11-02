import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:health_wellness/core/theme/app_theme.dart';
import 'package:health_wellness/providers/health_provider.dart';
import 'package:health_wellness/providers/auth_provider.dart';
import 'package:health_wellness/models/health_reading_model.dart';

class AddBPScreen extends StatefulWidget {
  const AddBPScreen({Key? key}) : super(key: key);

  @override
  State<AddBPScreen> createState() => _AddBPScreenState();
}

class _AddBPScreenState extends State<AddBPScreen> {
  final _formKey = GlobalKey<FormState>();
  final _systolicController = TextEditingController();
  final _diastolicController = TextEditingController();
  final _pulseController = TextEditingController();
  final _noteController = TextEditingController();

  DateTime _dateTime = DateTime.now();
  String _context = 'Morning';
  bool _isLoading = false;

  final List<String> _contexts = [
    'Morning',
    'After Meal',
    'Before Meal',
    'Evening',
    'Before Sleep',
    'After Exercise',
  ];

  @override
  void dispose() {
    _systolicController.dispose();
    _diastolicController.dispose();
    _pulseController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  String _calculateSeverity(int systolic, int diastolic) {
    if (systolic >= 180 || diastolic >= 120) return 'danger';
    if (systolic >= 140 || diastolic >= 90) return 'warning';
    if (systolic < 90 || diastolic < 60) return 'warning';
    return 'normal';
  }

  Color _getSeverityColor(String severity) {
    switch (severity) {
      case 'danger':
        return Colors.red;
      case 'warning':
        return Colors.orange;
      default:
        return Colors.green;
    }
  }

  String _getSeverityText(String severity, int systolic, int diastolic) {
    if (systolic >= 180 || diastolic >= 120) {
      return 'Hypertensive Crisis - Seek medical attention!';
    }
    if (systolic >= 140 || diastolic >= 90) {
      return 'High Blood Pressure - Consult your doctor';
    }
    if (systolic < 90 || diastolic < 60) {
      return 'Low Blood Pressure - Monitor closely';
    }
    return 'Normal Blood Pressure';
  }

  Future<void> _saveReading() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final authProvider = context.read<AuthProvider>();
      final userId = authProvider.currentUser?.id;
      if (userId == null) throw Exception('User not found');

      final systolic = int.parse(_systolicController.text);
      final diastolic = int.parse(_diastolicController.text);
      final pulse = _pulseController.text.isEmpty ? null : int.parse(
          _pulseController.text);

      final reading = HealthReading.bloodPressure(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        userId: userId,
        timestamp: _dateTime,
        systolic: systolic,
        diastolic: diastolic,
        pulse: pulse,
        context: _context,
        note: _noteController.text.isEmpty ? null : _noteController.text,
      );

      final success = await context.read<HealthProvider>().addReading(reading);

      if (mounted) {
        if (success) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('BP reading saved successfully'),
              backgroundColor: Colors.green,
            ),
          );
        } else {
          throw Exception('Failed to save reading');
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    String? severity;
    if (_systolicController.text.isNotEmpty &&
        _diastolicController.text.isNotEmpty) {
      try {
        final sys = int.parse(_systolicController.text);
        final dia = int.parse(_diastolicController.text);
        severity = _calculateSeverity(sys, dia);
      } catch (_) {}
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Blood Pressure'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Systolic
            TextFormField(
              controller: _systolicController,
              decoration: const InputDecoration(
                labelText: 'Systolic (Upper) *',
                prefixIcon: Icon(Icons.favorite),
                suffixText: 'mmHg',
              ),
              keyboardType: TextInputType.number,
              validator: (v) {
                if (v
                    ?.trim()
                    .isEmpty ?? true) return 'Required';
                final val = int.tryParse(v!);
                if (val == null || val < 50 || val > 250) {
                  return 'Enter valid value (50-250)';
                }
                return null;
              },
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 16),

            // Diastolic
            TextFormField(
              controller: _diastolicController,
              decoration: const InputDecoration(
                labelText: 'Diastolic (Lower) *',
                prefixIcon: Icon(Icons.favorite),
                suffixText: 'mmHg',
              ),
              keyboardType: TextInputType.number,
              validator: (v) {
                if (v
                    ?.trim()
                    .isEmpty ?? true) return 'Required';
                final val = int.tryParse(v!);
                if (val == null || val < 30 || val > 150) {
                  return 'Enter valid value (30-150)';
                }
                return null;
              },
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 16),

            // Pulse
            TextFormField(
              controller: _pulseController,
              decoration: const InputDecoration(
                labelText: 'Pulse (Optional)',
                prefixIcon: Icon(Icons.monitor_heart),
                suffixText: 'bpm',
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),

            // Severity Indicator
            if (severity != null) ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _getSeverityColor(severity).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: _getSeverityColor(severity)),
                ),
                child: Row(
                  children: [
                    Icon(_getSeverityColor(severity) == Colors.red
                        ? Icons.warning
                        : _getSeverityColor(severity) == Colors.orange
                        ? Icons.error_outline
                        : Icons.check_circle),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _getSeverityText(
                          severity,
                          int.parse(_systolicController.text),
                          int.parse(_diastolicController.text),
                        ),
                        style: TextStyle(
                          color: _getSeverityColor(severity),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Context
            DropdownButtonFormField<String>(
              value: _context,
              decoration: const InputDecoration(
                labelText: 'Context',
                prefixIcon: Icon(Icons.access_time),
              ),
              items: _contexts.map((c) =>
                  DropdownMenuItem(value: c, child: Text(c))).toList(),
              onChanged: (v) => setState(() => _context = v!),
            ),
            const SizedBox(height: 16),

            // Date Time
            ListTile(
              leading: const Icon(Icons.calendar_today),
              title: const Text('Date & Time'),
              subtitle: Text('${_dateTime.day}/${_dateTime.month}/${_dateTime
                  .year} ${_dateTime.hour}:${_dateTime.minute
                  .toString()
                  .padLeft(2, '0')}'),
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: _dateTime,
                  firstDate: DateTime(2020),
                  lastDate: DateTime.now(),
                );
                if (date != null) {
                  final time = await showTimePicker(
                    context: context,
                    initialTime: TimeOfDay.fromDateTime(_dateTime),
                  );
                  if (time != null) {
                    setState(() {
                      _dateTime = DateTime(
                        date.year,
                        date.month,
                        date.day,
                        time.hour,
                        time.minute,
                      );
                    });
                  }
                }
              },
            ),

            // Note
            TextFormField(
              controller: _noteController,
              decoration: const InputDecoration(
                labelText: 'Note (Optional)',
                prefixIcon: Icon(Icons.note),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 32),

            // Save Button
            SizedBox(
              height: 56,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _saveReading,
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Save Reading'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}