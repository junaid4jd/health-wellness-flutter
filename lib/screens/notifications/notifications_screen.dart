import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/notification_provider.dart';
import '../../models/notification_model.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({Key? key}) : super(key: key);

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  String _selectedFilter = 'all';

  @override
  void initState() {
    super.initState();
  }

  List<NotificationModel> _getFilteredNotifications(
      NotificationProvider provider) {
    if (_selectedFilter == 'all') return provider.notifications;
    if (_selectedFilter == 'unread') {
      return provider.unreadNotifications;
    }
    return provider.getNotificationsByType(_selectedFilter);
  }

  @override
  Widget build(BuildContext context) {
    final notificationProvider = context.watch<NotificationProvider>();
    final filteredNotifications =
        _getFilteredNotifications(notificationProvider);
    final unreadCount = notificationProvider.unreadCount;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Notifications'),
            if (unreadCount > 0)
              Text(
                '$unreadCount unread',
                style: const TextStyle(fontSize: 12, color: Colors.white70),
              ),
          ],
        ),
        actions: [
          if (unreadCount > 0)
            TextButton(
              onPressed: () => notificationProvider.markAllAsRead(),
              child: const Text(
                'Mark all read',
                style: TextStyle(color: Colors.white),
              ),
            ),
          PopupMenuButton<String>(
            onSelected: (value) =>
                _handleMenuAction(value, notificationProvider),
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'clear_all', child: Text('Clear all')),
              const PopupMenuItem(
                  value: 'clear_read', child: Text('Clear read')),
              const PopupMenuItem(
                  value: 'settings', child: Text('Notification settings')),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          _buildFilterChips(notificationProvider),
          Expanded(
            child: notificationProvider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : filteredNotifications.isEmpty
                    ? _buildEmptyState()
                    : RefreshIndicator(
                        onRefresh: () async {
                          // Notifications auto-refresh via stream
                        },
                        child: ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: filteredNotifications.length,
                          itemBuilder: (context, index) {
                            return _buildNotificationCard(
                              filteredNotifications[index],
                              notificationProvider,
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChips(NotificationProvider provider) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          _buildFilterChip('all', 'All', Icons.notifications, provider),
          _buildFilterChip('unread', 'Unread', Icons.circle, provider,
              showBadge: true),
          _buildFilterChip('medicine', 'Medicine', Icons.medication, provider),
          _buildFilterChip('chat', 'Messages', Icons.chat, provider),
          _buildFilterChip('health', 'Health', Icons.favorite, provider),
          _buildFilterChip(
              'appointment', 'Appointments', Icons.event, provider),
        ],
      ),
    );
  }

  Widget _buildFilterChip(
    String value,
    String label,
    IconData icon,
    NotificationProvider provider, {
    bool showBadge = false,
  }) {
    final isSelected = _selectedFilter == value;
    final count = showBadge ? provider.unreadCount : 0;

    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        avatar: Badge(
          label: Text(count.toString(), style: const TextStyle(fontSize: 10)),
          isLabelVisible: showBadge && count > 0,
          child: Icon(icon, size: 18),
        ),
        label: Text(label),
        selected: isSelected,
        onSelected: (selected) {
          setState(() => _selectedFilter = value);
        },
        backgroundColor: Colors.grey.shade200,
        selectedColor: AppTheme.primaryColor,
        labelStyle: TextStyle(
          color: isSelected ? Colors.white : Colors.black87,
        ),
      ),
    );
  }

  Widget _buildNotificationCard(
    NotificationModel notification,
    NotificationProvider provider,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      color: notification.isRead ? null : Colors.blue.shade50,
      child: InkWell(
        onTap: () => _handleNotificationTap(notification, provider),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color:
                      _getNotificationColor(notification.type).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  _getNotificationIcon(notification.type),
                  color: _getNotificationColor(notification.type),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            notification.title,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: notification.isRead
                                  ? FontWeight.normal
                                  : FontWeight.bold,
                            ),
                          ),
                        ),
                        if (!notification.isRead)
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: Colors.blue,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      notification.message,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _formatTimestamp(notification.timestamp),
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade500,
                      ),
                    ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                onSelected: (value) =>
                    _handleNotificationAction(value, notification, provider),
                itemBuilder: (context) => [
                  if (!notification.isRead)
                    const PopupMenuItem(
                        value: 'mark_read', child: Text('Mark as read')),
                  const PopupMenuItem(value: 'delete', child: Text('Delete')),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.notifications_none, size: 80, color: Colors.grey.shade400),
          const SizedBox(height: 16),
          Text(
            _selectedFilter == 'unread'
                ? 'No unread notifications'
                : 'No notifications',
            style: TextStyle(fontSize: 18, color: Colors.grey.shade600),
          ),
          const SizedBox(height: 8),
          Text(
            'You\'re all caught up!',
            style: TextStyle(color: Colors.grey.shade400),
          ),
        ],
      ),
    );
  }

  IconData _getNotificationIcon(String type) {
    switch (type) {
      case 'medicine':
        return Icons.medication;
      case 'chat':
        return Icons.chat_bubble;
      case 'health':
        return Icons.favorite;
      case 'appointment':
        return Icons.event;
      case 'sleep':
        return Icons.bedtime;
      default:
        return Icons.notifications;
    }
  }

  Color _getNotificationColor(String type) {
    switch (type) {
      case 'medicine':
        return Colors.orange;
      case 'chat':
        return Colors.blue;
      case 'health':
        return Colors.red;
      case 'appointment':
        return Colors.purple;
      case 'sleep':
        return Colors.indigo;
      default:
        return Colors.grey;
    }
  }

  String _formatTimestamp(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inMinutes < 1) return 'Just now';
    if (difference.inMinutes < 60) return '${difference.inMinutes}m ago';
    if (difference.inHours < 24) return '${difference.inHours}h ago';
    if (difference.inDays < 7) return '${difference.inDays}d ago';
    return DateFormat('MMM dd, yyyy').format(timestamp);
  }

  void _handleNotificationTap(
      NotificationModel notification, NotificationProvider provider) {
    if (!notification.isRead) {
      provider.markAsRead(notification.id);
    }

    // Handle navigation based on notification type
    if (notification.actionUrl != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Opening ${notification.title}...')),
      );
      // TODO: Navigate based on actionUrl
    }
  }

  void _handleNotificationAction(
    String action,
    NotificationModel notification,
    NotificationProvider provider,
  ) {
    switch (action) {
      case 'mark_read':
        provider.markAsRead(notification.id);
        break;
      case 'delete':
        provider.deleteNotification(notification.id);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Notification deleted')),
        );
        break;
    }
  }

  void _handleMenuAction(String action, NotificationProvider provider) {
    switch (action) {
      case 'clear_all':
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Clear All Notifications'),
            content: const Text(
                'Are you sure you want to delete all notifications?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () {
                  provider.clearAllNotifications();
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('All notifications cleared')),
                  );
                },
                style: TextButton.styleFrom(foregroundColor: Colors.red),
                child: const Text('Clear All'),
              ),
            ],
          ),
        );
        break;
      case 'clear_read':
        provider.clearReadNotifications();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Read notifications cleared')),
        );
        break;
      case 'settings':
        Navigator.pushNamed(context, '/settings');
        break;
    }
  }
}
