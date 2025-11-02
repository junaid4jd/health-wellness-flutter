import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:health_wellness/core/theme/app_theme.dart';
import 'package:health_wellness/models/user_model.dart';

class DoctorRequestsScreen extends StatefulWidget {
  const DoctorRequestsScreen({Key? key}) : super(key: key);

  @override
  State<DoctorRequestsScreen> createState() => _DoctorRequestsScreenState();
}

class _DoctorRequestsScreenState extends State<DoctorRequestsScreen> {
  bool _isLoading = true;
  List<UserModel> _pendingDoctors = [];

  @override
  void initState() {
    super.initState();
    _loadPendingDoctors();
  }

  Future<void> _loadPendingDoctors() async {
    setState(() => _isLoading = true);

    try {
      final firestore = FirebaseFirestore.instance;

      print('🔄 Loading pending doctors...');

      // Get all doctors
      final snapshot = await firestore
          .collection('users')
          .where('role', isEqualTo: 'doctor')
          .get();

      print('📋 Found ${snapshot.docs.length} total doctors');

      // Filter for unverified doctors
      _pendingDoctors = snapshot.docs
          .map((doc) {
            try {
              final userData = doc.data();
              print(
                  '👤 Checking doctor: ${userData['name']} - role: ${userData['role']}');

              // Check if doctorInfo exists
              final doctorInfoData =
                  userData['doctorInfo'] as Map<String, dynamic>?;
              if (doctorInfoData != null) {
                print('   📋 doctorInfo exists');
                print('   ✓ isVerified: ${doctorInfoData['isVerified']}');
              } else {
                print('   ❌ doctorInfo is missing!');
              }

              return UserModel.fromMap(userData);
            } catch (e) {
              print('❌ Error parsing doctor: $e');
              return null;
            }
          })
          .whereType<UserModel>()
          .where((doctor) {
            if (doctor.doctorInfo == null) {
              print('⚠️  Doctor ${doctor.name} has no doctorInfo');
              return false;
            }
            final isVerified = doctor.doctorInfo!.isVerified;
            print('🔍 Doctor ${doctor.name}: isVerified = $isVerified');
            // Only show doctors where isVerified is explicitly false
            return isVerified == false;
          })
          .toList();

      print('⏳ Found ${_pendingDoctors.length} pending doctors');

      if (mounted) {
        setState(() => _isLoading = false);
      }
    } catch (e) {
      print('❌ Error loading pending doctors: $e');
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading requests: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _approveDoctor(UserModel doctor) async {
    try {
      // Show loading
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );

      // Update in Firestore
      await FirebaseFirestore.instance
          .collection('users')
          .doc(doctor.uid)
          .update({
        'doctorInfo.isVerified': true,
        'isApproved': true,
      });

      if (!mounted) return;

      // Close loading dialog
      Navigator.pop(context);

      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Dr. ${doctor.name} approved successfully'),
          backgroundColor: Colors.green,
        ),
      );

      // Reload the list
      _loadPendingDoctors();
    } catch (e) {
      if (!mounted) return;

      Navigator.pop(context); // Close loading dialog

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error approving doctor: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _rejectDoctor(UserModel doctor, String reason) async {
    try {
      // Show loading
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );

      // Delete the user or mark as rejected
      await FirebaseFirestore.instance
          .collection('users')
          .doc(doctor.uid)
          .delete();

      if (!mounted) return;

      // Close loading dialog
      Navigator.pop(context);

      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Request from ${doctor.name} rejected'),
          backgroundColor: Colors.orange,
        ),
      );

