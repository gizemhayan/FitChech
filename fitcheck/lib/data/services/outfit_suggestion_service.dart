import 'dart:math';
import 'package:fitcheck/domain/entities/clothing_item.dart';
import 'package:fitcheck/domain/entities/outfit.dart';
import 'laundry_service.dart';

/// Kombin önerileri algoritması
/// Kategori ve stil tercihine göre uyumlu kombinler oluşturur
class OutfitSuggestionService {
  final LaundryService _laundryService = LaundryService();
  final Random _random = Random();

  /// Belirtilen kategoriye göre kombin önerisi yap
  Outfit? suggestOutfit({
    required List<ClothingItem> wardrobe,
    required OutfitOccasion occasion,
    String? preferredColor,
  }) {
    // Sadece giymeye uygun kıyafetleri al
    final availableItems =
        _laundryService.getAvailableForRecommendation(wardrobe);

    if (availableItems.isEmpty) {
      return null;
    }

    // Kategori ve uyum puanına göre kombinler kur
    final outfitItems = _buildOutfitForOccasion(
      availableItems,
      occasion,
      preferredColor,
    );

    if (outfitItems.isEmpty) {
      return null;
    }

    final compatibilityScore =
        _calculateCompatibilityScore(outfitItems, occasion);

    return Outfit(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: _generateOutfitName(occasion),
      items: outfitItems,
      occasion: occasion,
      createdDate: DateTime.now(),
      compatibilityScore: compatibilityScore,
      isFavorite: false,
    );
  }

  /// Belirtilen kategoriye göre en uygun kombin önerileri (birden fazla)
  List<Outfit> suggestMultipleOutfits({
    required List<ClothingItem> wardrobe,
    required OutfitOccasion occasion,
    int suggestionCount = 3,
  }) {
    final availableItems =
        _laundryService.getAvailableForRecommendation(wardrobe);

    if (availableItems.isEmpty) {
      return [];
    }

    final suggestions = <Outfit>[];

    for (int i = 0; i < suggestionCount; i++) {
      final outfit = suggestOutfit(
        wardrobe: availableItems,
        occasion: occasion,
      );

      if (outfit != null && !_isOutfitDuplicate(outfit, suggestions)) {
        suggestions.add(outfit);
      }
    }

    // Uyum puanına göre sırala
    suggestions.sort(
        (a, b) => (b.compatibilityScore ?? 0).compareTo(a.compatibilityScore ?? 0));

    return suggestions;
  }

  /// Belirtilen kategoriye uygun kıyafetleri seç
  List<ClothingItem> _buildOutfitForOccasion(
    List<ClothingItem> available,
    OutfitOccasion occasion,
    String? preferredColor,
  ) {
    final selected = <ClothingItem>[];

    // Temel kıyafet kategorileri
    final topTypes = [
      ClothingType.shirt,
      ClothingType.tshirt,
      ClothingType.sweater,
      ClothingType.blazer,
    ];

    final bottomTypes = [
      ClothingType.pants,
      ClothingType.shorts,
      ClothingType.skirt,
      ClothingType.dress,
    ];

    // Tüm üst kıyafetlerden rastgele seç
    final availableTops = available
        .where((item) => topTypes.contains(item.type))
        .toList();

    if (availableTops.isNotEmpty) {
      final top = availableTops[_random.nextInt(availableTops.length)];
      selected.add(top);
    }

    // Tüm alt kıyafetlerden rastgele seç
    final availableBottoms = available
        .where((item) => bottomTypes.contains(item.type))
        .toList();

    if (availableBottoms.isNotEmpty) {
      final bottom = availableBottoms[_random.nextInt(availableBottoms.length)];
      selected.add(bottom);
    }

    // Ayakkabı ekle (isteğe bağlı)
    final availableShoes =
        available.where((item) => item.type == ClothingType.shoes).toList();

    if (availableShoes.isNotEmpty) {
      final shoes = availableShoes[_random.nextInt(availableShoes.length)];
      selected.add(shoes);
    }

    // Kategoriye göre aksesuarlar ekle
    if (_shouldAddAccessories(occasion)) {
      final availableAccessories = available
          .where((item) => item.type == ClothingType.accessory)
          .toList();

      if (availableAccessories.isNotEmpty) {
        final accessory =
            availableAccessories[_random.nextInt(availableAccessories.length)];
        selected.add(accessory);
      }
    }

    return selected;
  }

  /// Kategoriye göre aksesuvar eklenmeli mi
  bool _shouldAddAccessories(OutfitOccasion occasion) {
    return occasion == OutfitOccasion.formal ||
        occasion == OutfitOccasion.party;
  }

  /// Kategoriye uyum puanı hesapla
  double _occasionCompatibilityScore(
      List<ClothingItem> items, OutfitOccasion occasion) {
    if (items.isEmpty) return 0;

    final matchingItems = items
        .where((item) => item.occasion.name == occasion.name)
        .length;

    return (matchingItems / items.length).clamp(0.0, 1.0);
  }

  /// Genel uyum puanı (0-100)
  double _calculateCompatibilityScore(
      List<ClothingItem> items, OutfitOccasion occasion) {
    if (items.isEmpty) return 0;

    // Kategoriye uyum
    final occasionScore = _occasionCompatibilityScore(items, occasion);

    // Çeşitlilik (çok fazla aynı tür değil)
    final diversityScore = _calculateDiversityScore(items);

    // Ortalama
    final score = ((occasionScore + diversityScore) / 2) * 100;

    return score.clamp(0, 100);
  }

  /// Kıyafet çeşitliliği puanı
  double _calculateDiversityScore(List<ClothingItem> items) {
    if (items.isEmpty) return 0;

    final types = items.map((e) => e.type).toSet();
    return (types.length / items.length).clamp(0.0, 1.0);
  }

  /// Kombin adı oluştur
  String _generateOutfitName(OutfitOccasion occasion) {
    final timestamp = DateTime.now().hour > 17 ? 'Akşam' : 'Gün';

    return switch (occasion) {
      OutfitOccasion.casual => '$timestamp - Rahat Tarz',
      OutfitOccasion.work => '$timestamp - İş Kıyafeti',
      OutfitOccasion.formal => '$timestamp - Resmi Tarz',
      OutfitOccasion.party => '$timestamp - Parti Kombinii',
      OutfitOccasion.date => '$timestamp - Randevu',
      OutfitOccasion.nightOut => '$timestamp - Gece Çıkışı',
      OutfitOccasion.outdoor => '$timestamp - Dış Mekan',
      OutfitOccasion.sports => '$timestamp - Spor',
      OutfitOccasion.sleep => '$timestamp - Uyku Kıyafeti',
      OutfitOccasion.home => '$timestamp - Ev Kıyafeti',
      OutfitOccasion.beach => '$timestamp - Plaj Kombinii',
      OutfitOccasion.other => '$timestamp - Kombin',
    };
  }

  /// Önerilerde duplikasyon kontrol et
  bool _isOutfitDuplicate(
      Outfit newOutfit, List<Outfit> existingSuggestions) {
    for (var existing in existingSuggestions) {
      final newIds = newOutfit.items.map((e) => e.id).toSet();
      final existingIds = existing.items.map((e) => e.id).toSet();

      if (newIds.containsAll(existingIds) && existingIds.containsAll(newIds)) {
        return true;
      }
    }
    return false;
  }
}
