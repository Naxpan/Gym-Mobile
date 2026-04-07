import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/notification_provider.dart';
import '../providers/auth_provider.dart';
import '../models/notification.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  final Color mainVintage = const Color(0xFF8D6748);
  final Color lightVintage = const Color(0xFFF5E9DA);
  final Color accentVintage = const Color(0xFFC2B280);
  
  final ScrollController _scrollController = ScrollController();
  bool _isLoadingMore = false;

  @override
  void initState() {
    super.initState();
    _loadNotifications();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _loadNotifications() {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final notificationProvider = Provider.of<NotificationProvider>(context, listen: false);
    print('📱 NotificationScreen: Loading notifications...');
    notificationProvider.fetchNotifications(token: authProvider.token);
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
      _loadMore();
    }
  }

  Future<void> _loadMore() async {
    if (_isLoadingMore) return;
    
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final notificationProvider = Provider.of<NotificationProvider>(context, listen: false);
    
    if (notificationProvider.hasMore && !notificationProvider.isLoading) {
      setState(() => _isLoadingMore = true);
      await notificationProvider.loadMore(token: authProvider.token);
      setState(() => _isLoadingMore = false);
    }
  }

  Future<void> _refresh() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final notificationProvider = Provider.of<NotificationProvider>(context, listen: false);
    await notificationProvider.refresh(token: authProvider.token);
  }

  // Sample notifications - BACKUP (nếu API chưa có)
  final List<Map<String, dynamic>> _sampleNotifications = [
    {
      'type': 'class',
      'icon': Icons.fitness_center,
      'color': Colors.blue,
      'title': 'Lớp Yoga sắp bắt đầu',
      'message': 'Lớp Yoga của bạn sẽ bắt đầu trong 30 phút tại phòng B2',
      'time': DateTime.now().subtract(const Duration(minutes: 15)),
      'isRead': false,
    },
    {
      'type': 'membership',
      'icon': Icons.card_membership,
      'color': Colors.orange,
      'title': 'Gói thành viên sắp hết hạn',
      'message': 'Gói thành viên của bạn sẽ hết hạn vào 05/11/2025',
      'time': DateTime.now().subtract(const Duration(hours: 2)),
      'isRead': false,
    },
    {
      'type': 'payment',
      'icon': Icons.payment,
      'color': Colors.green,
      'title': 'Thanh toán thành công',
      'message': 'Bạn đã thanh toán thành công 500,000đ cho gói Premium',
      'time': DateTime.now().subtract(const Duration(hours: 5)),
      'isRead': true,
    },
    {
      'type': 'promotion',
      'icon': Icons.local_offer,
      'color': Colors.red,
      'title': 'Ưu đãi đặc biệt',
      'message': 'Giảm 20% cho tất cả các gói thành viên trong tháng này',
      'time': DateTime.now().subtract(const Duration(days: 1)),
      'isRead': true,
    },
    {
      'type': 'schedule',
      'icon': Icons.calendar_today,
      'color': Colors.purple,
      'title': 'Thay đổi lịch học',
      'message': 'Lớp Cardio ngày mai đã được đổi từ 6:00 sang 7:00',
      'time': DateTime.now().subtract(const Duration(days: 2)),
      'isRead': true,
    },
  ];

  String _formatTime(DateTime time) {
    final now = DateTime.now();
    final difference = now.difference(time);

    if (difference.inMinutes < 1) {
      return 'Vừa xong';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes} phút trước';
    } else if (difference.inHours < 24) {
      return '${difference.inHours} giờ trước';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} ngày trước';
    } else {
      return '${time.day.toString().padLeft(2, '0')}/${time.month.toString().padLeft(2, '0')}/${time.year}';
    }
  }

  IconData _getIconByType(String type) {
    switch (type.toLowerCase()) {
      case 'payment':
      case 'class-payment-confirmed':
        return Icons.payment;
      case 'payment-rejected':
        return Icons.cancel_outlined;
      case 'membership-payment-confirmed':
      case 'membership':
        return Icons.card_membership;
      case 'schedule':
        return Icons.schedule;
      case 'attendance':
        return Icons.check_circle;
      case 'maintenance':
      case 'maintenance_scheduled':
      case 'maintenance_assigned':
      case 'maintenance_completed':
        return Icons.build;
      case 'issue_reported':
      case 'issue_acknowledged':
      case 'issue_resolved':
        return Icons.report_problem;
      case 'equipment':
        return Icons.fitness_center;
      case 'room':
        return Icons.meeting_room;
      case 'class':
        return Icons.class_;
      default:
        return Icons.notifications;
    }
  }

  Color _getColorByType(String type) {
    switch (type.toLowerCase()) {
      case 'payment':
      case 'class-payment-confirmed':
        return Colors.green;
      case 'payment-rejected':
        return Colors.red;
      case 'membership-payment-confirmed':
      case 'membership':
        return const Color(0xFF8D6748); // mainVintage
      case 'schedule':
        return Colors.blue;
      case 'attendance':
        return Colors.orange;
      case 'maintenance':
      case 'maintenance_scheduled':
      case 'maintenance_assigned':
      case 'maintenance_completed':
        return Colors.purple;
      case 'issue_reported':
      case 'issue_acknowledged':
      case 'issue_resolved':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final notificationProvider = Provider.of<NotificationProvider>(context);
    
    final notifications = notificationProvider.notifications;
    final unreadCount = notificationProvider.unreadCount;
    final isLoading = notificationProvider.isLoading;
    final errorMessage = notificationProvider.errorMessage;
    
    // Debug log
    print('📊 NotificationScreen build:');
    print('  - Notifications count: ${notifications.length}');
    print('  - Unread count: $unreadCount');
    print('  - Is loading: $isLoading');
    print('  - Error: $errorMessage');

    return Scaffold(
      backgroundColor: lightVintage,
      appBar: AppBar(
        backgroundColor: mainVintage,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Thông báo',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        actions: [
          if (unreadCount > 0)
            TextButton(
              onPressed: () async {
                final result = await notificationProvider.markAllAsRead(token: authProvider.token);
                if (result && mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('✅ Đã đánh dấu tất cả là đã đọc'),
                      duration: Duration(seconds: 2),
                      backgroundColor: Colors.green,
                    ),
                  );
                }
              },
              child: const Text(
                'Đọc tất cả',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: _refresh,
            tooltip: 'Tải lại',
          ),
        ],
      ),
      body: isLoading && notifications.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : errorMessage != null && notifications.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.error_outline,
                        size: 80,
                        color: Colors.red.withOpacity(0.5),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Lỗi tải thông báo',
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.grey[700],
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 32),
                        child: Text(
                          errorMessage,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton.icon(
                        onPressed: _loadNotifications,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Thử lại'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: mainVintage,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                        ),
                      ),
                    ],
                  ),
                )
              : notifications.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.notifications_none,
                            size: 100,
                            color: mainVintage.withOpacity(0.3),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Không có thông báo',
                            style: TextStyle(
                              fontSize: 18,
                              color: Colors.grey[600],
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Bạn chưa có thông báo nào',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[500],
                            ),
                          ),
                        ],
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: _refresh,
                      color: mainVintage,
                      child: ListView.builder(
                        controller: _scrollController,
                        padding: const EdgeInsets.all(16),
                        itemCount: notifications.length + 1, // +1 for header (if unread > 0) or loading indicator
                        itemBuilder: (context, index) {
                          // First item: header showing unread count (if any)
                          if (index == 0 && unreadCount > 0) {
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 16),
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                    decoration: BoxDecoration(
                                      color: Colors.red,
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      '$unreadCount chưa đọc',
                                      style: const TextStyle(
                                        fontSize: 13,
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }
                          
                          // Calculate actual notification index
                          final notifIndex = unreadCount > 0 ? index - 1 : index;
                          
                          // If out of range, show loading indicator or nothing
                          if (notifIndex >= notifications.length) {
                            // Show loading only if hasMore
                            if (notificationProvider.hasMore) {
                              return const Padding(
                                padding: EdgeInsets.all(16.0),
                                child: Center(child: CircularProgressIndicator()),
                              );
                            }
                            // Otherwise, return empty container
                            return const SizedBox.shrink();
                          }
                          
                          // Show notification item
                          final notification = notifications[notifIndex];
                          return _buildNotificationItem(
                            notification: notification,
                            onTap: () async {
                              if (!notification.isRead) {
                                await notificationProvider.markAsRead(
                                  token: authProvider.token,
                                  notificationId: notification.id,
                                );
                              }
                              // TODO: Navigate to related screen based on type
                              _handleNotificationTap(notification);
                            },
                          );
                        },
                      ),
                    ),
    );
  }

  void _handleNotificationTap(NotificationModel notification) {
    // TODO: Navigate to related screen based on notification type
    // Example:
    // switch (notification.type) {
    //   case 'payment':
    //     Navigator.push(context, MaterialPageRoute(
    //       builder: (context) => PaymentDetailScreen(paymentId: notification.relatedId)
    //     ));
    //     break;
    //   case 'schedule':
    //   case 'class':
    //     Navigator.push(context, MaterialPageRoute(
    //       builder: (context) => ClassDetailScreen(classId: notification.relatedId)
    //     ));
    //     break;
    //   // ... other cases
    // }
    
    // For now, just show a dialog with full message
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(_getIconByType(notification.type), color: _getColorByType(notification.type)),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                notification.title,
                style: const TextStyle(fontSize: 18),
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                notification.message,
                style: const TextStyle(fontSize: 15, height: 1.5),
              ),
              const SizedBox(height: 16),
              if (notification.sender != null) ...[
                const Divider(),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.person, size: 16, color: Colors.grey),
                    const SizedBox(width: 8),
                    Text(
                      'Từ: ${notification.sender!.name}',
                      style: const TextStyle(fontSize: 13, color: Colors.grey),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.access_time, size: 16, color: Colors.grey),
                  const SizedBox(width: 8),
                  Text(
                    _formatTime(notification.createdAt),
                    style: const TextStyle(fontSize: 13, color: Colors.grey),
                  ),
                ],
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Đóng'),
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationItem({
    required NotificationModel notification,
    required VoidCallback onTap,
  }) {
    final icon = _getIconByType(notification.type);
    final color = _getColorByType(notification.type);
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: notification.isRead ? Colors.white : accentVintage.withOpacity(0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: notification.isRead
              ? Colors.grey[300]!
              : mainVintage.withOpacity(0.4),
          width: notification.isRead ? 1 : 2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Icon
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: color,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              // Content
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
                                  ? FontWeight.w600
                                  : FontWeight.bold,
                              color: mainVintage,
                            ),
                          ),
                        ),
                        if (!notification.isRead)
                          Container(
                            width: 10,
                            height: 10,
                            decoration: const BoxDecoration(
                              color: Colors.red,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      notification.message,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[700],
                        height: 1.4,
                      ),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(Icons.access_time, size: 12, color: Colors.grey[500]),
                        const SizedBox(width: 4),
                        Text(
                          _formatTime(notification.createdAt),
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[500],
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                        if (notification.sender != null) ...[
                          const SizedBox(width: 12),
                          Icon(Icons.person_outline, size: 12, color: Colors.grey[500]),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              notification.sender!.name,
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[500],
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
