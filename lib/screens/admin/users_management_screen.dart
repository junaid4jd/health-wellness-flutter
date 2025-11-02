import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/user_model.dart';
import '../../core/theme/app_theme.dart';

class UsersManagementScreen extends StatefulWidget {
  const UsersManagementScreen({Key? key}) : super(key: key);

  @override
  State<UsersManagementScreen> createState() => _UsersManagementScreenState();
}

class _UsersManagementScreenState extends State<UsersManagementScreen> {
  String _selectedRole = 'all';
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  bool _isLoading = false;
  List<UserModel> _users = [];

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  Future<void> _loadUsers() async {
    setState(() => _isLoading = true);

    // Simulated data - replace with Firebase query
    await Future.delayed(const Duration(seconds: 1));

    setState(() {
      _users = [
        UserModel(uid: '1',
            name: 'John Patient',
            email: 'john@example.com',
            role: 'patient',
            isApproved: true,
            createdAt: DateTime.now()),
        UserModel(uid: '2',
            name: 'Dr. Sarah',
            email: 'sarah@example.com',
            role: 'doctor',
            isApproved: true,
            createdAt: DateTime.now()),
        UserModel(uid: '3',
            name: 'Dr. Mike',
            email: 'mike@example.com',
            role: 'doctor',
            isApproved: false,
            createdAt: DateTime.now()),
        UserModel(uid: '4',
            name: 'Jane Patient',
            email: 'jane@example.com',
            role: 'patient',
            isApproved: true,
            createdAt: DateTime.now()),
        UserModel(uid: '5',
            name: 'Admin User',
            email: 'admin@example.com',
            role: 'admin',
            isApproved: true,
            createdAt: DateTime.now()),
      ];
      _isLoading = false;
    });
  }

  List<UserModel> get _filteredUsers {
    var filtered = _users;

    if (_selectedRole != 'all') {
      filtered = filtered.where((u) => u.role == _selectedRole).toList();
    }

    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((u) {
        return u.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            u.email.toLowerCase().contains(_searchQuery.toLowerCase());
      }).toList();
    }

    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Users Management'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadUsers,
          ),
        ],
      ),
      body: Column(
        children: [
          _buildSearchBar(),
          _buildRoleFilter(),
          _buildStatsBar(),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filteredUsers.isEmpty
                ? _buildEmptyState()
                : RefreshIndicator(
              onRefresh: _loadUsers,
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _filteredUsers.length,
                itemBuilder: (context, index) {
                  return _buildUserCard(_filteredUsers[index]);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          hintText: 'Search users...',
          prefixIcon: const Icon(Icons.search),
          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
            icon: const Icon(Icons.clear),
            onPressed: () {
              _searchController.clear();
              setState(() => _searchQuery = '');
            },
          )
              : null,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        onChanged: (value) {
          setState(() => _searchQuery = value);
        },
      ),
    );
  }

  Widget _buildRoleFilter() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          _buildRoleChip('all', 'All Users'),
          _buildRoleChip('patient', 'Patients'),
          _buildRoleChip('doctor', 'Doctors'),
          _buildRoleChip('admin', 'Admins'),
        ],
      ),
    );
  }

  Widget _buildRoleChip(String role, String label) {
    final isSelected = _selectedRole == role;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (selected) {
          setState(() => _selectedRole = role);
        },
        backgroundColor: Colors.grey.shade200,
        selectedColor: AppTheme.primaryColor,
        labelStyle: TextStyle(
          color: isSelected ? Colors.white : Colors.black87,
        ),
      ),
    );
  }

  Widget _buildStatsBar() {
    final patients = _users
        .where((u) => u.role == 'patient')
        .length;
    final doctors = _users
        .where((u) => u.role == 'doctor')
        .length;
    final pending = _users
        .where((u) => !u.isApproved)
        .length;

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem('Total', _users.length.toString(), Colors.blue),
          _buildStatItem('Patients', patients.toString(), Colors.green),
          _buildStatItem('Doctors', doctors.toString(), Colors.purple),
          _buildStatItem('Pending', pending.toString(), Colors.orange),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey.shade600,
          ),
        ),
      ],
    );
  }

  Widget _buildUserCard(UserModel user) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: _getRoleColor(user.role).withOpacity(0.2),
              child: Text(
                user.name[0].toUpperCase(),
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: _getRoleColor(user.role),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        user.name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 8),
                      _buildRoleBadge(user.role),
                      if (!user.isApproved) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.orange,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Text(
                            'PENDING',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    user.email,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
            PopupMenuButton<String>(
              onSelected: (value) => _handleMenuAction(value, user),
              itemBuilder: (context) =>
              [
                const PopupMenuItem(value: 'view', child: Text('View Details')),
                if (!user.isApproved)
                  const PopupMenuItem(value: 'approve', child: Text('Approve')),
                if (user.isApproved)
                  const PopupMenuItem(value: 'suspend', child: Text('Suspend')),
                const PopupMenuItem(
                  value: 'delete',
                  child: Text('Delete', style: TextStyle(color: Colors.red)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRoleBadge(String role) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: _getRoleColor(role),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        role.toUpperCase(),
        style: const TextStyle(
          color: Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Color _getRoleColor(String role) {
    switch (role) {
      case 'patient':
        return Colors.green;
      case 'doctor':
        return Colors.purple;
      case 'admin':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.people_outline, size: 80, color: Colors.grey.shade400),
          const SizedBox(height: 16),
          Text(
            'No users found',
            style: TextStyle(fontSize: 18, color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }

  void _handleMenuAction(String action, UserModel user) {
    switch (action) {
      case 'view':
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Viewing ${user.name}\'s details...')),
        );
        break;
      case 'approve':
        _showApprovalDialog(user);
        break;
      case 'suspend':
        _showSuspendDialog(user);
        break;
      case 'delete':
        _showDeleteDialog(user);
        break;
    }
  }

  void _showApprovalDialog(UserModel user) {
    showDialog(
      context: context,
      builder: (context) =>
          AlertDialog(
            title: const Text('Approve User'),
            content: Text('Approve ${user.name} as a ${user.role}?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  setState(() {
                    final index = _users.indexWhere((u) => u.uid == user.uid);
                    _users[index] = UserModel(
                      uid: user.uid,
                      name: user.name,
                      email: user.email,
                      role: user.role,
                      isApproved: true,
                  createdAt: user.createdAt,
                );
                  });
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('${user.name} approved')),
                  );
                },
                child: const Text('Approve'),
              ),
            ],
          ),
    );
  }

  void _showSuspendDialog(UserModel user) {
    showDialog(
      context: context,
      builder: (context) =>
          AlertDialog(
            title: const Text('Suspend User'),
            content: Text('Suspend ${user.name}\'s account?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('${user.name} suspended')),
                  );
                },
                child: const Text(
                    'Suspend', style: TextStyle(color: Colors.orange)),
              ),
            ],
          ),
    );
  }

  void _showDeleteDialog(UserModel user) {
    showDialog(
      context: context,
      builder: (context) =>
          AlertDialog(
            title: const Text('Delete User'),
            content: Text('Permanently delete ${user.name}?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  setState(() {
                    _users.removeWhere((u) => u.uid == user.uid);
                  });
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('${user.name} deleted')),
                  );
                },
                child: const Text(
                    'Delete', style: TextStyle(color: Colors.red)),
              ),
            ],
          ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}
