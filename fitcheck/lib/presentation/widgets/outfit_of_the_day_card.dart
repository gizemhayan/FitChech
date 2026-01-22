import 'package:flutter/material.dart';
import 'package:fitcheck/domain/entities/outfit.dart';
import 'package:fitcheck/domain/entities/clothing_item.dart';

/// Günün Kombini - büyük, gölgeli, floating animasyonlu kart
class OutfitOfTheDayCard extends StatefulWidget {
  final Outfit? outfit;
  final VoidCallback onRefresh;
  final VoidCallback onSave;

  const OutfitOfTheDayCard({
    super.key,
    required this.outfit,
    required this.onRefresh,
    required this.onSave,
  });

  @override
  State<OutfitOfTheDayCard> createState() => _OutfitOfTheDayCardState();
}

class _OutfitOfTheDayCardState extends State<OutfitOfTheDayCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _floatController;

  @override
  void initState() {
    super.initState();
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _floatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    if (widget.outfit == null) {
      return _buildEmptyOutfit(isDarkMode);
    }

    final outfit = widget.outfit!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              Text(
                '🌟 Günün Kombini',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5,
                    ),
              ),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [Colors.yellow[300]!, Colors.yellow[600]!],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.yellow.withValues(alpha: 0.4),
                      blurRadius: 12,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: const Text(
                  '⭐',
                  style: TextStyle(fontSize: 20),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        // Kart
        AnimatedBuilder(
          animation: _floatController,
          builder: (context, child) {
            final floatValue = Tween<double>(begin: 0, end: 8)
                .animate(
                  CurvedAnimation(parent: _floatController, curve: Curves.easeInOut),
                )
                .value;

            return Transform.translate(
              offset: Offset(0, floatValue),
              child: child,
            );
          },
          child: _buildCard(context, outfit, isDarkMode),
        ),
      ],
    );
  }

  Widget _buildCard(
    BuildContext context,
    Outfit outfit,
    bool isDarkMode,
  ) {
    return GestureDetector(
      onTap: widget.onRefresh,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              isDarkMode
                  ? Colors.grey[800]!.withValues(alpha: 0.8)
                  : Colors.blue[50]!,
              isDarkMode
                  ? Colors.grey[900]!.withValues(alpha: 0.6)
                  : Colors.purple[50]!.withValues(alpha: 0.5),
            ],
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.blue.withValues(alpha: 0.15),
              blurRadius: 32,
              offset: const Offset(0, 12),
            ),
            BoxShadow(
              color: Colors.purple.withValues(alpha: 0.1),
              blurRadius: 16,
              offset: const Offset(4, 8),
            ),
          ],
          border: Border.all(
            color: isDarkMode
                ? Colors.grey[700]!.withValues(alpha: 0.5)
                : Colors.blue[200]!.withValues(alpha: 0.3),
            width: 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          outfit.name,
                          style:
                              Theme.of(context).textTheme.headlineSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.3,
                                  ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 8),
                        // Kategori badge
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: _getCategoryColor(outfit.occasion)
                                .withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: _getCategoryColor(outfit.occasion)
                                  .withValues(alpha: 0.4),
                            ),
                          ),
                          child: Text(
                            _getCategoryLabel(outfit.occasion),
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: _getCategoryColor(outfit.occasion),
                              letterSpacing: 0.3,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  // Uyum puanı
                  _buildScoreWidget(outfit.compatibilityScore),
                ],
              ),
            ),

            // Kıyafet listesi
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  Divider(
                    color: isDarkMode
                        ? Colors.grey[700]!.withValues(alpha: 0.3)
                        : Colors.grey[300],
                  ),
                  const SizedBox(height: 12),
                  ..._buildClothingList(outfit),
                  const SizedBox(height: 12),
                ],
              ),
            ),

            // Butonlar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: Row(
                children: [
                  // Yenile butonu
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: widget.onRefresh,
                      icon: const Icon(Icons.refresh_rounded),
                      label: const Text('Yenile'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Kaydet butonu
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: widget.onSave,
                      icon: const Icon(Icons.favorite_border_rounded),
                      label: const Text('Kaydet'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildClothingList(Outfit outfit) {
    return List.generate(
      outfit.items.length,
      (index) {
        final item = outfit.items[index];
        return Padding(
          padding: EdgeInsets.only(
            bottom: index < outfit.items.length - 1 ? 12 : 0,
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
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
                    _getTypeEmoji(item.type),
                    style: const TextStyle(fontSize: 18),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (item.color != null)
                      Text(
                        item.color!,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                  ],
                ),
              ),
              if (item.isFavorite)
                const Icon(
                  Icons.favorite_rounded,
                  color: Colors.red,
                  size: 18,
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildScoreWidget(double? score) {
    if (score == null) return const SizedBox.shrink();

    final color = _getScoreColor(score);

    return Column(
      children: [
        Container(
          width: 90,
          height: 90,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              colors: [
                color.withValues(alpha: 0.2),
                color.withValues(alpha: 0.1),
              ],
            ),
            border: Border.all(
              color: color.withValues(alpha: 0.3),
              width: 2,
            ),
          ),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  score.toStringAsFixed(0),
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                ),
                Text(
                  '/100',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: color.withValues(alpha: 0.7),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Color _getScoreColor(double score) {
    if (score >= 75) return Colors.green;
    if (score >= 50) return Colors.orange;
    return Colors.red;
  }

  Color _getCategoryColor(OutfitOccasion occasion) {
    return switch (occasion) {
      OutfitOccasion.casual => Colors.blue,
      OutfitOccasion.work => Colors.purple,
      OutfitOccasion.formal => Colors.indigo,
      OutfitOccasion.party => Colors.red,
      OutfitOccasion.date => Colors.pink,
      OutfitOccasion.nightOut => Colors.deepPurple,
      OutfitOccasion.sports => Colors.teal,
      OutfitOccasion.outdoor => Colors.amber,
      OutfitOccasion.sleep => Colors.blueGrey,
      OutfitOccasion.home => Colors.cyan,
      OutfitOccasion.beach => Colors.lightBlue,
      OutfitOccasion.other => Colors.grey,
    };
  }

  String _getCategoryLabel(OutfitOccasion occasion) {
    return switch (occasion) {
      OutfitOccasion.casual => 'Rahat Tarz',
      OutfitOccasion.work => 'İş Kıyafeti',
      OutfitOccasion.formal => 'Resmi',
      OutfitOccasion.party => 'Parti',
      OutfitOccasion.date => 'Randevu',
      OutfitOccasion.nightOut => 'Gece Çıkışı',
      OutfitOccasion.sports => 'Spor',
      OutfitOccasion.outdoor => 'Dış Mekan',
      OutfitOccasion.sleep => 'Uyku',
      OutfitOccasion.home => 'Ev',
      OutfitOccasion.beach => 'Plaj',
      OutfitOccasion.other => 'Diğer',
    };
  }

  String _getTypeEmoji(ClothingType type) {
    return switch (type) {
      ClothingType.shirt => '👕',
      ClothingType.pants => '👖',
      ClothingType.dress => '👗',
      ClothingType.shoes => '👟',
      ClothingType.sweater => '🧶',
      ClothingType.jacket => '🧥',
      ClothingType.skirt => '⛹️',
      ClothingType.shorts => '🩳',
      ClothingType.coat => '🧥',
      ClothingType.blazer => '🎩',
      ClothingType.tshirt => '👕',
      ClothingType.undergarment => '🧦',
      ClothingType.accessory => '👜',
      ClothingType.other => '📦',
    };
  }

  Widget _buildEmptyOutfit(bool isDarkMode) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        color: isDarkMode ? Colors.grey[800] : Colors.blue[50],
        border: Border.all(
          color: isDarkMode
              ? Colors.grey[700]!.withValues(alpha: 0.5)
              : Colors.blue[200]!.withValues(alpha: 0.4),
          width: 1.5,
        ),
      ),
      child: Column(
        children: [
          Icon(
            Icons.check_circle_rounded,
            size: 64,
            color: Colors.blue.withValues(alpha: 0.6),
          ),
          const SizedBox(height: 16),
          Text(
            'Henüz kombin seçilmedi',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Yukarıdan bir kategori seçerek günün kombinini bul',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }
}
