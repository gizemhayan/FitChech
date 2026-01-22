import 'package:fitcheck/domain/entities/outfit.dart';
// ignore: deprecated_member_use_from_same_package
import 'clothing_item_model.dart';

class OutfitModel {
  final String id;
  final String name;
  // ignore: deprecated_member_use_from_same_package
  final List<ClothingItemModel> items;
  final String occasion;
  final DateTime createdDate;
  final double? compatibilityScore;
  final bool isFavorite;

  OutfitModel({
    required this.id,
    required this.name,
    required this.items,
    required this.occasion,
    required this.createdDate,
    this.compatibilityScore,
    this.isFavorite = false,
  });

  factory OutfitModel.fromJson(Map<String, dynamic> json) {
    // TODO: Implement JSON deserialization after build_runner generation
    throw UnimplementedError();
  }

  Map<String, dynamic> toJson() {
    // TODO: Implement JSON serialization after build_runner generation
    throw UnimplementedError();
  }

  factory OutfitModel.fromEntity(Outfit entity) {
    return OutfitModel(
      id: entity.id,
      name: entity.name,
      items: entity.items
          // ignore: deprecated_member_use_from_same_package
          .map((item) => ClothingItemModel.fromEntity(item))
          .toList(),
      occasion: entity.occasion.name,
      createdDate: entity.createdDate,
      compatibilityScore: entity.compatibilityScore,
      isFavorite: entity.isFavorite,
    );
  }

  Outfit toEntity() {
    return Outfit(
      id: id,
      name: name,
      items: items.map((item) => item.toEntity()).toList(),
      occasion: OutfitOccasion.values.firstWhere(
        (occ) => occ.name == occasion,
        orElse: () => OutfitOccasion.other,
      ),
      createdDate: createdDate,
      compatibilityScore: compatibilityScore,
      isFavorite: isFavorite,
    );
  }
}
