import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:health_wellness/core/theme/app_theme.dart';
import 'package:health_wellness/providers/auth_provider.dart';
import 'package:health_wellness/models/user_model.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({Key? key}) : super(key: key);

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _ageController = TextEditingController();

  String? _selectedGender;
  String? _selectedBloodGroup;
  List<String> _medicalConditions = [];
  List<EmergencyContact> _emergencyContacts = [];
  bool _isLoading = false;

  final List<String> _genderOptions = ['Male', 'Female', 'Other'];
  final List<String> _bloodGroupOptions = [
    'A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'
  ];
  final List<String> _commonMedicalConditions = [
    'Diabetes',
    'Hypertension',
    'Asthma',
    'Heart Disease',
    'Arthritis',
    'Allergies',
    'Thyroid',
    'Cholesterol',
  ];

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  void _loadUserData() {
    final user = context
        .read<AuthProvider>()
        .currentUser;
    if (user != null) {
      _nameController.text = user.name;
      _ageController.text = user.age?.toString() ?? '';
      _selectedGender = user.gender;
      _selectedBloodGroup = user.bloodGroup;
      _medicalConditions = List.from(user.medicalConditions ?? []);
      _emergencyContacts = List.from(user.emergencyContacts ?? []);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final authProvider = context.read<AuthProvider>();

    final success = await authProvider.updateProfile(
      name: _nameController.text.trim(),
      age: int.tryParse(_ageController.text.trim()),
      gender: _selectedGender,
      bloodGroup: _selectedBloodGroup,
      medicalConditions: _medicalConditions.isEmpty ? null : _medicalConditions,
      emergencyContacts: _emergencyContacts.isEmpty ? null : _emergencyContacts,
    );

    setState(() => _isLoading = false);

    if (mounted) {
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile updated successfully')),
        );
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                authProvider.errorMessage ?? 'Failed to update profile'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _showAddMedicalConditionDialog() {
    showDialog(
      context: context,
      builder: (context) {
        String? selectedCondition;
        final customController = TextEditingController();

        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('Add Medical Condition'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<String>(
                    decoration: const InputDecoration(
                      labelText: 'Select Condition',
                      hintText: 'Choose from common conditions',
                    ),
                    initialValue: selectedCondition,
                    items: _commonMedicalConditions
                        .where((c) => !_medicalConditions.contains(c))
                        .map((condition) =>
                        DropdownMenuItem(
                          value: condition,
                          child: Text(condition),
                        ))
                        .toList(),
                    onChanged: (value) {
                      setState(() => selectedCondition = value);
                    },
                  ),
                  const SizedBox(height: 16),
                  const Text(
                      'OR', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  TextField(
                    controller: customController,
                    decoration: const InputDecoration(
                      labelText: 'Custom Condition',
                      hintText: 'Enter custom condition',
                    ),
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
                    final condition = customController.text
                        .trim()
                        .isNotEmpty
                        ? customController.text.trim()
                        : selectedCondition;

                    if (condition != null && condition.isNotEmpty) {
                      this.setState(() {
                        _medicalConditions.add(condition);
                      });
                      Navigator.pop(context);
                    }
                  },
                  child: const Text('Add'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showAddEmergencyContactDialog() {
    final nameController = TextEditingController();
    final phoneController = TextEditingController();
    final relationController = TextEditingController();
    final emailController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Add Emergency Contact'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'Name *',
                    hintText: 'Contact name',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: phoneController,
                  decoration: const InputDecoration(
                    labelText: 'Phone *',
                    hintText: '+1 234 567 8900',
                  ),
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: relationController,
                  decoration: const InputDecoration(
                    labelText: 'Relation *',
                    hintText: 'e.g., Father, Mother, Spouse',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: emailController,
                  decoration: const InputDecoration(
                    labelText: 'Email (optional)',
                    hintText: 'email@example.com',
                  ),
                  keyboardType: TextInputType.emailAddress,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (nameController.text
                    .trim()
                    .isEmpty ||
                    phoneController.text
                        .trim()
                        .isEmpty ||
                    relationController.text
                        .trim()
                        .isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text('Please fill all required fields')),
                  );
                  return;
                }

                setState(() {
                  _emergencyContacts.add(
                    EmergencyContact(
                      name: nameController.text.trim(),
                      phone: phoneController.text.trim(),
                      relation: relationController.text.trim(),
                      email: emailController.text
                          .trim()
                          .isEmpty
                          ? null
                          : emailController.text.trim(),
                      priority: _emergencyContacts.length + 1,
                    ),
                  );
                });
                Navigator.pop(context);
              },
              child: const Text('Add'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Profile'),
        actions: [
          if (_isLoading)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(16.0),
                child: SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                ),
              ),
            )
          else
            IconButton(
              icon: const Icon(Icons.check),
              onPressed: _saveProfile,
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Basic Information Section
            _SectionTitle('Basic Information'),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    TextFormField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        labelText: 'Full Name *',
                        prefixIcon: Icon(Icons.person),
                      ),
                      validator: (value) {
                        if (value == null || value
                            .trim()
                            .isEmpty) {
                          return 'Name is required';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _ageController,
                      decoration: const InputDecoration(
                        labelText: 'Age',
                        prefixIcon: Icon(Icons.cake),
                        hintText: 'Enter your age',
                      ),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value != null && value.isNotEmpty) {
                          final age = int.tryParse(value);
                          if (age == null || age < 1 || age > 150) {
                            return 'Enter a valid age';
                          }
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      decoration: const InputDecoration(
                        labelText: 'Gender',
                        prefixIcon: Icon(Icons.wc),
                      ),
                      initialValue: _selectedGender,
                      items: _genderOptions
                          .map((gender) =>
                          DropdownMenuItem(
                            value: gender,
                            child: Text(gender),
                          ))
                          .toList(),
                      onChanged: (value) {
                        setState(() => _selectedGender = value);
                      },
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      decoration: const InputDecoration(
                        labelText: 'Blood Group',
                        prefixIcon: Icon(Icons.bloodtype),
                      ),
                      initialValue: _selectedBloodGroup,
                      items: _bloodGroupOptions
                          .map((group) =>
                          DropdownMenuItem(
                            value: group,
                            child: Text(group),
                          ))
                          .toList(),
                      onChanged: (value) {
                        setState(() => _selectedBloodGroup = value);
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Medical Conditions Section
            _SectionTitle('Medical Conditions'),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (_medicalConditions.isEmpty)
                      const Text(
                        'No medical conditions added',
                        style: TextStyle(color: Colors.grey),
                      )
                    else
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _medicalConditions
                            .map((condition) =>
                            Chip(
                              label: Text(condition),
                              deleteIcon: const Icon(Icons.close, size: 18),
                              onDeleted: () {
                                setState(() {
                                  _medicalConditions.remove(condition);
                                });
                              },
                            ))
                            .toList(),
                      ),
                    const SizedBox(height: 12),
                    TextButton.icon(
                      onPressed: _showAddMedicalConditionDialog,
                      icon: const Icon(Icons.add),
                      label: const Text('Add Condition'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Emergency Contacts Section
            _SectionTitle('Emergency Contacts'),
            if (_emergencyContacts.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      const Text(
                        'No emergency contacts added',
                        style: TextStyle(color: Colors.grey),
                      ),
                      const SizedBox(height: 12),
                      TextButton.icon(
                        onPressed: _showAddEmergencyContactDialog,
                        icon: const Icon(Icons.add),
                        label: const Text('Add Contact'),
                      ),
                    ],
                  ),
                ),
              )
            else
              ...[
                ..._emergencyContacts
                    .asMap()
                    .entries
                    .map((entry) {
                  final index = entry.key;
                  final contact = entry.value;
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      leading: CircleAvatar(
                      backgroundColor: const Color(0xFFE3F2FD),
                      // Light blue color
                      child: Text(
                        '${index + 1}',
                        style: const TextStyle(
                          color: Color(0xFF2196F3), // Primary blue
                          fontWeight: FontWeight.bold,
                        ),
                        ),
                      ),
                      title: Text(contact.name),
                      subtitle: Text('${contact.relation} • ${contact.phone}'),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () {
                          setState(() {
                            _emergencyContacts.removeAt(index);
                          });
                        },
                      ),
                    ),
                  );
                }).toList(),
                const SizedBox(height: 8),
                TextButton.icon(
                  onPressed: _showAddEmergencyContactDialog,
                  icon: const Icon(Icons.add),
                  label: const Text('Add Another Contact'),
                ),
              ],
            const SizedBox(height: 32),

            // Save Button
            SizedBox(
              height: 56,
              child: ElevatedButton.icon(
                onPressed: _isLoading ? null : _saveProfile,
                icon: _isLoading
                    ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
                    : const Icon(Icons.save),
                label: Text(_isLoading ? 'Saving...' : 'Save Changes'),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;

  const _SectionTitle(this.title);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Color(0xFF2196F3),
        ),
      ),
    );
  }
}