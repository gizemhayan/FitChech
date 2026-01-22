import 'package:flutter/material.dart';
import 'package:fitcheck/domain/entities/clothing_item.dart';

/// Modern ve temiz çamaşır sepeti kartı
/// isEmpty parametresine göre dolu/boş durum gösterir
class LaundryBasketView extends StatelessWidget {
  final List<ClothingItem> laundryItems;
  final VoidCallback onViewDetails;

  const LaundryBasketView({
    super.key,
    required this.laundryItems,
    required this.onViewDetails,
  });

  @override
  Widget build(BuildContext context) {
    final isEmpty = laundryItems.isEmpty;

    return GestureDetector(
      onTap: onViewDetails,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        padding: const EdgeInsets.all(40),
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFE53935), // Kırmızı
              Color(0xFFD32F2F), // Koyu kırmızı
            ],
          ),
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: Colors.red.withValues(alpha: 0.4),
              blurRadius: 30,
              offset: const Offset(0, 15),
              spreadRadius: 2,
            ),
          ],
        ),
        child: Column(
          children: [
            // Sepet Görseli (asset varsa göster, yoksa icon)
            _buildBasketImage(isEmpty),
            const SizedBox(height: 24),
            // Mesaj
            Text(
              isEmpty 
                ? 'Sepetin boş ve hazır! 🥳'
                : 'Yıkanmayı bekliyorlar! ❤️',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Colors.white,
                letterSpacing: 0.5,
              ),
              textAlign: TextAlign.center,
            ),
            if (!isEmpty) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${laundryItems.length} kıyafet',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildBasketImage(bool isEmpty) {
    final assetPath = isEmpty 
        ? 'assets/images/basket_empty.png'
        : 'assets/images/basket_full.png';
    
    return Image.asset(
      assetPath,
      width: 180,
      height: 180,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) {
        // Görsel yoksa fallback icon göster
        return Icon(
          isEmpty ? Icons.shopping_basket_outlined : Icons.shopping_basket,
          size: 90,
          color: Colors.white,
        );
      },
    );
  }
}

