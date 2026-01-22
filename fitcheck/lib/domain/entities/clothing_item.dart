import 'package:equatable/equatable.dart';

class ClothingItem extends Equatable {
  final String id;
  final String name;
  final ClothingType type;
  final String? imagePath;
  final String? color;
  final String? brand;
  final String? size;
  final ClothingOccasion occasion;
  final CleaningStatus cleaningStatus;
  final DateTime lastWornDate;
  final DateTime dateAdded;
  final bool isFavorite;
  final bool inTodayOutfit;
  final bool inLaundry;
  final List<String>? tags;

  const ClothingItem({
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
    this.inTodayOutfit = false,
    this.inLaundry = false,
    this.tags,
  });

  @override
  List<Object?> get props => [
        id,
        name,
        type,
        imagePath,
        color,
        brand,
        size,
        occasion,
        cleaningStatus,
        lastWornDate,
        dateAdded,
        isFavorite,
        inTodayOutfit,
        inLaundry,
        tags,
      ];

  ClothingItem copyWith({
    String? id,
    String? name,
    ClothingType? type,
    String? imagePath,
    String? color,
    String? brand,
    String? size,
    ClothingOccasion? occasion,
    CleaningStatus? cleaningStatus,
    DateTime? lastWornDate,
    DateTime? dateAdded,
    bool? isFavorite,
    bool? inTodayOutfit,
    bool? inLaundry,
    List<String>? tags,
  }) {
    return ClothingItem(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      imagePath: imagePath ?? this.imagePath,
      color: color ?? this.color,
      brand: brand ?? this.brand,
      size: size ?? this.size,
      occasion: occasion ?? this.occasion,
      cleaningStatus: cleaningStatus ?? this.cleaningStatus,
      lastWornDate: lastWornDate ?? this.lastWornDate,
      dateAdded: dateAdded ?? this.dateAdded,
      isFavorite: isFavorite ?? this.isFavorite,
      inTodayOutfit: inTodayOutfit ?? this.inTodayOutfit,
      inLaundry: inLaundry ?? this.inLaundry,
      tags: tags ?? this.tags,
    );
  }
}

enum ClothingType {
  shirt,
  pants,
  dress,
  jacket,
  shoes,
  sweater,
  skirt,
  shorts,
  coat,
  blazer,
  tshirt,
  undergarment,
  accessory,
  other,
}

enum ClothingOccasion {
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

enum CleaningStatus {
  clean,
  needsCleaning,
  inLaundry,
  justCleaned,
}
