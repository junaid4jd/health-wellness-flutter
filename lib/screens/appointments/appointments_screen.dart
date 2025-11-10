import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/appointment_provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/appointment_model.dart';
import '../../models/user_model.dart';
import '../chat/chat_screen.dart';
import 'book_appointment_screen.dart';

class AppointmentsScreen extends StatefulWidget {
  const AppointmentsScreen({Key? key}) : super(key: key);

  @override
  State<AppointmentsScreen> createState() => _AppointmentsScreenState();
}

class _AppointmentsScreenState extends State<AppointmentsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _loadAppointments();
  }

  Future<void> _loadAppointments() async {
    final userId = context.read<AuthProvider>().currentUser?.id;
    if (userId != null) {
      await context.read<AppointmentProvider>().loadAppointments(userId);
    }
  }

  @override
  Widget build(BuildContext context) {
    final appointmentProvider = context.watch<AppointmentProvider>();
    final pendingAppointments = appointmentProvider.pendingAppointments;
    final upcomingAppointments = appointmentProvider.upcomingAppointments;
    final completedAppointments = appointmentProvider.completedAppointments;
    final rejectedAppointments = appointmentProvider.rejectedAppointments;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Appointments'),
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          indicatorColor: Colors.white,
          isScrollable: true,
          tabs: [
            Tab(text: 'Pending (${pendingAppointments.length})'),
            Tab(text: 'Approved (${upcomingAppointments.length})'),
            Tab(text: 'Completed (${completedAppointments.length})'),
            Tab(text: 'Rejected (${rejectedAppointments.length})'),
          ],
        ),
      ),
      body: appointmentProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [
                _buildAppointmentsList(pendingAppointments, 'pending'),
                _buildAppointmentsList(upcomingAppointments, 'approved'),
                _buildAppointmentsList(completedAppointments, 'completed'),
                _buildAppointmentsList(rejectedAppointments, 'rejected'),
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _bookNewAppointment,
        icon: const Icon(Icons.add),
        label: const Text('Book Appointment'),
        backgroundColor: AppTheme.primaryColor,
      ),
    );
  }

  Widget _buildAppointmentsList(
      List<AppointmentModel> appointments, String status) {
    if (appointments.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              status == 'upcoming' ? Icons.event_available : Icons.event_busy,
              size: 80,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 16),
            Text(
              'No $status appointments',
              style: TextStyle(fontSize: 18, color: Colors.grey.shade600),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadAppointments,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: appointments.length,
        itemBuilder: (context, index) {
          return _buildAppointmentCard(appointments[index]);
        },
      ),
    );
  }

  Widget _buildAppointmentCard(AppointmentModel appointment) {
    final isPending = appointment.status == 'pending';
    final isApproved = appointment.status == 'approved';
    final isCompleted = appointment.status == 'completed';
    final isRejected = appointment.status == 'rejected';

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
              color: isPending
                  ? Colors.blue.shade50
                  : isApproved
                      ? Colors.green.shade50
                      : isCompleted
                          ? Colors.green.shade50
                          : Colors.red.shade50,
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: AppTheme.primaryColor,
                  child: Text(
                    appointment.doctorName.split(' ').last[0],
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        appointment.doctorName,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        appointment.specialty,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: _getStatusColor(appointment.status),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    appointment.status.toUpperCase(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _buildInfoRow(Icons.event, 'Date',
                    DateFormat('EEEE, MMM dd, yyyy').format(appointment.date)),
                const SizedBox(height: 12),
                _buildInfoRow(Icons.access_time, 'Time', appointment.time),
                const SizedBox(height: 12),
                _buildInfoRow(Icons.medical_services, 'Type', appointment.type),
                const SizedBox(height: 12),
                _buildInfoRow(
                    Icons.location_on, 'Location', appointment.location),
                if (isApproved || isCompleted) ...[
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => _startChat(appointment),
                    child: const Text('Start Chat'),
                  ),
                ],
                if (isPending) ...[
                  const SizedBox(height: 16),
                  Text(
                    'Waiting for doctor\'s approval',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
                if (isRejected) ...[
                  const SizedBox(height: 16),
                  Text(
                    'Appointment rejected by doctor',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, color: Colors.grey.shade600, size: 20),
        const SizedBox(width: 12),
        Text(
          '$label:',
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey.shade600,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'pending':
        return Colors.blue;
      case 'approved':
        return Colors.green;
      case 'completed':
        return Colors.green;
      case 'rejected':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  void _bookNewAppointment() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const BookAppointmentScreen(),
      ),
    );
  }

  void _cancelAppointment(AppointmentModel appointment) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancel Appointment'),
        content: Text(
            'Are you sure you want to cancel your appointment with ${appointment.doctorName}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('No'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child:
                const Text('Yes, Cancel', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      final success = await context
          .read<AppointmentProvider>()
          .cancelAppointment(appointment.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              success
                  ? 'Appointment cancelled'
                  : 'Failed to cancel appointment',
            ),
            backgroundColor: success ? Colors.green : Colors.red,
          ),
        );
      }
    }
  }

  void _startChat(AppointmentModel appointment) {
    // Create a minimal user model for the doctor
    final doctorUser = UserModel(
      uid: appointment.doctorId ?? '',
      email:
          '${appointment.doctorName.toLowerCase().replaceAll(' ', '.')}@example.com',
      name: appointment.doctorName,
      role: 'doctor',
      createdAt: DateTime.now(),
    );

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ChatScreen(otherUser: doctorUser),
      ),
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }
}