      // Reload the list
      _loadPendingDoctors();
    } catch (e) {
      if (!mounted) return;

      Navigator.pop(context); // Close loading dialog

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error rejecting request: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        // Prevent back button from logging out
        // Just pop the screen normally
        return true;
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Doctor Approval Requests'),
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: _loadPendingDoctors,
            ),
          ],
        ),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _pendingDoctors.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.check_circle_outline,
                            size: 80, color: Colors.grey[400]),
                        const SizedBox(height: 16),
                        const Text(
                          'No Pending Requests',
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'All doctor requests have been processed',
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                      ],
                    ),
                  )
                : RefreshIndicator(
                    onRefresh: _loadPendingDoctors,
                    child: ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: _pendingDoctors.length,
                      itemBuilder: (context, index) {
                        final doctor = _pendingDoctors[index];
                        final doctorInfo = doctor.doctorInfo;

                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          elevation: 2,
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Header
                                Row(
                                  children: [
                                    CircleAvatar(
                                      radius: 30,
                                      backgroundColor: AppTheme.primaryColor
                                          .withOpacity(0.1),
                                      child: Icon(
                                        Icons.person,
                                        color: AppTheme.primaryColor,
                                        size: 32,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            doctor.name,
                                            style: const TextStyle(
                                              fontSize: 18,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            doctor.email,
                                            style: TextStyle(
                                              fontSize: 13,
                                              color: Colors.grey[600],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 12, vertical: 6),
                                      decoration: BoxDecoration(
                                        color: Colors.orange.shade100,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        'PENDING',
                                        style: TextStyle(
                                          color: Colors.orange.shade900,
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                const Divider(),
                                const SizedBox(height: 12),

                                // Professional Details
                                Text(
                                  'Professional Details',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.primaryColor,
                                  ),
                                ),
                                const SizedBox(height: 12),

                                if (doctorInfo != null) ...[
                                  _InfoRow(
                                    icon: Icons.medical_services,
                                    label: 'Specialization',
                                    value: doctorInfo.specialization ?? 'N/A',
                                  ),
                                  _InfoRow(
                                    icon: Icons.badge,
                                    label: 'License Number',
                                    value: doctorInfo.licenseNumber ?? 'N/A',
                                  ),
                                  _InfoRow(
                                    icon: Icons.phone,
                                    label: 'Phone',
                                    value: doctorInfo.phone ?? 'N/A',
                                  ),
                                  if (doctorInfo.clinicName != null &&
                                      doctorInfo.clinicName!.isNotEmpty)
                                    _InfoRow(
                                      icon: Icons.local_hospital,
                                      label: 'Clinic/Hospital',
                                      value: doctorInfo.clinicName!,
                                    ),
                                  _InfoRow(
                                    icon: Icons.location_city,
                                    label: 'City',
                                    value: doctorInfo.clinicAddress ?? 'N/A',
                                  ),
                                ],

                                const SizedBox(height: 16),

                                // Action Buttons
                                Row(
                                  children: [
                                    Expanded(
                                      child: OutlinedButton.icon(
                                        onPressed: () {
                                          _showRejectDialog(doctor);
                                        },
                                        icon: Icon(Icons.close),
                                        label: const Text('Reject'),
                                        style: OutlinedButton.styleFrom(
                                          foregroundColor: Colors.red,
                                          side: const BorderSide(
                                              color: Colors.red),
                                          padding: const EdgeInsets.symmetric(
                                              vertical: 12),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: ElevatedButton.icon(
                                        onPressed: () {
                                          _showApproveDialog(doctor);
                                        },
                                        icon: Icon(Icons.check),
                                        label: const Text('Approve'),
                                        style: ElevatedButton.styleFrom(
                                          padding: const EdgeInsets.symmetric(
                                              vertical: 12),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
      ),
    );
  }

  void _showApproveDialog(UserModel doctor) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Approve Doctor'),
        content: Text(
          'Approve ${doctor.name} as a verified doctor?\n\nThey will gain full access to the platform.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _approveDoctor(doctor);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
            ),
            child: const Text('Approve'),
          ),
        ],
      ),
    );
  }

  void _showRejectDialog(UserModel doctor) {
    final reasonController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reject Request'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Reject ${doctor.name}\'s registration request?'),
            const SizedBox(height: 8),
            Text(
              'This will permanently delete their account.',
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: reasonController,
              decoration: const InputDecoration(
                labelText: 'Reason (Optional)',
                hintText: 'Why are you rejecting this request?',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _rejectDoctor(doctor, reasonController.text);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('Reject'),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: Colors.grey[600]),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}