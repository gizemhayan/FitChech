import 'package:flutter/material.dart';
import 'dart:math';

/// Kullanıcıya özelleştirilmiş bildirimler ve motivasyon mesajları
class NotificationCardWidget extends StatelessWidget {
  final String userName;

  const NotificationCardWidget({
    super.key,
    this.userName = 'Gizem',
  });

  // Rastgele bildirim seç
  String _getRandomNotification() {
    final notifications = [
      'O yırtık mavi pantolon senin için can atıyor! Yıkama zamanı 💙',
      'Bugün pembe elbisen üzgün, 5 gündür dolabın derinliklerinde kaybolmuş 🌸',
      'Siyah gömleğinle 15 farklı evren yaratabilirsin! Dene bakalım ✨',
      'Streak\'in ateş gibi! 7 gün üst üste devam 🔥',
      'Gardırobun seninle konuşmak istiyor... 3 yeni kombin fikri var! 💭',
      'Plot twist: Bugün renkli bir şeyler giy, kendini şaşırt! 🎨',
      'Level 5 patronu: Yeni özellikler kilidini açtı! Boss\'u yendin 🎮',
      'Bugünün ana karakteri sensin, kıyafetini ona göre seç 🎬',
      'O selfie çekilmeyi bekliyor, bugün çok şıksın! 📸',
      'Premium kombin kutusu açıldı! İçinde neler var acaba? 🎁',
      '10 puan daha, yeni rozet senin olacak! Hadi biraz daha 🏆',
      'Bugün minimalist mi gideceksin, yoksa maximalizma mı? 🤔',
    ];
    return notifications[Random().nextInt(notifications.length)];
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFFE53935).withOpacity(0.1),
            const Color(0xFFD81B60).withOpacity(0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFE53935).withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          // İkon
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: const Color(0xFFE53935).withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.notifications_active,
              color: Color(0xFFE53935),
              size: 28,
            ),
          ),
          const SizedBox(width: 16),
          // Metin
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hey $userName! 👋',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFE53935),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _getRandomNotification(),
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey[800],
                    height: 1.3,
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
