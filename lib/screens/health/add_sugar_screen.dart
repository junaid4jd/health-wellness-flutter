import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:health_wellness/core/theme/app_theme.dart';
import 'package:health_wellness/providers/health_provider.dart';
import 'package:health_wellness/providers/auth_provider.dart';
import 'package:health_wellness/models/health_reading_model.dart';

class AddSugarScreen extends StatefulWidget {
  const AddSugarScreen({Key? key}) : super(key: key);

  @override
  State<AddSugarScreen> createState() => _AddSugarScreenState();
}

class _AddSugarScreenState extends State<AddSugarScreen> {
  final _formKey = GlobalKey<FormState>();
  final _glucoseController = TextEditingController();
  final _noteController = TextEditingController();

  DateTime _dateTime = DateTime.now();
  String _type = 'Fasting';
  String _context = 'Morning';
  bool _isLoading = false;

  final List<String> _types = ['Fasting', 'Post-Prandial (PP)', 'Random'];
  final List<String> _contexts = [
    'Morning',
    'After Breakfast',
    'After Lunch',
    'After Dinner',
    'Before Meal',
    'Before Sleep',
  ];

  @override
  void dispose() {
    _glucoseController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  String _calculateSeverity(int glucose, String type) {
    if (type == 'Fasting') {
      if (glucose < 70) return 'danger';
      if (glucose > 130) return 'warning';
      if (glucose > 100) return 'warning';
    } else if (type.contains('PP')) {
      if (glucose < 70) return 'danger';
      if (glucose > 200) return 'warning';
      if (glucose > 140) return 'warning';
    } else {
      if (glucose < 70) return 'danger';
      if (glucose > 200) return 'warning';
    }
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

  String _getSeverityText(String severity, int glucose, String type) {
    if (glucose < 70) {
      return 'Hypoglycemia - Eat something sweet immediately!';
    }
    if (glucose > 250) {
      return 'Very High - Contact your doctor!';
    }
    if (type == 'Fasting' && glucose > 130) {
      return 'High Fasting Sugar - Monitor closely';
    }
    if (type.contains('PP') && glucose > 180) {
      return 'High Post-Meal Sugar - Consult doctor';
    }
    return 'Normal Blood Sugar Level';
  }

  Future<void> _saveReading() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final authProvider = context.read<AuthProvider>();
      final userId = authProvider.currentUser?.id;
      if (userId == null) throw Exception('User not found');

      final glucose = int.parse(_glucoseController.text);

      final reading = HealthReading.bloodSugar(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        userId: userId,
        timestamp: _dateTime,
        glucose: glucose,
        sugarType: _type,
        context: _context,
        note: _noteController.text.trim().isEmpty
            ? null
            : _noteController.text.trim(),
      );

      final success = await context.read<HealthProvider>().addReading(reading);

      if (mounted) {
        if (success) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Blood sugar reading saved successfully'),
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
    if (_glucoseController.text.isNotEmpty) {
      try {
        final glucose = int.parse(_glucoseController.text);
        severity = _calculateSeverity(glucose, _type);
      } catch (_) {}
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Blood Sugar'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Glucose
            TextFormField(
              controller: _glucoseController,
              decoration: const InputDecoration(
                labelText: 'Blood Glucose Level *',
                prefixIcon: Icon(Icons.bloodtype),
                suffixText: 'mg/dL',
              ),
              keyboardType: TextInputType.number,
              validator: (v) {
                if (v?.trim().isEmpty ?? true) return 'Required';
                final val = int.tryParse(v!);
                if (val == null || val < 20 || val > 600) {
                  return 'Enter valid value (20-600)';
                }
                return null;
              },
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 16),

            // Type
            DropdownButtonFormField<String>(
              value: _type,
              decoration: const InputDecoration(
                labelText: 'Measurement Type *',
                prefixIcon: Icon(Icons.category),
              ),
              items: _types
                  .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                  .toList(),
              onChanged: (v) => setState(() => _type = v!),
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
                    Icon(
                      _getSeverityColor(severity) == Colors.red
                          ? Icons.warning
                          : _getSeverityColor(severity) == Colors.orange
                              ? Icons.error_outline
                              : Icons.check_circle,
                      color: _getSeverityColor(severity),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _getSeverityText(severity,
                            int.parse(_glucoseController.text), _type),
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
              items: _contexts
                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: (v) => setState(() => _context = v!),
            ),
            const SizedBox(height: 16),

            // Date Time
            ListTile(
              leading: const Icon(Icons.calendar_today),
              title: const Text('Date & Time'),
              subtitle: Text(
                  '${_dateTime.day}/${_dateTime.month}/${_dateTime.year} ${_dateTime.hour}:${_dateTime.minute.toString().padLeft(2, '0')}'),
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

            // Info Box
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Normal Ranges:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  const Text('• Fasting: 70-100 mg/dL'),
                  const Text('• Post-Meal: 70-140 mg/dL'),
                  const Text('• Random: 70-125 mg/dL'),
                ],
              ),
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