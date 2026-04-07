import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/notification_provider.dart';
import '../providers/auth_provider.dart';
import '../models/notification.dart';

/// DEMO SCREEN - Dùng để test notification system
/// Có thể xóa file này sau khi test xong
class NotificationDemoScreen extends StatelessWidget {
  const NotificationDemoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final notificationProvider = Provider.of<NotificationProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notification Demo'),
        backgroundColor: const Color(0xFF8D6748),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '📊 Status',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildStatusRow('Total:', '${notificationProvider.total}'),
                    _buildStatusRow('Unread:', '${notificationProvider.unreadCount}'),
                    _buildStatusRow('Current Page:', '${notificationProvider.currentPage}/${notificationProvider.totalPages}'),
                    _buildStatusRow('Loading:', notificationProvider.isLoading ? '⏳ Yes' : '✅ No'),
                    _buildStatusRow('Has More:', notificationProvider.hasMore ? '✅ Yes' : '❌ No'),
                    if (notificationProvider.errorMessage != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          '❌ Error: ${notificationProvider.errorMessage}',
                          style: const TextStyle(color: Colors.red, fontSize: 12),
                        ),
                      ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Actions Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '⚡ Actions',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    
                    // Fetch notifications
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: notificationProvider.isLoading
                            ? null
                            : () {
                                notificationProvider.fetchNotifications(
                                  token: authProvider.token,
                                );
                              },
                        icon: const Icon(Icons.refresh),
                        label: const Text('Fetch Notifications'),
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Load more
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: !notificationProvider.hasMore || notificationProvider.isLoading
                            ? null
                            : () {
                                notificationProvider.loadMore(
                                  token: authProvider.token,
                                );
                              },
                        icon: const Icon(Icons.add),
                        label: const Text('Load More'),
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Fetch unread count only
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          notificationProvider.fetchUnreadCount(
                            token: authProvider.token,
                          );
                        },
                        icon: const Icon(Icons.notifications_active),
                        label: const Text('Fetch Unread Count'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Mark all as read
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: notificationProvider.unreadCount == 0
                            ? null
                            : () async {
                                final result = await notificationProvider.markAllAsRead(
                                  token: authProvider.token,
                                );
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(result
                                          ? '✅ Marked all as read'
                                          : '❌ Failed to mark as read'),
                                    ),
                                  );
                                }
                              },
                        icon: const Icon(Icons.done_all),
                        label: const Text('Mark All as Read'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Start polling
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          notificationProvider.startPolling(
                            token: authProvider.token,
                            intervalSeconds: 10, // Test với 10s
                          );
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('🔄 Started polling (10s interval)'),
                            ),
                          );
                        },
                        icon: const Icon(Icons.play_arrow),
                        label: const Text('Start Polling (10s)'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Stop polling
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          notificationProvider.stopPolling();
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('⏹️ Stopped polling'),
                            ),
                          );
                        },
                        icon: const Icon(Icons.stop),
                        label: const Text('Stop Polling'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Notifications List
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '📋 Notifications (${notificationProvider.notifications.length})',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (notificationProvider.notifications.isEmpty)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.all(24.0),
                          child: Text(
                            'No notifications',
                            style: TextStyle(color: Colors.grey),
                          ),
                        ),
                      )
                    else
                      ...notificationProvider.notifications.map((notif) {
                        return _buildNotificationItem(
                          context,
                          notif,
                          authProvider.token,
                        );
                      }).toList(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(width: 8),
          Text(value),
        ],
      ),
    );
  }

  Widget _buildNotificationItem(
    BuildContext context,
    NotificationModel notif,
    String? token,
  ) {
    final notificationProvider = Provider.of<NotificationProvider>(context, listen: false);

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      color: notif.isRead ? Colors.white : Colors.blue.shade50,
      child: ListTile(
        title: Text(
          notif.title,
          style: TextStyle(
            fontWeight: notif.isRead ? FontWeight.normal : FontWeight.bold,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              notif.message,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Text(
              'Type: ${notif.type} | ${_formatDate(notif.createdAt)}',
              style: const TextStyle(fontSize: 11, color: Colors.grey),
            ),
          ],
        ),
        trailing: notif.isRead
            ? const Icon(Icons.check, color: Colors.green)
            : IconButton(
                icon: const Icon(Icons.check_circle_outline),
                onPressed: () async {
                  final result = await notificationProvider.markAsRead(
                    token: token,
                    notificationId: notif.id,
                  );
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(result
                            ? '✅ Marked as read'
                            : '❌ Failed'),
                      ),
                    );
                  }
                },
              ),
        onTap: () {
          showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: Text(notif.title),
              content: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(notif.message),
                    const SizedBox(height: 16),
                    Text('Type: ${notif.type}', style: const TextStyle(fontSize: 12)),
                    Text('ID: ${notif.id}', style: const TextStyle(fontSize: 12)),
                    Text('Is Read: ${notif.isRead}', style: const TextStyle(fontSize: 12)),
                    Text('Created: ${notif.createdAt}', style: const TextStyle(fontSize: 12)),
                    if (notif.sender != null)
                      Text('Sender: ${notif.sender!.name}', style: const TextStyle(fontSize: 12)),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Close'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return '${date.day}/${date.month}/${date.year}';
  }
}
