import 'package:equatable/equatable.dart';
import 'clothing_item.dart';

class Outfit extends Equatable {
  final String id;
  final String name;
  final List<ClothingItem> items;
  final OutfitOccasion occasion;
  final DateTime createdDate;
  final double? compatibilityScore;
  final bool isFavorite;

  const Outfit({
    required this.id,
    required this.name,
    required this.items,
    required this.occasion,
    required this.createdDate,
    this.compatibilityScore,
    this.isFavorite = false,
  });

  @override
  List<Object?> get props => [
        id,
        name,
        items,
        occasion,
        createdDate,
        compatibilityScore,
        isFavorite,
      ];

  int get itemCount => items.length;

  Outfit copyWith({
    String? id,
    String? name,
    List<ClothingItem>? items,
    OutfitOccasion? occasion,
    DateTime? createdDate,
    double? compatibilityScore,
    bool? isFavorite,
  }) {
    return Outfit(
      id: id ?? this.id,
      name: name ?? this.name,
      items: items ?? this.items,
      occasion: occasion ?? this.occasion,
      createdDate: createdDate ?? this.createdDate,
      compatibilityScore: compatibilityScore ?? this.compatibilityScore,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }
}

enum OutfitOccasion {
  casual,
  formal,
  sports,
  work,
  party,
  outdoor,
  sleep,
  home,
  beach,
  date,
  nightOut,
  other,
}
