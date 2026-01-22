import 'package:flutter/material.dart';
import 'package:fitcheck/domain/entities/clothing_item.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fitcheck/presentation/pages/add_clothing_page.dart';
import 'package:fitcheck/presentation/pages/laundry_detail_page.dart';
import 'package:fitcheck/presentation/providers/clothing_provider.dart';

/// Kategori detay sayfası - seçilen kategorideki tüm kıyafetleri listeler
/// Buğulu, soft ton tasarım
class CategoryDetailPage extends ConsumerWidget {
  final String categoryName;
  final String categoryEmoji;
  final ClothingOccasion? occasion;

  const CategoryDetailPage({
    super.key,
    required this.categoryName,
    required this.categoryEmoji,
    this.occasion,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Provider'dan güncel kıyafetleri al
    final clothingState = ref.watch(clothingProvider);
    final items = occasion != null
        ? clothingState.wardrobe.where((item) => item.occasion == occasion).toList()
        : clothingState.wardrobe;
    
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.3),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 8,
                ),
              ],
            ),
            child: const Icon(Icons.arrow_back, color: Colors.black87),
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addClothingToCategory(context),
        backgroundColor: const Color(0xFFE53935),
        icon: const Icon(Icons.add),
        label: const Text('Kıyafet Ekle'),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.purple[50]!.withValues(alpha: 0.5),
              Colors.blue[50]!.withValues(alpha: 0.3),
              Colors.pink[50]!.withValues(alpha: 0.4),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Başlık bölümü
              Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Emoji ve kategori adı
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.6),
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.08),
                                blurRadius: 16,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Text(
                            categoryEmoji,
                            style: const TextStyle(fontSize: 48),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                categoryName,
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineMedium
                                    ?.copyWith(
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 0.5,
                                    ),
                              ),
                              const SizedBox(height: 4),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.5),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  '${items.length} kıyafet',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.black54,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Kıyafet listesi
              Expanded(
                child: items.isEmpty
                    ? _buildEmptyState(context)
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        itemCount: items.length,
                        itemBuilder: (context, index) {
                          final item = items[index];
                          return _buildClothingCard(context, ref, item, index);
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildClothingCard(BuildContext context, WidgetRef ref, ClothingItem item, int index) {
    // Her kart için hafifçe farklı renk tonları
    final colors = [
      [Colors.blue[50]!, Colors.purple[50]!],
      [Colors.pink[50]!, Colors.orange[50]!],
      [Colors.teal[50]!, Colors.blue[50]!],
      [Colors.purple[50]!, Colors.pink[50]!],
      [Colors.orange[50]!, Colors.red[50]!],
    ];
    final colorPair = colors[index % colors.length];

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            colorPair[0].withValues(alpha: 0.4),
            colorPair[1].withValues(alpha: 0.3),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.6),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            // Kıyafet emoji/ikonu
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Center(
                child: Text(
                  _getTypeEmoji(item.type),
                  style: const TextStyle(fontSize: 32),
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
                      fontWeight: FontWeight.w700,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      if (item.brand != null && item.brand!.isNotEmpty) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.5),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            item.brand!,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: Colors.black54,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                      ],
                      if (item.color != null && item.color!.isNotEmpty) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.5),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            item.color!,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: Colors.black54,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _getOccasionLabel(item.occasion),
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.black.withValues(alpha: 0.5),
                    ),
                  ),
                ],
              ),
            ),

            // Bugünün kombini ve çamaşır butonları
            Column(
              children: [
                // Bugünün Kombini butonu
                IconButton(
                  icon: Icon(
                    item.inTodayOutfit ? Icons.star : Icons.star_border,
                    color: item.inTodayOutfit ? Colors.orange : Colors.grey,
                    size: 24,
                  ),
                  onPressed: () {
                    ref.read(clothingProvider.notifier).toggleTodayOutfit(item.id);
                  },
                  tooltip: 'Bugünün Kombini',
                ),
                // Çamaşır sepeti butonu
                IconButton(
                  icon: Icon(
                    item.inLaundry ? Icons.local_laundry_service : Icons.local_laundry_service_outlined,
                    color: item.inLaundry ? Colors.orange : Colors.grey,
                    size: 24,
                  ),
                  onPressed: () async {
                    await ref.read(clothingProvider.notifier).toggleLaundry(item.id);
                    
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            item.inLaundry 
                                ? 'Kıyafet çamaşırdan çıkarıldı' 
                                : 'Kıyafet çamaşıra eklendi',
                          ),
                          backgroundColor: item.inLaundry ? Colors.green : Colors.orange,
                          duration: const Duration(seconds: 2),
                          behavior: SnackBarBehavior.floating,
                          action: SnackBarAction(
                            label: 'Çamaşır Sepeti',
                            textColor: Colors.white,
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => const LaundryDetailPage(),
                                ),
                              );
                            },
                          ),
                        ),
                      );
                    }
                  },
                  tooltip: 'Çamaşır Sepeti',
                ),
              ],
            ),
            const SizedBox(width: 8),

            // Durum ikonu
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: _getStatusColor(item.cleaningStatus).withValues(alpha: 0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(
                _getStatusIcon(item.cleaningStatus),
                color: _getStatusColor(item.cleaningStatus),
                size: 20,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.5),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.checkroom_outlined,
              size: 64,
              color: Colors.black.withValues(alpha: 0.3),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Bu kategoride kıyafet yok',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: Colors.black54,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            'Kıyafet eklemek için + butonuna basın',
            style: TextStyle(
              fontSize: 14,
              color: Colors.black.withValues(alpha: 0.5),
            ),
          ),
        ],
      ),
    );
  }

  String _getTypeEmoji(ClothingType type) {
    return switch (type) {
      ClothingType.shirt => '👔',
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

  String _getOccasionLabel(ClothingOccasion occasion) {
    return switch (occasion) {
      ClothingOccasion.casual => '👕 Günlük',
      ClothingOccasion.formal => '🎩 Resmi',
      ClothingOccasion.sports => '⚽ Spor',
      ClothingOccasion.work => '💼 İş',
      ClothingOccasion.party => '🎉 Parti',
      ClothingOccasion.date => '💝 Randevu',
      ClothingOccasion.nightOut => '🌃 Gece Çıkışı',
      ClothingOccasion.outdoor => '🏕️ Dış Mekan',
      ClothingOccasion.sleep => '🛌 Uyku',
      ClothingOccasion.home => '🏠 Ev',
      ClothingOccasion.beach => '🏖️ Plaj',
      ClothingOccasion.other => '❓ Diğer',
    };
  }

  IconData _getStatusIcon(CleaningStatus status) {
    return switch (status) {
      CleaningStatus.clean => Icons.check_circle,
      CleaningStatus.needsCleaning => Icons.cleaning_services,
      CleaningStatus.inLaundry => Icons.local_laundry_service,
      CleaningStatus.justCleaned => Icons.auto_awesome,
    };
  }

  Color _getStatusColor(CleaningStatus status) {
    return switch (status) {
      CleaningStatus.clean => Colors.green,
      CleaningStatus.needsCleaning => Colors.orange,
      CleaningStatus.inLaundry => Colors.blue,
      CleaningStatus.justCleaned => Colors.purple,
    };
  }

  void _addClothingToCategory(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddClothingPage(
          initialOccasion: occasion,
        ),
      ),
    );
  }
}
