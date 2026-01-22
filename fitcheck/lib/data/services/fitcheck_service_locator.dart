import 'background_removal_service.dart';
import 'laundry_service.dart';
import 'outfit_suggestion_service.dart';
import 'social_wardrobe_service.dart';

/// Tüm servislerin merkezi yönetimi
/// Uygulamada tek bir noktadan tüm iş mantığı servislerine erişim sağlar
class FitCheckServiceLocator {
  static final FitCheckServiceLocator _instance =
      FitCheckServiceLocator._internal();

  late LaundryService _laundryService;
  late OutfitSuggestionService _outfitSuggestionService;
  late BackgroundRemovalService _backgroundRemovalService;
  late SocialWardrobeService _socialWardrobeService;

  factory FitCheckServiceLocator() {
    return _instance;
  }

  FitCheckServiceLocator._internal() {
    _initializeServices();
  }

  void _initializeServices() {
    _laundryService = LaundryService();
    _outfitSuggestionService = OutfitSuggestionService();
    _backgroundRemovalService = BackgroundRemovalService();
    _socialWardrobeService = SocialWardrobeService();
  }

  /// Çamaşır yönetim servisi
  LaundryService get laundry => _laundryService;

  /// Kombin önerileri servisi
  OutfitSuggestionService get outfitSuggestion => _outfitSuggestionService;

  /// Arka plan silme servisi
  BackgroundRemovalService get backgroundRemoval => _backgroundRemovalService;

  /// Sosyal dolap servisi
  SocialWardrobeService get socialWardrobe => _socialWardrobeService;

  /// Tüm servisleri yeniden başlat (özellikle test için)
  void reset() {
    _initializeServices();
  }
}
