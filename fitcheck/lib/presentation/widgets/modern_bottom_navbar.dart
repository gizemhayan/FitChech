import 'package:flutter/material.dart';

/// Modern bottom navigation bar - görseldeki tasarıma uygun
class ModernBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;

  const ModernBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.black87,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildNavItem(
            icon: Icons.home_outlined,
            activeIcon: Icons.home,
            index: 0,
            label: 'Ana Sayfa',
          ),
          _buildNavItem(
            icon: Icons.favorite_outline,
            activeIcon: Icons.favorite,
            index: 1,
            label: 'Profil',
            isHeart: true,
          ),
          _buildNavItem(
            icon: Icons.add_circle_outline,
            activeIcon: Icons.add_circle,
            index: 2,
            label: 'Ekle',
          ),
          _buildNavItem(
            icon: Icons.people_outline,
            activeIcon: Icons.people,
            index: 3,
            label: 'Arkadaşlar',
          ),
          _buildNavItem(
            icon: Icons.notifications_outlined,
            activeIcon: Icons.notifications,
            index: 4,
            label: 'Bildirimler',
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem({
    required IconData icon,
    required IconData activeIcon,
    required int index,
    required String label,
    bool isHeart = false,
  }) {
    final isActive = currentIndex == index;

    return GestureDetector(
      onTap: () => onTap(index),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isActive
              ? (isHeart ? const Color(0xFFE53935).withValues(alpha: 0.2) : Colors.white.withValues(alpha: 0.15))
              : Colors.transparent,
          boxShadow: isActive ? [
            BoxShadow(
              color: (isHeart ? const Color(0xFFE53935) : Colors.blue).withValues(alpha: 0.4),
              blurRadius: 15,
              spreadRadius: 3,
            ),
          ] : null,
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // Üstte spotlight çizgisi
            if (isActive)
              Positioned(
                top: -24,
                left: -6,
                right: -6,
                child: Container(
                  height: 4,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.transparent,
                        (isHeart ? const Color(0xFFE53935) : Colors.blue).withValues(alpha: 0.8),
                        Colors.transparent,
                      ],
                    ),
                    borderRadius: BorderRadius.circular(2),
                    boxShadow: [
                      BoxShadow(
                        color: (isHeart ? const Color(0xFFE53935) : Colors.blue).withValues(alpha: 0.6),
                        blurRadius: 12,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                ),
              ),
            Icon(
              isActive ? activeIcon : icon,
              color: isActive 
                  ? (isHeart ? const Color(0xFFE53935) : Colors.white) 
                  : Colors.grey[400],
              size: 28,
            ),
          ],
        ),
      ),
    );
  }
}
