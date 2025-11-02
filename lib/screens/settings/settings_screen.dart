import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:health_wellness/core/theme/app_theme.dart';
import 'package:health_wellness/providers/auth_provider.dart';
import 'package:health_wellness/providers/notification_provider.dart';
import 'package:health_wellness/core/services/firestore_service.dart';
import 'package:health_wellness/models/user_model.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  bool _isUpdating = false;

  Future<void> _updateSetting(
      BuildContext context, Function(UserSettings) update) async {
    final authProvider = context.read<AuthProvider>();
    final user = authProvider.currentUser;

    if (user == null) return;

    setState(() => _isUpdating = true);

    try {
      final currentSettings = user.settings ?? UserSettings();
      final newSettings = update(currentSettings);

      await _firestoreService.updateUserSettings(user.uid, newSettings);

      // Update notification provider settings
      final notifProvider = context.read<NotificationProvider>();
      notifProvider.updateNotificationSettings(
        notificationsEnabled: newSettings.notificationsEnabled,
        medicineReminders: newSettings.medicineReminders,
        healthAlerts: newSettings.healthAlerts,
      );

      // Refresh user data
      await authProvider.reloadUser();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Settings updated successfully')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to update settings: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isUpdating = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;
    final settings = user?.settings ?? UserSettings();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: Stack(
        children: [
          ListView(
            children: [
              // Notifications Section
              _SectionHeader('Notifications'),
              _SettingTile(
                icon: Icons.notifications,
                title: 'Push Notifications',
                subtitle: 'Receive notifications',
                trailing: Switch(
                  value: settings.notificationsEnabled,
                  onChanged: _isUpdating
                      ? null
                      : (value) {
                          _updateSetting(
                              context,
                              (s) => s.copyWith(
                                    notificationsEnabled: value,
                                  ));
                        },
                ),
              ),
              _SettingTile(
                icon: Icons.medication,
                title: 'Medicine Reminders',
                subtitle: 'Alert for medicine times',
                trailing: Switch(
                  value: settings.medicineReminders,
                  onChanged: _isUpdating
                      ? null
                      : (value) {
                          _updateSetting(
                              context,
                              (s) => s.copyWith(
                                    medicineReminders: value,
                                  ));
                        },
                ),
              ),
              _SettingTile(
                icon: Icons.favorite,
                title: 'Health Alerts',
                subtitle: 'Notify for abnormal readings',
                trailing: Switch(
                  value: settings.healthAlerts,
                  onChanged: _isUpdating
                      ? null
                      : (value) {
                          _updateSetting(
                              context,
                              (s) => s.copyWith(
                                    healthAlerts: value,
                                  ));
                        },
                ),
              ),
              const Divider(),

              // Privacy Section
              _SectionHeader('Privacy & Safety'),
              _SettingTile(
                icon: Icons.location_on,
                title: 'Location Sharing',
                subtitle: 'Share location with family',
                trailing: Switch(
                  value: settings.locationSharing,
                  onChanged: _isUpdating
                      ? null
                      : (value) {
                          _updateSetting(
                              context,
                              (s) => s.copyWith(
                                    locationSharing: value,
                                  ));
                        },
                ),
              ),
              _SettingTile(
                icon: Icons.contacts,
                title: 'Emergency Contacts',
                subtitle: 'Manage your emergency contacts',
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content:
                            Text('Emergency contacts management coming soon')),
                  );
                },
              ),
              const Divider(),

              // Appearance Section
              _SectionHeader('Appearance'),
              _SettingTile(
                icon: Icons.dark_mode,
                title: 'Dark Mode',
                subtitle: 'Use dark theme',
                trailing: Switch(
                  value: settings.darkMode,
                  onChanged: _isUpdating
                      ? null
                      : (value) {
                          _updateSetting(
                              context,
                              (s) => s.copyWith(
                                    darkMode: value,
                                  ));
                        },
                ),
              ),
              _SettingTile(
                icon: Icons.language,
                title: 'Language',
                subtitle:
                    settings.language == 'en' ? 'English' : settings.language,
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  _showLanguagePicker(context, settings);
                },
              ),
              const Divider(),

              // Units Section
              _SectionHeader('Measurement Units'),
              _SettingTile(
                icon: Icons.straighten,
                title: 'Units',
                subtitle: settings.measurementUnit == 'metric'
                    ? 'Metric (kg, cm)'
                    : 'Imperial (lb, in)',
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  _showUnitsPicker(context, settings);
                },
              ),
              const Divider(),

              // About Section
              _SectionHeader('About'),
              _SettingTile(
                icon: Icons.info,
                title: 'About App',
                subtitle: 'Version 1.0.0',
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  _showAboutDialog(context);
                },
              ),
              _SettingTile(
                icon: Icons.privacy_tip,
                title: 'Privacy Policy',
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Privacy Policy coming soon')),
                  );
                },
              ),
              _SettingTile(
                icon: Icons.description,
                title: 'Terms of Service',
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text('Terms of Service coming soon')),
                  );
                },
              ),
              const Divider(),

              // Danger Zone
              _SectionHeader('Account'),
              _SettingTile(
                icon: Icons.logout,
                title: 'Logout',
                subtitle: 'Sign out of your account',
                trailing: const Icon(Icons.chevron_right, color: Colors.red),
                onTap: () async {
                  final confirmed = await showDialog<bool>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Logout'),
                      content: const Text('Are you sure you want to logout?'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: const Text('Cancel'),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(context, true),
                          style:
                              TextButton.styleFrom(foregroundColor: Colors.red),
                          child: const Text('Logout'),
                        ),
                      ],
                    ),
                  );

                  if (confirmed == true && context.mounted) {
                    await context.read<AuthProvider>().signOut();
                    Navigator.pushReplacementNamed(context, '/login');
                  }
                },
              ),
              _SettingTile(
                icon: Icons.delete_forever,
                title: 'Delete Account',
                subtitle: 'Permanently delete your account',
                trailing: const Icon(Icons.chevron_right, color: Colors.red),
                titleColor: Colors.red,
                onTap: () {
                  _showDeleteAccountDialog(context);
                },
              ),
              const SizedBox(height: 32),
            ],
          ),
          if (_isUpdating)
            Container(
              color: Colors.black26,
              child: const Center(
                child: CircularProgressIndicator(),
              ),
            ),
        ],
      ),
    );
  }

  void _showLanguagePicker(BuildContext context, UserSettings settings) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Language'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RadioListTile<String>(
              title: const Text('English'),
              value: 'en',
              groupValue: settings.language,
              onChanged: (value) {
                Navigator.pop(context);
                if (value != null) {
                  _updateSetting(context, (s) => s.copyWith(language: value));
                }
              },
            ),
            RadioListTile<String>(
              title: const Text('Spanish'),
              value: 'es',
              groupValue: settings.language,
              onChanged: (value) {
                Navigator.pop(context);
                if (value != null) {
                  _updateSetting(context, (s) => s.copyWith(language: value));
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showUnitsPicker(BuildContext context, UserSettings settings) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Measurement Units'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RadioListTile<String>(
              title: const Text('Metric (kg, cm)'),
              value: 'metric',
              groupValue: settings.measurementUnit,
              onChanged: (value) {
                Navigator.pop(context);
                if (value != null) {
                  _updateSetting(
                      context, (s) => s.copyWith(measurementUnit: value));
                }
              },
            ),
            RadioListTile<String>(
              title: const Text('Imperial (lb, in)'),
              value: 'imperial',
              groupValue: settings.measurementUnit,
              onChanged: (value) {
                Navigator.pop(context);
                if (value != null) {
                  _updateSetting(
                      context, (s) => s.copyWith(measurementUnit: value));
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showAboutDialog(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: 'Health & Wellness',
      applicationVersion: '1.0.0',
      applicationIcon: const FlutterLogo(size: 64),
      children: [
        const Text(
            'A comprehensive health management app for tracking your wellness journey.'),
      ],
    );
  }

  void _showDeleteAccountDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Account'),
        content: const Text(
          'This action cannot be undone. All your data will be permanently deleted.',
          style: TextStyle(color: Colors.red),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                    content: Text('Account deletion feature coming soon')),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete Account'),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader(this.title);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: AppTheme.primaryColor,
        ),
      ),
    );
  }
}

class _SettingTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final Color? titleColor;

  const _SettingTile({
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.titleColor,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: titleColor ?? Colors.grey[700]),
      title: Text(title, style: TextStyle(color: titleColor)),
      subtitle: subtitle != null ? Text(subtitle!) : null,
      trailing: trailing,
      onTap: onTap,
    );
  }
}