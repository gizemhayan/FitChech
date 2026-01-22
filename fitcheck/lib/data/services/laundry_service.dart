import 'package:fitcheck/domain/entities/clothing_item.dart';
import 'package:fitcheck/domain/entities/laundry_status.dart';

/// Çamaşır yönetim servisi
/// Kıyafetlerin giyilme sonrası durumlarını otomatik olarak yönetir
class LaundryService {
  static const int laundryDurationInDays = 2;

  /// Kıyafet giyildiğini işaretle
  /// lastWornDate'i günceller ve durumunu inLaundry yapacak
  /// 2 gün sonra otomatik olarak 'clean' durumuna döner
  ClothingItem markAsWorn(ClothingItem item) {
    return item.copyWith(
      lastWornDate: DateTime.now(),
      cleaningStatus: CleaningStatus.inLaundry,
    );
  }

  /// Kıyafeti temiz olarak işaretle
  ClothingItem markAsClean(ClothingItem item) {
    return item.copyWith(
      cleaningStatus: CleaningStatus.clean,
    );
  }

  /// Kıyafeti temizleme gerekli olarak işaretle
  ClothingItem markNeedsCleaning(ClothingItem item) {
    return item.copyWith(
      cleaningStatus: CleaningStatus.needsCleaning,
    );
  }

  /// Verilen kıyafetin mevcut laundry durumunu kontrol et
  LaundryStatus checkLaundryStatus(ClothingItem item) {
    final daysSinceWorn =
        DateTime.now().difference(item.lastWornDate).inDays;

    return LaundryStatus(
      clothingItemId: item.id,
      currentStatus: item.cleaningStatus,
      statusChangedDate: item.lastWornDate,
      daysInLaundry: daysSinceWorn,
      isAutomatic: item.cleaningStatus == CleaningStatus.inLaundry,
    );
  }

  /// 2 günü geçmiş inLaundry kıyafetleri otomatik olarak clean yap
  List<ClothingItem> updateAutoLaundryStatus(List<ClothingItem> wardrobe) {
    return wardrobe.map((item) {
      if (item.cleaningStatus == CleaningStatus.inLaundry) {
        final laundryStatus = checkLaundryStatus(item);

        if (laundryStatus.shouldReturnToClean) {
          return markAsClean(item);
        }
      }
      return item;
    }).toList();
  }

  /// İnsan dostu laundry durumu açıklaması
  String getLaundryStatusMessage(ClothingItem item) {
    final status = checkLaundryStatus(item);

    switch (item.cleaningStatus) {
      case CleaningStatus.clean:
        return 'Temiz - Giymeye hazır ✓';
      case CleaningStatus.needsCleaning:
        return 'Temizleme gerekli 🧺';
      case CleaningStatus.inLaundry:
        final remainingDays = laundryDurationInDays - status.daysInLaundry;
        if (remainingDays <= 0) {
          return 'Temizlenmeye hazır (otomatik güncellenecek)';
        }
        return 'Çamaşırda ($remainingDays gün kaldı) ⏳';
      case CleaningStatus.justCleaned:
        return 'Az önce temizlendi 🆕';
    }
  }

  /// Kıyafet, öneri algoritmasında kullanılabilir mi?
  /// (Temizde ve çamaşırda değil)
  bool canBeRecommended(ClothingItem item) {
    return item.cleaningStatus == CleaningStatus.clean ||
        item.cleaningStatus == CleaningStatus.justCleaned;
  }

  /// Tüm uygun (temiz) kıyafetleri filtrele
  List<ClothingItem> getAvailableForRecommendation(
      List<ClothingItem> wardrobe) {
    return wardrobe.where((item) => canBeRecommended(item)).toList();
  }
}
