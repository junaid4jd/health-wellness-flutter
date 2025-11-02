import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/health_provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/health_reading_model.dart';
import '../../screens/health/add_bp_screen.dart';
import '../../screens/health/add_sugar_screen.dart';
import '../../core/services/pdf_export_service.dart';

class HealthHistoryScreen extends StatefulWidget {
  const HealthHistoryScreen({Key? key}) : super(key: key);

  @override
  State<HealthHistoryScreen> createState() => _HealthHistoryScreenState();
}

class _HealthHistoryScreenState extends State<HealthHistoryScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _isExporting = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _exportToPdf() async {
    setState(() => _isExporting = true);

    try {
      final healthProvider = context.read<HealthProvider>();
      final authProvider = context.read<AuthProvider>();
      final user = authProvider.currentUser;

      if (user == null) {
        throw Exception('User not found');
      }

      await PdfExportService.exportHealthHistory(
        user: user,
        bpReadings: healthProvider.bpReadings,
        sugarReadings: healthProvider.sugarReadings,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Health history exported successfully!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to export: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isExporting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final healthProvider = context.watch<HealthProvider>();
    final hasData = healthProvider.bpReadings.isNotEmpty ||
        healthProvider.sugarReadings.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Health History'),
        actions: [
          if (hasData)
            _isExporting
                ? const Padding(
                    padding: EdgeInsets.all(16.0),
                    child: SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    ),
                  )
                : IconButton(
                    icon: const Icon(Icons.picture_as_pdf),
                    tooltip: 'Export to PDF',
                    onPressed: _exportToPdf,
                  ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          indicatorColor: Colors.white,
          tabs: const [
            Tab(text: 'Blood Pressure', icon: Icon(Icons.favorite)),
            Tab(text: 'Blood Sugar', icon: Icon(Icons.bloodtype)),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _HealthReadingsList(
            readings: healthProvider.bpReadings,
            type: 'bp',
          ),
          _HealthReadingsList(
            readings: healthProvider.sugarReadings,
            type: 'sugar',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          if (_tabController.index == 0) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const AddBPScreen()),
            );
          } else {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const AddSugarScreen()),
            );
          }
        },
        icon: const Icon(Icons.add),
        label: Text(_tabController.index == 0 ? 'Add BP' : 'Add Sugar'),
      ),
    );
  }
}

class _HealthReadingsList extends StatelessWidget {
  final List<HealthReading> readings;
  final String type;

  const _HealthReadingsList({required this.readings, required this.type});

  @override
  Widget build(BuildContext context) {
    if (readings.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              type == 'bp' ? Icons.favorite : Icons.bloodtype,
              size: 80,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              'No ${type == 'bp'
                  ? 'blood pressure'
                  : 'blood sugar'} readings yet',
              style: TextStyle(fontSize: 16, color: Colors.grey[600]),
            ),
            const SizedBox(height: 8),
            const Text(
              'Add your first reading to start tracking',
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: readings.length,
      itemBuilder: (context, index) {
        final reading = readings[index];
        return _ReadingCard(reading: reading, type: type);
      },
    );
  }
}

class _ReadingCard extends StatelessWidget {
  final HealthReading reading;
  final String type;

  const _ReadingCard({required this.reading, required this.type});

  Color _getSeverityColor(String? severity) {
    if (severity == null) return Colors.green;
    switch (severity) {
      case 'danger':
        return Colors.red;
      case 'warning':
        return Colors.orange;
      default:
        return Colors.green;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _getSeverityColor(reading.severity);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    type == 'bp' ? Icons.favorite : Icons.bloodtype,
                    color: color,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (type == 'bp')
                        Text(
                          '${reading.systolic}/${reading.diastolic} mmHg',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: color,
                          ),
                        )
                      else
                        Text(
                          '${reading.glucose} mg/dL',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: color,
                          ),
                        ),
                      if (reading.pulse != null && type == 'bp')
                        Text(
                          'Pulse: ${reading.pulse} bpm',
                          style: TextStyle(
                              fontSize: 12, color: Colors.grey[600]),
                        ),
                      if (reading.sugarType != null && type == 'sugar')
                        Text(
                          reading.sugarType!,
                          style: TextStyle(
                              fontSize: 12, color: Colors.grey[600]),
                        ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    reading.severity?.toUpperCase() ?? '',
                    style: TextStyle(
                      color: color,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.access_time, size: 16, color: Colors.grey[600]),
                const SizedBox(width: 4),
                Text(
                  DateFormat('MMM d, y • h:mm a').format(reading.timestamp),
                  style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                ),
                if (reading.context != null) ...[
                  const SizedBox(width: 12),
                  Icon(Icons.label, size: 16, color: Colors.grey[600]),
                  const SizedBox(width: 4),
                  Text(
                    reading.context!,
                    style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                  ),
                ],
              ],
            ),
            if (reading.note != null) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(Icons.note, size: 16, color: Colors.grey[600]),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        reading.note!,
                        style: TextStyle(fontSize: 13, color: Colors.grey[700]),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}