import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fitcheck/domain/entities/clothing_item.dart';
import 'package:fitcheck/presentation/providers/clothing_provider.dart';

/// Çamaşır sepeti detay sayfası - kıyafetleri listeler ve yıkama işaretleme butonu var
class LaundryDetailPage extends ConsumerWidget {
  const LaundryDetailPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final clothingState = ref.watch(clothingProvider);
    final laundryItems = clothingState.wardrobe
        .where((item) => item.inLaundry)
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Çamaşır Sepeti',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFFFF5E6),
              Color(0xFFE8F5FF),
            ],
          ),
        ),
        child: laundryItems.isEmpty
            ? _buildEmptyState()
            : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: laundryItems.length,
                itemBuilder: (context, index) {
                  final item = laundryItems[index];
                  return _buildLaundryItemCard(context, ref, item);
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
            Icons.shopping_basket_outlined,
            size: 100,
            color: Colors.grey[300],
          ),
          const SizedBox(height: 20),
          Text(
            'Çamaşır sepeti boş! 🎉',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Tüm kıyafetlerin temiz',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLaundryItemCard(BuildContext context, WidgetRef ref, ClothingItem item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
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
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            // Kıyafet ikonu
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: Colors.red[50],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Text(
                  _getTypeEmoji(item.type),
                  style: const TextStyle(fontSize: 28),
                ),
              ),
            ),
            const SizedBox(width: 16),

            // Kıyafet bilgileri
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  if (item.color != null && item.color!.isNotEmpty)
                    Text(
                      item.color!,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey[600],
                      ),
                    ),
                ],
              ),
            ),

            // Yıkandı butonu
            Container(
              decoration: BoxDecoration(
                color: Colors.green[50],
                borderRadius: BorderRadius.circular(12),
              ),
              child: IconButton(
                icon: Icon(
                  Icons.check_circle_outline,
                  color: Colors.green[700],
                  size: 28,
                ),
                onPressed: () async {
                  // Çamaşırdan çıkar
                  await ref.read(clothingProvider.notifier).toggleLaundry(item.id);
                  
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('${item.name} yıkandı ve dolaba kondu! ✨'),
                        behavior: SnackBarBehavior.floating,
                        backgroundColor: Colors.green,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        duration: const Duration(seconds: 2),
                      ),
                    );
                  }
                },
                tooltip: 'Yıkandı',
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getTypeEmoji(ClothingType type) {
    switch (type) {
      case ClothingType.shirt:
        return '👔';
      case ClothingType.tshirt:
        return '👕';
      case ClothingType.pants:
        return '👖';
      case ClothingType.dress:
        return '👗';
      case ClothingType.skirt:
        return '🩳';
      case ClothingType.jacket:
        return '🧥';
      case ClothingType.sweater:
        return '🧶';
      case ClothingType.shorts:
        return '🩳';
      case ClothingType.shoes:
        return '👟';
      case ClothingType.accessory:
        return '👒';
      default:
        return '👔';
    }
  }
}
