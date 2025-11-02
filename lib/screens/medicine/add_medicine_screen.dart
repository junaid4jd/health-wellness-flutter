import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:health_wellness/core/theme/app_theme.dart';
import 'package:health_wellness/providers/medicine_provider.dart';
import 'package:health_wellness/providers/auth_provider.dart';
import 'package:health_wellness/models/medicine_model.dart';

class AddMedicineScreen extends StatefulWidget {
  final Medicine? medicine; // For edit mode

  const AddMedicineScreen({Key? key, this.medicine}) : super(key: key);

  @override
  State<AddMedicineScreen> createState() => _AddMedicineScreenState();
}

class _AddMedicineScreenState extends State<AddMedicineScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _dosageController = TextEditingController();
  final _quantityController = TextEditingController();
  final _dailyConsumptionController = TextEditingController();
  final _instructionsController = TextEditingController();

  String _frequency = 'Once Daily';
  List<TimeOfDay> _times = [const TimeOfDay(hour: 9, minute: 0)];
  DateTime _startDate = DateTime.now();
  DateTime? _endDate;
  String? _condition;
  int _lowStockThreshold = 3;
  bool _isLoading = false;

  final List<String> _frequencies = [
    'Once Daily',
    'Twice Daily',
    'Three Times Daily',
    'Four Times Daily',
    'Custom',
  ];

  final List<String> _conditions = [
    'Blood Pressure',
    'Diabetes',
    'Heart Disease',
    'Thyroid',
    'Asthma',
    'Cholesterol',
    'Other',
  ];

  @override
  void initState() {
    super.initState();
    if (widget.medicine != null) {
      _loadMedicine(widget.medicine!);
    }
  }

  void _loadMedicine(Medicine medicine) {
    _nameController.text = medicine.name;
    _dosageController.text = medicine.dosage;
    _quantityController.text = medicine.remainingQuantity.toString();
    _dailyConsumptionController.text = medicine.dailyConsumption.toString();
    _instructionsController.text = medicine.instructions ?? '';
    _frequency = medicine.frequency;
    _condition = medicine.condition;
    _startDate = medicine.startDate;
    _endDate = medicine.endDate;
    _lowStockThreshold = medicine.lowStockThreshold;

    // Parse times
    _times = medicine.times.map((timeStr) {
      final parts = timeStr.split(':');
      return TimeOfDay(
        hour: int.parse(parts[0]),
        minute: int.parse(parts[1]),
      );
    }).toList();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _dosageController.dispose();
    _quantityController.dispose();
    _dailyConsumptionController.dispose();
    _instructionsController.dispose();
    super.dispose();
  }

  Future<void> _addTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (time != null) {
      setState(() => _times.add(time));
    }
  }

  void _removeTime(int index) {
    setState(() => _times.removeAt(index));
  }

  String _formatTime(TimeOfDay time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  Future<void> _saveMedicine() async {
    if (!_formKey.currentState!.validate()) return;
    if (_times.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add at least one time')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final authProvider = context.read<AuthProvider>();
      final userId = authProvider.currentUser?.id;
      if (userId == null) throw Exception('User not found');

      final medicine = Medicine(
        id: widget.medicine?.id ?? DateTime
            .now()
            .millisecondsSinceEpoch
            .toString(),
        userId: userId,
        name: _nameController.text.trim(),
        dosage: _dosageController.text.trim(),
        frequency: _frequency,
        times: _times.map(_formatTime).toList(),
        totalQuantity: int.parse(_quantityController.text),
        dailyConsumption: int.parse(_dailyConsumptionController.text),
        startDate: _startDate,
        endDate: _endDate,
        condition: _condition,
        instructions: _instructionsController.text
            .trim()
            .isEmpty
            ? null
            : _instructionsController.text.trim(),
        lowStockThreshold: _lowStockThreshold,
        remainingQuantity: int.parse(_quantityController.text),
        createdAt: widget.medicine?.createdAt ?? DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final provider = context.read<MedicineProvider>();
      bool success;
      if (widget.medicine == null) {
        success = await provider.addMedicine(medicine);
      } else {
        success = await provider.updateMedicine(medicine);
      }

      if (mounted) {
        if (success) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(widget.medicine == null
                  ? 'Medicine added successfully'
                  : 'Medicine updated successfully'),
              backgroundColor: Colors.green,
            ),
          );
        } else {
          throw Exception('Failed to save medicine');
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
        title: Text(widget.medicine == null ? 'Add Medicine' : 'Edit Medicine'),
        actions: [
          if (_isLoading)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                      color: Colors.white, strokeWidth: 2),
                ),
              ),
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Medicine Name
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Medicine Name *',
                prefixIcon: Icon(Icons.medication),
              ),
              validator: (v) =>
              v
                  ?.trim()
                  .isEmpty ?? true ? 'Required' : null,
            ),
            const SizedBox(height: 16),

            // Dosage
            TextFormField(
              controller: _dosageController,
              decoration: const InputDecoration(
                labelText: 'Dosage (e.g., 10mg, 2 tablets) *',
                prefixIcon: Icon(Icons.local_pharmacy),
              ),
              validator: (v) =>
              v
                  ?.trim()
                  .isEmpty ?? true ? 'Required' : null,
            ),
            const SizedBox(height: 16),

            // Frequency
            DropdownButtonFormField<String>(
              value: _frequency,
              decoration: const InputDecoration(
                labelText: 'Frequency *',
                prefixIcon: Icon(Icons.repeat),
              ),
              items: _frequencies.map((f) =>
                  DropdownMenuItem(value: f, child: Text(f))).toList(),
              onChanged: (v) => setState(() => _frequency = v!),
            ),
            const SizedBox(height: 16),

            // Times
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                            'Times *', style: TextStyle(fontWeight: FontWeight
                            .w600)),
                        TextButton.icon(
                          onPressed: _addTime,
                          icon: const Icon(Icons.add),
                          label: const Text('Add Time'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (_times.isEmpty)
                      const Text('No times added',
                          style: TextStyle(color: Colors.grey))
                    else
                      Wrap(
                        spacing: 8,
                        children: List.generate(_times.length, (index) {
                          return Chip(
                            label: Text(_formatTime(_times[index])),
                            deleteIcon: const Icon(Icons.close, size: 18),
                            onDeleted: () => _removeTime(index),
                          );
                        }),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Quantity & Daily Consumption
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _quantityController,
                    decoration: const InputDecoration(
                      labelText: 'Total Quantity *',
                      prefixIcon: Icon(Icons.inventory),
                    ),
                    keyboardType: TextInputType.number,
                    validator: (v) =>
                    v
                        ?.trim()
                        .isEmpty ?? true ? 'Required' : null,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextFormField(
                    controller: _dailyConsumptionController,
                    decoration: const InputDecoration(
                      labelText: 'Daily Use *',
                      prefixIcon: Icon(Icons.today),
                    ),
                    keyboardType: TextInputType.number,
                    validator: (v) =>
                    v
                        ?.trim()
                        .isEmpty ?? true ? 'Required' : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Condition
            DropdownButtonFormField<String>(
              value: _condition,
              decoration: const InputDecoration(
                labelText: 'Condition (Optional)',
                prefixIcon: Icon(Icons.health_and_safety),
              ),
              items: _conditions.map((c) =>
                  DropdownMenuItem(value: c, child: Text(c))).toList(),
              onChanged: (v) => setState(() => _condition = v),
            ),
            const SizedBox(height: 16),

            // Instructions
            TextFormField(
              controller: _instructionsController,
              decoration: const InputDecoration(
                labelText: 'Instructions (Optional)',
                prefixIcon: Icon(Icons.notes),
                hintText: 'e.g., Take with food',
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 16),

            // Start Date
            ListTile(
              leading: const Icon(Icons.calendar_today),
              title: const Text('Start Date'),
              subtitle: Text(
                  '${_startDate.day}/${_startDate.month}/${_startDate.year}'),
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: _startDate,
                  firstDate: DateTime(2020),
                  lastDate: DateTime(2030),
                );
                if (date != null) setState(() => _startDate = date);
              },
            ),

            // End Date
            ListTile(
              leading: const Icon(Icons.event),
              title: const Text('End Date (Optional)'),
              subtitle: Text(_endDate == null
                  ? 'Not set'
                  : '${_endDate!.day}/${_endDate!.month}/${_endDate!.year}'),
              trailing: _endDate != null
                  ? IconButton(
                icon: const Icon(Icons.clear),
                onPressed: () => setState(() => _endDate = null),
              )
                  : null,
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: _endDate ??
                      _startDate.add(const Duration(days: 30)),
                  firstDate: _startDate,
                  lastDate: DateTime(2030),
                );
                if (date != null) setState(() => _endDate = date);
              },
            ),

            const SizedBox(height: 32),

            // Save Button
            SizedBox(
              height: 56,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _saveMedicine,
                child: Text(widget.medicine == null
                    ? 'Add Medicine'
                    : 'Update Medicine'),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}