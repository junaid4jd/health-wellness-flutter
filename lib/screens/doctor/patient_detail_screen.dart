import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/user_model.dart';
import '../../core/theme/app_theme.dart';
import '../chat/chat_screen.dart';

class PatientDetailScreen extends StatefulWidget {
  final UserModel patient;

  const PatientDetailScreen({Key? key, required this.patient})
      : super(key: key);

  @override
  State<PatientDetailScreen> createState() => _PatientDetailScreenState();
}

class _PatientDetailScreenState extends State<PatientDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _loadPatientData();
  }

  Future<void> _loadPatientData() async {
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(seconds: 1));
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.patient.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.chat_bubble_outline),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ChatScreen(otherUser: widget.patient),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.videocam),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Video call coming soon')),
              );
            },
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          indicatorColor: Colors.white,
          tabs: const [
            Tab(text: 'Overview'),
            Tab(text: 'Medications'),
            Tab(text: 'Vitals'),
            Tab(text: 'History'),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
        children: [
          _buildPatientHeader(),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildOverviewTab(),
                _buildMedicationsTab(),
                _buildVitalsTab(),
                _buildHistoryTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPatientHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 40,
            backgroundColor: AppTheme.primaryColor.withOpacity(0.2),
            child: Text(
              widget.patient.name[0].toUpperCase(),
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: AppTheme.primaryColor,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.patient.name,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  widget.patient.email,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade600,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.green.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.circle, color: Colors.green, size: 8),
                          const SizedBox(width: 4),
                          const Text(
                            'Active',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.green,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'ID: ${widget.patient.uid.substring(0, 8)}',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOverviewTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle('Patient Information'),
          _buildInfoCard([
            _buildInfoRow('Age', '45 years'),
            _buildInfoRow('Gender', 'Male'),
            _buildInfoRow('Blood Group', 'O+'),
            _buildInfoRow('Phone', '+1 234 567 8900'),
            _buildInfoRow('Address', '123 Main St, City, State 12345'),
          ]),
          const SizedBox(height: 20),
          _buildSectionTitle('Current Conditions'),
          _buildConditionCard('Hypertension', 'Under treatment', Colors.orange),
          _buildConditionCard('Type 2 Diabetes', 'Controlled', Colors.green),
          const SizedBox(height: 20),
          _buildSectionTitle('Emergency Contact'),
          _buildInfoCard([
            _buildInfoRow('Name', 'Jane Doe'),
            _buildInfoRow('Relation', 'Spouse'),
            _buildInfoRow('Phone', '+1 234 567 8901'),
          ]),
          const SizedBox(height: 20),
          _buildSectionTitle('Recent Activity'),
          _buildActivityTimeline(),
        ],
      ),
    );
  }

  Widget _buildMedicationsTab() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 3,
      itemBuilder: (context, index) {
        return _buildMedicationCard(
          name: ['Aspirin', 'Metformin', 'Lisinopril'][index],
          dosage: ['100mg', '500mg', '10mg'][index],
          frequency: ['Once daily', 'Twice daily', 'Once daily'][index],
          startDate: DateTime.now().subtract(
              Duration(days: [30, 60, 45][index])),
        );
      },
    );
  }

  Widget _buildVitalsTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle('Latest Readings'),
          _buildVitalCard(
            'Blood Pressure',
            '120/80 mmHg',
            'Normal',
            Colors.green,
            Icons.favorite,
            'Today, 9:30 AM',
          ),
          const SizedBox(height: 12),
          _buildVitalCard(
            'Blood Sugar',
            '95 mg/dL',
            'Normal',
            Colors.green,
            Icons.water_drop,
            'Today, 8:00 AM',
          ),
          const SizedBox(height: 12),
          _buildVitalCard(
            'Heart Rate',
            '72 bpm',
            'Normal',
            Colors.green,
            Icons.monitor_heart,
            'Today, 9:30 AM',
          ),
          const SizedBox(height: 12),
          _buildVitalCard(
            'Weight',
            '75 kg',
            'Stable',
            Colors.blue,
            Icons.scale,
            'Yesterday',
          ),
          const SizedBox(height: 20),
          _buildSectionTitle('Trends (Last 7 Days)'),
          _buildTrendCard(
              'Blood Pressure', 'Stable', Icons.trending_flat, Colors.green),
          _buildTrendCard(
              'Blood Sugar', 'Improving', Icons.trending_down, Colors.green),
          _buildTrendCard('Weight', 'Stable', Icons.trending_flat, Colors.blue),
        ],
      ),
    );
  }

  Widget _buildHistoryTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildHistoryCard(
          'Consultation',
          'General checkup completed',
          DateTime.now().subtract(const Duration(days: 7)),
          Icons.medical_services,
          Colors.blue,
        ),
        _buildHistoryCard(
          'Lab Test',
          'Blood work results received',
          DateTime.now().subtract(const Duration(days: 14)),
          Icons.science,
          Colors.purple,
        ),
        _buildHistoryCard(
          'Prescription',
          'New medication prescribed',
          DateTime.now().subtract(const Duration(days: 30)),
          Icons.medication,
          Colors.orange,
        ),
        _buildHistoryCard(
          'Follow-up',
          'Diabetes management review',
          DateTime.now().subtract(const Duration(days: 45)),
          Icons.event,
          Colors.green,
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildInfoCard(List<Widget> children) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(children: children),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade600,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConditionCard(String condition, String status, Color color) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withOpacity(0.1),
          child: Icon(Icons.medical_information, color: color),
        ),
        title: Text(
            condition, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(status),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            status,
            style: TextStyle(
              fontSize: 12,
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActivityTimeline() {
    return Column(
      children: [
        _buildTimelineItem(
            'Logged blood pressure', '2 hours ago', Icons.favorite),
        _buildTimelineItem(
            'Took medication (Aspirin)', '4 hours ago', Icons.medication),
        _buildTimelineItem(
            'Logged sleep (7.5 hours)', 'Yesterday', Icons.bedtime),
        _buildTimelineItem('Sent message', '2 days ago', Icons.chat),
      ],
    );
  }

  Widget _buildTimelineItem(String activity, String time, IconData icon) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppTheme.primaryColor.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 16, color: AppTheme.primaryColor),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(activity,
                  style: const TextStyle(fontWeight: FontWeight.w500)),
              Text(
                time,
                style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
              ),
            ],
          ),
        ),
      ],
    ).paddingOnly(bottom: 16);
  }

  Widget _buildMedicationCard({
    required String name,
    required String dosage,
    required String frequency,
    required DateTime startDate,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.orange.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.medication, color: Colors.orange),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text('$dosage • $frequency',
                      style: TextStyle(color: Colors.grey.shade600)),
                  const SizedBox(height: 4),
                  Text(
                    'Started: ${DateFormat('MMM dd, yyyy').format(startDate)}',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  Widget _buildVitalCard(String title,
      String value,
      String status,
      Color color,
      IconData icon,
      String time,) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  Text(value, style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(time, style: TextStyle(
                      fontSize: 12, color: Colors.grey.shade500)),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                status,
                style: TextStyle(
                    color: color, fontWeight: FontWeight.bold, fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTrendCard(String title, String trend, IconData icon,
      Color color) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(icon, color: color),
        title: Text(title),
        trailing: Text(
          trend,
          style: TextStyle(color: color, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Widget _buildHistoryCard(String title,
      String description,
      DateTime date,
      IconData icon,
      Color color,) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: color),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(description),
            const SizedBox(height: 4),
            Text(
              DateFormat('MMM dd, yyyy').format(date),
              style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
            ),
          ],
        ),
        isThreeLine: true,
      ),
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }
}

extension WidgetExtension on Widget {
  Widget paddingOnly({
    double left = 0,
    double top = 0,
    double right = 0,
    double bottom = 0,
  }) {
    return Padding(
      padding: EdgeInsets.only(
          left: left, top: top, right: right, bottom: bottom),
      child: this,
    );
  }
}
