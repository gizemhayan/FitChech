import 'package:flutter/material.dart';
import 'package:fitcheck/domain/entities/outfit.dart';

/// Kategori görüntü verisi
class OutfitCategoryData {
  final OutfitOccasion occasion;
  final String title;
  final String emoji;
  final Color color;

  OutfitCategoryData({
    required this.occasion,
    required this.title,
    required this.emoji,
    required this.color,
  });
}
