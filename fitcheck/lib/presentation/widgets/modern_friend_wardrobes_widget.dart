import 'package:flutter/material.dart';
import 'package:fitcheck/domain/entities/friend_wardrobe.dart';

/// Arkadaş dolapları - Modern kart tasarımı (chatbot profil kartları tarzı)
class ModernFriendWardrobesWidget extends StatelessWidget {
  final List<FriendWardrobe> friendWardrobes;
  final VoidCallback onViewAll;

  const ModernFriendWardrobesWidget({
    super.key,
    required this.friendWardrobes,
    required this.onViewAll,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Başlık bölümü
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '👥 Arkadaş Dolapları',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5,
                    ),
              ),
              TextButton(
                onPressed: onViewAll,
                child: const Text(
                  'Tümünü Gör',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Yatay scroll liste
        SizedBox(
          height: 150,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: friendWardrobes.length,
            itemBuilder: (context, index) {
              final friend = friendWardrobes[index];
              return _buildFriendCard(context, friend, index);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildFriendCard(BuildContext context, FriendWardrobe friend, int index) {
    // Her kart için farklı kırmızı gradient renkleri (tema uyumlu)
    final gradients = [
      [Color(0xFFE53935), Color(0xFFFF6F61)], // Kırmızı-mercan
      [Color(0xFFFF5252), Color(0xFFFF8A80)], // Kırmızı-açık kırmızı
      [Color(0xFFD32F2F), Color(0xFFE57373)], // Koyu kırmızı-açık
      [Color(0xFFFF1744), Color(0xFFFF5252)], // Canlı kırmızı
      [Color(0xFFC62828), Color(0xFFEF5350)], // Koyu-orta kırmızı
    ];
    final gradient = gradients[index % gradients.length];

    return Container(
      width: 160,
      margin: const EdgeInsets.only(right: 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: gradient,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: gradient[0].withValues(alpha: 0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () {
            // Arkadaş dolabına git
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('${friend.username} dolabı açılıyor...'),
                duration: const Duration(seconds: 1),
                behavior: SnackBarBehavior.floating,
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Profil fotoğrafı (bitmoji tarzı avatar)
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.5),
                      width: 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.15),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: ClipOval(
                    child: Image.network(
                      'https://api.dicebear.com/7.x/avataaars/png?seed=${friend.username}&size=60&backgroundColor=transparent&accessoriesType=Blank&topType=LongHairStraight,ShortHairShortFlat,ShortHairDreads01&facialHairType=Blank',
                      width: 60,
                      height: 60,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        // Hata durumunda emoji göster
                        return Center(
                          child: Text(
                            _getBitmojiEmoji(index),
                            style: const TextStyle(
                              fontSize: 30,
                            ),
                          ),
                        );
                      },
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return Center(
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(gradient[0]),
                          ),
                        );
                      },
                    ),
                  ),
                ),

                const SizedBox(height: 8),

                // Kullanıcı adı ve kıyafet sayısı
                Column(
                  children: [
                    Text(
                      friend.username,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    // Kıyafet sayısı
                    Text(
                      '${_getRandomCount(index)} kıyafet',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Colors.white.withValues(alpha: 0.9),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _getInitials(String username) {
    if (username.isEmpty) return '?';
    final parts = username.split('_');
    if (parts.length > 1) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return username.substring(0, 1).toUpperCase();
  }

  // Bitmoji tarzı emoji seçici
  String _getBitmojiEmoji(int index) {
    final emojis = [
      '😎', // Cool
      '🤩', // Star eyes
      '😊', // Happy
      '🥳', // Party
      '😌', // Relieved
      '💃', // Dancing
      '🎨', // Artist
      '🌟', // Star
      '✨', // Sparkles
      '💖', // Sparkling heart
    ];
    return emojis[index % emojis.length];
  }

  int _getRandomCount(int index) {
    // Mock kıyafet sayısı
    final counts = [45, 67, 32, 89, 51, 76, 43, 92];
    return counts[index % counts.length];
  }
}
