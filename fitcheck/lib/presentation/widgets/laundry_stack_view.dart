import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fitcheck/domain/entities/clothing_item.dart';

/// Çamaşır kıyafetlerini stack halinde, rastgele açılarla gösteren widget
class LaundryStackView extends StatefulWidget {
  final List<ClothingItem> laundryItems;
  final VoidCallback? onViewDetails;

  const LaundryStackView({
    super.key,
    required this.laundryItems,
    this.onViewDetails,
  });

  @override
  State<LaundryStackView> createState() => _LaundryStackViewState();
}

class _LaundryStackViewState extends State<LaundryStackView>
    with TickerProviderStateMixin {
  late AnimationController _stackAnimationController;
  late List<double> _rotations;
  late List<Offset> _positions;

  @override
  void initState() {
    super.initState();
    _stackAnimationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    )..forward();

    _generateRandomPositions();
  }

  void _generateRandomPositions() {
    final random = math.Random();
    _rotations = List.generate(
      widget.laundryItems.length,
      (index) => (random.nextDouble() - 0.5) * 0.3, // -0.15 to 0.15 radians
    );
    _positions = List.generate(
      widget.laundryItems.length,
      (index) => Offset(
        (random.nextDouble() - 0.5) * 20,
        (random.nextDouble() - 0.5) * 20,
      ),
    );
  }

  @override
  void dispose() {
    _stackAnimationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.laundryItems.isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Başlık
          Text(
            '👕 Çamaşırdakiler',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                ),
          ),
          const SizedBox(height: 16),

          // Stack Container
          Container(
            height: 280,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.orange[50]!.withValues(alpha: 0.7),
                  Colors.amber[50]!.withValues(alpha: 0.7),
                ],
              ),
              border: Border.all(
                color: Colors.orange[200]!.withValues(alpha: 0.5),
                width: 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.orange.withValues(alpha: 0.15),
                  blurRadius: 30,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Dekoratif basket pattern
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: Opacity(
                    opacity: 0.1,
                    child: CustomPaint(
                      painter: BasketPatternPainter(),
                      size: const Size(double.infinity, 60),
                    ),
                  ),
                ),

                // Kıyafet kartları - Stack halinde
                ..._buildStackedCards(),

                // Bilgi kartı
                Positioned(
                  bottom: 16,
                  left: 16,
                  right: 16,
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.9),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Colors.orange[200]!,
                        width: 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.local_laundry_service_outlined,
                          color: Colors.orange,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            '${widget.laundryItems.length} kıyafet yıkanmayı bekliyor',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: Colors.orange,
                            ),
                          ),
                        ),
                        if (widget.onViewDetails != null)
                          GestureDetector(
                            onTap: widget.onViewDetails,
                            child: const Icon(
                              Icons.arrow_forward,
                              color: Colors.orange,
                              size: 18,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildStackedCards() {
    final itemsToShow = math.min(3, widget.laundryItems.length);
    final cards = <Widget>[];

    for (int i = 0; i < itemsToShow; i++) {
      final item = widget.laundryItems[i];
      final delay = i * 150; // Her kart için ayrı delay

      cards.add(
        Positioned(
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.8, end: 1.0).animate(
              CurvedAnimation(
                parent: _stackAnimationController,
                curve: Interval(
                  delay / 800,
                  (delay + 300) / 800,
                  curve: Curves.elasticOut,
                ),
              ),
            ),
            child: Transform.rotate(
              angle: _rotations[i],
              child: Transform.translate(
                offset: _positions[i],
                child: _buildClothingCard(item, i),
              ),
            ),
          ),
        ),
      );
    }

    if (widget.laundryItems.length > 3) {
      cards.add(
        Positioned(
          bottom: 20,
          right: 20,
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.orange,
              boxShadow: [
                BoxShadow(
                  color: Colors.orange.withValues(alpha: 0.4),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Text(
              '+${widget.laundryItems.length - 3}',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 14,
              ),
            ),
          ),
        ),
      );
    }

    return cards;
  }

  Widget _buildClothingCard(ClothingItem item, int index) {
    return GestureDetector(
      onTap: () {
        // Tapped animation
        HapticFeedback.lightImpact();
      },
      child: Container(
        width: 140,
        height: 180,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              _getColorForType(item.type),
              _getColorForType(item.type).withValues(alpha: 0.7),
            ],
          ),
          border: Border.all(
            color: Colors.white,
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: _getColorForType(item.type).withValues(alpha: 0.3),
              blurRadius: 15,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Stack(
          children: [
            // Kıyafet ikonu/görseli
            Center(
              child: Icon(
                _getIconForType(item.type),
                size: 64,
                color: Colors.white.withValues(alpha: 0.9),
              ),
            ),

            // Üst köşe - tür etiketi
            Positioned(
              top: 8,
              right: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  item.name.length > 8
                      ? '${item.name.substring(0, 8)}...'
                      : item.name,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
              ),
            ),

            // Alt kısım - brand ve renk bilgisi
            Positioned(
              bottom: 8,
              left: 8,
              right: 8,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (item.brand != null)
                    Text(
                      item.brand!,
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                        color: Colors.white,
                      ),
                    ),
                  if (item.color != null)
                    Text(
                      item.color!,
                      style: TextStyle(
                        fontSize: 9,
                        color: Colors.white.withValues(alpha: 0.8),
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

  Color _getColorForType(ClothingType type) {
    switch (type) {
      case ClothingType.shirt:
        return Colors.blue;
      case ClothingType.pants:
        return Colors.indigo;
      case ClothingType.dress:
        return Colors.pink;
      case ClothingType.jacket:
        return Colors.grey;
      case ClothingType.shoes:
        return Colors.brown;
      case ClothingType.sweater:
        return Colors.orange;
      case ClothingType.skirt:
        return Colors.purple;
      case ClothingType.shorts:
        return Colors.cyan;
      case ClothingType.coat:
        return Colors.blueGrey;
      case ClothingType.blazer:
        return Colors.black87;
      case ClothingType.tshirt:
        return Colors.teal;
      case ClothingType.undergarment:
        return Colors.red;
      case ClothingType.accessory:
        return Colors.amber;
      default:
        return Colors.grey;
    }
  }

  IconData _getIconForType(ClothingType type) {
    switch (type) {
      case ClothingType.shirt:
        return Icons.checkroom;
      case ClothingType.pants:
        return Icons.checkroom;
      case ClothingType.dress:
        return Icons.checkroom;
      case ClothingType.jacket:
        return Icons.checkroom;
      case ClothingType.shoes:
        return Icons.checkroom;
      case ClothingType.sweater:
        return Icons.checkroom;
      case ClothingType.skirt:
        return Icons.checkroom;
      case ClothingType.shorts:
        return Icons.checkroom;
      case ClothingType.coat:
        return Icons.checkroom;
      case ClothingType.blazer:
        return Icons.checkroom;
      case ClothingType.tshirt:
        return Icons.checkroom;
      case ClothingType.undergarment:
        return Icons.checkroom;
      case ClothingType.accessory:
        return Icons.branding_watermark;
      default:
        return Icons.checkroom;
    }
  }
}

/// Basket pattern painter
class BasketPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.orange
      ..strokeWidth = 2;

    // Basket weave pattern
    for (int i = 0; i < 6; i++) {
      canvas.drawLine(
        Offset(i * 40.0, 0),
        Offset(i * 40.0 - 20, size.height),
        paint,
      );
      canvas.drawLine(
        Offset(i * 40.0, 0),
        Offset(i * 40.0 + 20, size.height),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(BasketPatternPainter oldDelegate) => false;
}
