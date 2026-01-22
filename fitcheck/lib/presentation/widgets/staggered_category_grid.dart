import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:fitcheck/domain/models/outfit_category_data.dart';

/// Staggered Grid yapısında kategori kartları - Floating Animation & Glassmorphism
class StaggeredCategoryGrid extends StatefulWidget {
  final List<OutfitCategoryData> categories;
  final Function(OutfitCategoryData) onCategoryTap;
  final bool isLoading;

  const StaggeredCategoryGrid({
    super.key,
    required this.categories,
    required this.onCategoryTap,
    this.isLoading = false,
  });

  @override
  State<StaggeredCategoryGrid> createState() => _StaggeredCategoryGridState();
}

class _StaggeredCategoryGridState extends State<StaggeredCategoryGrid>
    with TickerProviderStateMixin {
  late List<int> _rotations;
  late List<double> _scales;
  late List<AnimationController> _floatingControllers;

  @override
  void initState() {
    super.initState();
    // Rastgele rotasyon ve ölçekleme (daha doğal görünüm)
    _rotations = List.generate(
      widget.categories.length,
      (index) => (index % 3 - 1) * 3, // -3, 0, 3 derece
    );
    _scales = List.generate(
      widget.categories.length,
      (index) => 0.95 + (index % 2) * 0.1, // 0.95 - 1.05
    );
    
    // Her kart için ayrı floating animation controller
    _floatingControllers = List.generate(
      widget.categories.length,
      (index) {
        final controller = AnimationController(
          duration: Duration(milliseconds: 3000 + (index * 200)),
          vsync: this,
        )..repeat(reverse: true);
        return controller;
      },
    );
  }

  @override
  void dispose() {
    for (var controller in _floatingControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return GridView.count(
      crossAxisCount: 2,
      mainAxisSpacing: 16,
      crossAxisSpacing: 16,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 1.0,
      children: List.generate(
        widget.categories.length,
        (index) {
          final category = widget.categories[index];
          final isLarge = index % 5 == 0; // Her 5'inci kartı büyük yap
          final isTall = (index + 1) % 5 == 0;

          return AnimatedBuilder(
            animation: _floatingControllers[index],
            builder: (context, child) {
              // Floating Y offset (sine wave)
              final floatingY = math.sin(_floatingControllers[index].value * 2 * math.pi) * 8;
              
              return Transform.translate(
                offset: Offset(0, floatingY),
                child: _buildCategoryCard(
                  context,
                  category,
                  index,
                  isLarge: isLarge,
                  isTall: isTall,
                  isDarkMode: isDarkMode,
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildCategoryCard(
    BuildContext context,
    OutfitCategoryData category,
    int index, {
    bool isLarge = false,
    bool isTall = false,
    bool isDarkMode = false,
  }) {
    return Transform.rotate(
      angle: (_rotations[index] * 3.14159) / 180, // Derece to radian
      child: GestureDetector(
        onTap: widget.isLoading
            ? null
            : () {
                // Tap animasyonu
                _performTapAnimation(context, index);
                widget.onCategoryTap(category);
              },
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          onEnter: (_) => _onHover(index, true),
          onExit: (_) => _onHover(index, false),
          child: AnimatedScale(
            scale: _scales[index],
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOutCubic,
            child: _buildCardContent(
              category,
              isLarge: isLarge,
              isTall: isTall,
              isDarkMode: isDarkMode,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCardContent(
    OutfitCategoryData category, {
    bool isLarge = false,
    bool isTall = false,
    bool isDarkMode = false,
  }) {
    final cardHeight = isTall ? 260.0 : isLarge ? 200.0 : 180.0;

    return Container(
      height: cardHeight,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        // Glassmorphism effect
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            category.color.withValues(alpha: 0.4),
            category.color.withValues(alpha: 0.25),
          ],
        ),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.3),
          width: 1.5,
        ),
        boxShadow: [
          // Soft shadow
          BoxShadow(
            color: category.color.withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
          // Ambient shadow
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 40,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Blur effect (backdrop filter simülasyonu)
          Positioned.fill(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: BackdropFilter(
                filter: ui.ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                child: Container(
                  color: Colors.transparent,
                ),
              ),
            ),
          ),
          // Arka plan efekti (dekoratif daire)
          Positioned(
            right: -30,
            bottom: -30,
            child: Opacity(
              opacity: 0.15,
              child: Container(
                width: 150,
                height: 150,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          // İçerik
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Emoji ile ikon
                Text(
                  category.emoji,
                  style: TextStyle(
                    fontSize: isLarge ? 48 : 40,
                  ),
                ),
                const SizedBox(height: 8),
                // Başlık
                Text(
                  category.title,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: isLarge ? 14 : 12,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
          // Üst katman - gradient overlay
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  Colors.black.withValues(alpha: 0.08),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _onHover(int index, bool isHovering) {
    setState(() {
      _scales[index] = isHovering ? 1.05 : 0.95 + (index % 2) * 0.1;
    });
  }

  void _performTapAnimation(BuildContext context, int index) {
    // Tap feedback
    HapticFeedback.lightImpact();
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
  }
}
