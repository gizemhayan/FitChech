import 'package:fitcheck/domain/entities/clothing_item.dart';

@Deprecated('Use fromJson constructor instead')
class ClothingItemModel {
  final String id;
  final String name;
  final String type;
  final String? imagePath;
  final String? color;
  final String? brand;
  final String? size;
  final String occasion;
  final String cleaningStatus;
  final DateTime lastWornDate;
  final DateTime dateAdded;
  final bool isFavorite;
  final List<String>? tags;

  ClothingItemModel({
    required this.id,
    required this.name,
    required this.type,
    this.imagePath,
    this.color,
    this.brand,
    this.size,
    required this.occasion,
    required this.cleaningStatus,
    required this.lastWornDate,
    required this.dateAdded,
    this.isFavorite = false,
    this.tags,
  });

  factory ClothingItemModel.fromJson(Map<String, dynamic> json) {
    // TODO: Implement JSON deserialization after build_runner generation
    throw UnimplementedError();
  }

  Map<String, dynamic> toJson() {
    // TODO: Implement JSON serialization after build_runner generation
    throw UnimplementedError();
  }

  factory ClothingItemModel.fromEntity(ClothingItem entity) {
    return ClothingItemModel(
      id: entity.id,
      name: entity.name,
      type: entity.type.name,
      imagePath: entity.imagePath,
      color: entity.color,
      brand: entity.brand,
      size: entity.size,
      occasion: entity.occasion.name,
      cleaningStatus: entity.cleaningStatus.name,
      lastWornDate: entity.lastWornDate,
      dateAdded: entity.dateAdded,
      isFavorite: entity.isFavorite,
      tags: entity.tags,
    );
  }

  ClothingItem toEntity() {
    return ClothingItem(
      id: id,
      name: name,
      type: ClothingType.values.firstWhere(
        (type) => type.name == this.type,
        orElse: () => ClothingType.other,
      ),
      imagePath: imagePath,
      color: color,
      brand: brand,
      size: size,
      occasion: ClothingOccasion.values.firstWhere(
        (occ) => occ.name == occasion,
        orElse: () => ClothingOccasion.other,
      ),
      cleaningStatus: CleaningStatus.values.firstWhere(
        (status) => status.name == cleaningStatus,
        orElse: () => CleaningStatus.clean,
      ),
      lastWornDate: lastWornDate,
      dateAdded: dateAdded,
      isFavorite: isFavorite,
      tags: tags,
    );
  }
}
