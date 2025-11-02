import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:health_wellness/core/theme/app_theme.dart';
import 'package:health_wellness/providers/sleep_provider.dart';
import 'package:health_wellness/providers/auth_provider.dart';
import 'package:health_wellness/models/sleep_record_model.dart';

class AddSleepScreen extends StatefulWidget {
  const AddSleepScreen({Key? key}) : super(key: key);

  @override
  State<AddSleepScreen> createState() => _AddSleepScreenState();
}

class _AddSleepScreenState extends State<AddSleepScreen> {
  final _formKey = GlobalKey<FormState>();
  final _noteController = TextEditingController();

  DateTime _date = DateTime.now().subtract(const Duration(days: 1));
  TimeOfDay _bedtime = const TimeOfDay(hour: 22, minute: 0);
  TimeOfDay _wakeupTime = const TimeOfDay(hour: 7, minute: 0);
  int _quality = 3;
  List<String> _selectedFactors = [];
  bool _isLoading = false;

  final List<String> _availableFactors = [
    'Noise disturbance',
    'Bathroom visits',
    'Nightmares',
    'Comfortable bed',
    'Screen time before sleep',
    'Late dinner',
    'Stress/Anxiety',
    'Too hot/cold',
  ];

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  String _calculateDuration() {
    final bedtimeDate = DateTime(
        _date.year, _date.month, _date.day, _bedtime.hour, _bedtime.minute);
    var wakeupDate = DateTime(
        _date.year, _date.month, _date.day, _wakeupTime.hour,
        _wakeupTime.minute);

    if (wakeupDate.isBefore(bedtimeDate)) {
      wakeupDate = wakeupDate.add(const Duration(days: 1));
    }

    final duration = wakeupDate.difference(bedtimeDate);
    final hours = duration.inHours;
    final minutes = duration.inMinutes % 60;
    return '${hours}h ${minutes}m';
  }

  Future<void> _saveSleep() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final authProvider = context.read<AuthProvider>();
      final userId = authProvider.currentUser?.id;
      if (userId == null) throw Exception('User not found');

      final bedtimeDate = DateTime(
          _date.year, _date.month, _date.day, _bedtime.hour, _bedtime.minute);
      var wakeupDate = DateTime(
          _date.year, _date.month, _date.day, _wakeupTime.hour,
          _wakeupTime.minute);

      if (wakeupDate.isBefore(bedtimeDate)) {
        wakeupDate = wakeupDate.add(const Duration(days: 1));
      }

      final record = SleepRecord(
        id: DateTime
            .now()
            .millisecondsSinceEpoch
            .toString(),
        userId: userId,
        date: _date,
        bedtime: bedtimeDate,
        wakeupTime: wakeupDate,
        quality: _quality,
        factors: _selectedFactors.isEmpty ? null : _selectedFactors,
        note: _noteController.text
            .trim()
            .isEmpty ? null : _noteController.text.trim(),
        createdAt: DateTime.now(),
      );

      final success = await context.read<SleepProvider>().addSleepRecord(
          record);

      if (mounted) {
        if (success) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Sleep record saved successfully'),
              backgroundColor: Colors.green,
            ),
          );
        } else {
          throw Exception('Failed to save sleep record');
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
    return Scaffold(
      appBar: AppBar(
        title: const Text('Log Sleep'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Date
            ListTile(
              leading: const Icon(Icons.calendar_today),
              title: const Text('Date'),
              subtitle: Text('${_date.day}/${_date.month}/${_date.year}'),
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: _date,
                  firstDate: DateTime.now().subtract(const Duration(days: 30)),
                  lastDate: DateTime.now(),
                );
                if (date != null) setState(() => _date = date);
              },
            ),
            const Divider(),

            // Bedtime
            ListTile(
              leading: const Icon(Icons.bedtime),
              title: const Text('Bedtime'),
              subtitle: Text(
                  '${_bedtime.hour}:${_bedtime.minute.toString().padLeft(
                      2, '0')}'),
              onTap: () async {
                final time = await showTimePicker(
                  context: context,
                  initialTime: _bedtime,
                );
                if (time != null) setState(() => _bedtime = time);
              },
            ),

            // Wakeup Time
            ListTile(
              leading: const Icon(Icons.wb_sunny),
              title: const Text('Wakeup Time'),
              subtitle: Text(
                  '${_wakeupTime.hour}:${_wakeupTime.minute.toString().padLeft(
                      2, '0')}'),
              onTap: () async {
                final time = await showTimePicker(
                  context: context,
                  initialTime: _wakeupTime,
                );
                if (time != null) setState(() => _wakeupTime = time);
              },
            ),
            const Divider(),

            // Duration Display
            Container(
              padding: const EdgeInsets.all(16),
              margin: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.timelapse, size: 32),
                  const SizedBox(width: 12),
                  Text(
                    'Duration: ${_calculateDuration()}',
                    style: const TextStyle(
                        fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),

            // Quality Rating
            const Text('Sleep Quality *',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (index) {
                return IconButton(
                  icon: Icon(
                    index < _quality ? Icons.star : Icons.star_border,
                    size: 40,
                    color: Colors.amber,
                  ),
                  onPressed: () => setState(() => _quality = index + 1),
                );
              }),
            ),
            Center(
              child: Text(
                ['Very Poor', 'Poor', 'Fair', 'Good', 'Excellent'][_quality -
                    1],
                style: TextStyle(color: Colors.grey[600]),
              ),
            ),
            const SizedBox(height: 24),

            // Factors
            const Text('Sleep Factors (Optional)',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: _availableFactors.map((factor) {
                final isSelected = _selectedFactors.contains(factor);
                return FilterChip(
                  label: Text(factor),
                  selected: isSelected,
                  onSelected: (selected) {
                    setState(() {
                      if (selected) {
                        _selectedFactors.add(factor);
                      } else {
                        _selectedFactors.remove(factor);
                      }
                    });
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 16),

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
                onPressed: _isLoading ? null : _saveSleep,
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Save Sleep Record'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}