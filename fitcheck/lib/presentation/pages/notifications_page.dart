import 'package:flutter/material.dart';

/// Bildirim modeli
class NotificationItem {
  final String title;
  final String message;
  final DateTime time;
  final IconData icon;
  final Color color;

  NotificationItem({
    required this.title,
    required this.message,
    required this.time,
    required this.icon,
    required this.color,
  });
}

/// Bildirimler sayfası
class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final notifications = _generateNotifications();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Bildirimler',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        elevation: 0,
        backgroundColor: Colors.transparent,
        automaticallyImplyLeading: false, // Navbar'dan geliyorsa back button olmamalı
        actions: [
          TextButton(
            onPressed: () {
              // Tümünü okundu olarak işaretle
            },
            child: const Text('Tümünü Temizle'),
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              const Color(0xFFFFF5E6).withValues(alpha: 0.6),
              const Color(0xFFE8F5FF).withValues(alpha: 0.6),
            ],
          ),
        ),
        child: notifications.isEmpty
            ? _buildEmptyState()
            : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: notifications.length,
                itemBuilder: (context, index) {
                  final notification = notifications[index];
                  return _buildNotificationCard(notification);
                },
              ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.notifications_none,
            size: 80,
            color: Colors.grey[300],
          ),
          const SizedBox(height: 16),
          Text(
            'Bildirim yok',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationCard(NotificationItem notification) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: notification.color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              notification.icon,
              color: notification.color,
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  notification.title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  notification.message,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _getTimeAgo(notification.time),
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[500],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<NotificationItem> _generateNotifications() {
    final now = DateTime.now();
    return [
      NotificationItem(
        title: 'Çamaşır Tamamlandı! 🎉',
        message: 'Bugün çamaşırdan 2 kıyafetiniz çıkardınız',
        time: now.subtract(const Duration(hours: 2)),
        icon: Icons.local_laundry_service,
        color: Colors.blue,
      ),
      NotificationItem(
        title: 'Seviye Atladınız! 🎊',
        message: 'Tebrikler! Level 5\'e ulaştınız',
        time: now.subtract(const Duration(days: 1)),
        icon: Icons.emoji_events,
        color: Colors.orange,
      ),
      NotificationItem(
        title: 'Yeni Arkadaş',
        message: 'Ayşe sizi arkadaş olarak ekledi',
        time: now.subtract(const Duration(days: 2)),
        icon: Icons.person_add,
        color: Colors.purple,
      ),
      NotificationItem(
        title: 'Dolap Dolu! 👗',
        message: 'Harika! Dolabınızda 25 kıyafet var',
        time: now.subtract(const Duration(days: 3)),
        icon: Icons.checkroom,
        color: Colors.green,
      ),
    ];
  }

  String _getTimeAgo(DateTime time) {
    final difference = DateTime.now().difference(time);
    
    if (difference.inDays > 0) {
      return '${difference.inDays} gün önce';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} saat önce';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} dakika önce';
    } else {
      return 'Şimdi';
    }
  }
}
