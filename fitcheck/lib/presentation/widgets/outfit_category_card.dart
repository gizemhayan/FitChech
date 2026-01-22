import 'package:flutter/material.dart';

/// Kategori kartı widget'ı
class OutfitCategoryCard extends StatelessWidget {
  final OutfitCategoryData data;
  final VoidCallback onTap;
  final bool isLoading;

  const OutfitCategoryCard({
    super.key,
    required this.data,
    required this.onTap,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isLoading ? null : onTap,
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                data.color.withValues(alpha: 0.8),
                data.color.withValues(alpha: 0.4),
              ],
            ),
          ),
          child: Stack(
            children: [
              // Arka plan efekti
              Positioned(
                right: -20,
                bottom: -20,
                child: Opacity(
                  opacity: 0.1,
                  child: Text(
                    data.emoji,
                    style: const TextStyle(fontSize: 80),
                  ),
                ),
              ),
              // İçerik
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Emoji
                    Text(
                      data.emoji,
                      style: const TextStyle(fontSize: 48),
                    ),
                    const SizedBox(height: 12),
                    // Başlık
                    Text(
                      data.title,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 8),
                    // Loading göstergesi (isteğe bağlı)
                    if (isLoading)
                      SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor:
                              AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Kategori veri sınıfı (home_page.dart'da tanımlanmalı)
class OutfitCategoryData {
  final dynamic occasion;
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
