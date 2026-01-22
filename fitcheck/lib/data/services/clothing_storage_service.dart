import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fitcheck/domain/entities/clothing_item.dart';

/// SharedPreferences ile veri saklama servisi
class ClothingStorageService {
  static const String _wardrobeKey = 'wardrobe_items';
  
  final SharedPreferences _prefs;

  ClothingStorageService(this._prefs);

  /// Tüm kıyafetleri kaydet
  Future<void> saveWardrobe(List<ClothingItem> items) async {
    final jsonList = items.map((item) => _clothingItemToJson(item)).toList();
    await _prefs.setString(_wardrobeKey, jsonEncode(jsonList));
  }

  /// Kıyafetleri yükle
  List<ClothingItem> loadWardrobe() {
    final jsonString = _prefs.getString(_wardrobeKey);
    if (jsonString == null) return [];

    try {
      final jsonList = jsonDecode(jsonString) as List;
      return jsonList
          .map((json) => _clothingItemFromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('Wardrobe load error: $e');
      return [];
    }
  }

  /// ClothingItem'ı JSON'a çevir
  Map<String, dynamic> _clothingItemToJson(ClothingItem item) {
    return {
      'id': item.id,
      'name': item.name,
      'type': item.type.name,
      'imagePath': item.imagePath,
      'color': item.color,
      'brand': item.brand,
      'size': item.size,
      'occasion': item.occasion.name,
      'cleaningStatus': item.cleaningStatus.name,
      'lastWornDate': item.lastWornDate.toIso8601String(),
      'dateAdded': item.dateAdded.toIso8601String(),
      'isFavorite': item.isFavorite,
      'tags': item.tags,
    };
  }

  /// JSON'dan ClothingItem oluştur
  ClothingItem _clothingItemFromJson(Map<String, dynamic> json) {
    return ClothingItem(
      id: json['id'] as String,
      name: json['name'] as String,
      type: ClothingType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => ClothingType.other,
      ),
      imagePath: json['imagePath'] as String?,
      color: json['color'] as String?,
      brand: json['brand'] as String?,
      size: json['size'] as String?,
      occasion: ClothingOccasion.values.firstWhere(
        (e) => e.name == json['occasion'],
        orElse: () => ClothingOccasion.casual,
      ),
      cleaningStatus: CleaningStatus.values.firstWhere(
        (e) => e.name == json['cleaningStatus'],
        orElse: () => CleaningStatus.clean,
      ),
      lastWornDate: DateTime.parse(json['lastWornDate'] as String),
      dateAdded: DateTime.parse(json['dateAdded'] as String),
      isFavorite: json['isFavorite'] as bool? ?? false,
      tags: (json['tags'] as List?)?.cast<String>(),
    );
  }

  /// Verileri temizle
  Future<void> clearWardrobe() async {
    await _prefs.remove(_wardrobeKey);
  }
}
