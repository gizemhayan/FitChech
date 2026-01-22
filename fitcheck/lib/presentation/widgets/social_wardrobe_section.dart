import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fitcheck/domain/entities/friend_wardrobe.dart';

/// Arkadaşların dolaplarını gösteren animasyonlu widget
/// Dairesel profil fotoğrafları, yatay kaydırma, scale effect
class SocialWardrobeSection extends StatefulWidget {
  final List<FriendWardrobe> friendWardrobes;
  final Function(FriendWardrobe) onFriendTap;
  final VoidCallback onSeeMore;

  const SocialWardrobeSection({
    super.key,
    required this.friendWardrobes,
    required this.onFriendTap,
    required this.onSeeMore,
  });

  @override
  State<SocialWardrobeSection> createState() => _SocialWardrobeSectionState();
}

class _SocialWardrobeSectionState extends State<SocialWardrobeSection>
    with SingleTickerProviderStateMixin {
  late List<double> _scales;
  late List<Color> _borderColors;

  @override
  void initState() {
    super.initState();
    _scales = List.generate(widget.friendWardrobes.length, (index) => 1.0);
    _borderColors = List.generate(
      widget.friendWardrobes.length,
      (index) => Colors.transparent,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    if (widget.friendWardrobes.isEmpty) {
      return _buildEmptyState(isDarkMode);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Başlık
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Arkadaş Dolapları',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5,
                    ),
              ),
              if (widget.friendWardrobes.length > 5)
                TextButton.icon(
                  onPressed: widget.onSeeMore,
                  icon: const Icon(Icons.arrow_forward_rounded),
                  label: const Text('Tümü'),
                  style: TextButton.styleFrom(
                    backgroundColor: Colors.blue.withValues(alpha: 0.1),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Yatay kaydırma - profil listesi
        SizedBox(
          height: 110,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: widget.friendWardrobes.length,
            itemBuilder: (context, index) {
              return Padding(
                padding: const EdgeInsets.only(right: 12),
                child: _buildFriendAvatar(
                  context,
                  widget.friendWardrobes[index],
                  index,
                  isDarkMode,
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildFriendAvatar(
    BuildContext context,
    FriendWardrobe friend,
    int index,
    bool isDarkMode,
  ) {
    // Neon renkler (her arkadaş için farklı)
    final neonColors = [
      const Color(0xFF00D9FF), // Cyan neon
      const Color(0xFFFF006E), // Pink neon
      const Color(0xFF00FF41), // Green neon
      const Color(0xFFFFBE0B), // Yellow neon
      const Color(0xFF8338EC), // Purple neon
    ];
    final neonColor = neonColors[index % neonColors.length];

    return GestureDetector(
      onTap: () {
        _performFriendTapAnimation(index);
        widget.onFriendTap(friend);
      },
      onTapDown: (_) => _setScale(index, 0.85),
      onTapUp: (_) => _setScale(index, 1.0),
      onTapCancel: () => _setScale(index, 1.0),
      child: MouseRegion(
        onEnter: (_) => _setScale(index, 1.1),
        onExit: (_) => _setScale(index, 1.0),
        child: AnimatedScale(
          scale: _scales[index],
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
          child: Column(
            children: [
              // Profil resmi - Neon ring ile
              Stack(
                alignment: Alignment.center,
                children: [
                  // Neon glow effect (arka plan)
                  Container(
                    width: 96,
                    height: 96,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: neonColor.withValues(alpha: 0.6),
                          blurRadius: 20,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                  ),
                  // Neon ring - animated
                  Container(
                    width: 90,
                    height: 90,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: neonColor,
                        width: 2.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: neonColor.withValues(alpha: 0.8),
                          blurRadius: 12,
                          spreadRadius: 1,
                        ),
                      ],
                    ),
                  ),
                  // Profil resmi
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [
                          Colors.blue.withValues(alpha: 0.6),
                          Colors.purple.withValues(alpha: 0.6),
                        ],
                      ),
                      border: Border.all(
                        color: _borderColors[index],
                        width: 2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.2),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: friend.profileImageUrl != null &&
                            friend.profileImageUrl!.isNotEmpty
                        ? ClipOval(
                            child: Image.network(
                              friend.profileImageUrl!,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) =>
                                  _buildPlaceholderAvatar(friend.username),
                            ),
                          )
                        : _buildPlaceholderAvatar(friend.username),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              // Kullanıcı adı
              SizedBox(
                width: 90,
                child: Text(
                  friend.username,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPlaceholderAvatar(String username) {
    final firstChar = username.isNotEmpty ? username[0].toUpperCase() : '?';
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [
            Colors.blue.withValues(alpha: 0.6),
            Colors.purple.withValues(alpha: 0.6),
          ],
        ),
      ),
      child: Center(
        child: Text(
          firstChar,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 32,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(bool isDarkMode) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: isDarkMode ? Colors.grey[800] : Colors.grey[100],
        border: Border.all(
          color: isDarkMode ? Colors.grey[700]! : Colors.grey[300]!,
          width: 1.5,
        ),
      ),
      child: Column(
        children: [
          Icon(
            Icons.people_outline,
            size: 48,
            color: isDarkMode ? Colors.grey[400] : Colors.grey[500],
          ),
          const SizedBox(height: 12),
          Text(
            'Henüz arkadaş yok',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: isDarkMode ? Colors.grey[300] : Colors.grey[700],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Arkadaşların dolaplarını keşfet ve en güzel kombinleri öğren',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  void _setScale(int index, double scale) {
    setState(() {
      _scales[index] = scale;
      if (scale > 1.0) {
        _borderColors[index] = Colors.blue.withValues(alpha: 0.6);
      } else {
        _borderColors[index] = Colors.transparent;
      }
    });
  }

  void _performFriendTapAnimation(int index) {
    HapticFeedback.mediumImpact();
  }
}
