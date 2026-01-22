import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fitcheck/domain/entities/clothing_item.dart';
import 'package:fitcheck/domain/entities/outfit.dart';
import 'package:fitcheck/data/services/fitcheck_service_locator.dart';
import 'package:fitcheck/data/services/laundry_service.dart';
import 'package:fitcheck/data/services/outfit_suggestion_service.dart';
import 'package:fitcheck/data/services/clothing_storage_service.dart';
import 'package:fitcheck/data/services/clothing_db_service.dart';
import 'package:fitcheck/data/services/user_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

/// Tüm kıyafetlerin ve kombinlerin durumunu yöneten Provider
final clothingProvider =
    StateNotifierProvider<ClothingNotifier, ClothingState>((ref) {
  return ClothingNotifier();
});

class ClothingState {
  final List<ClothingItem> wardrobe;
  final List<Outfit> suggestedOutfits;
  final int laundryCount;
  final bool isLoading;
  final String? error;

  ClothingState({
    this.wardrobe = const [],
    this.suggestedOutfits = const [],
    this.laundryCount = 0,
    this.isLoading = false,
    this.error,
  });

  ClothingState copyWith({
    List<ClothingItem>? wardrobe,
    List<Outfit>? suggestedOutfits,
    int? laundryCount,
    bool? isLoading,
    String? error,
  }) {
    return ClothingState(
      wardrobe: wardrobe ?? this.wardrobe,
      suggestedOutfits: suggestedOutfits ?? this.suggestedOutfits,
      laundryCount: laundryCount ?? this.laundryCount,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }

  /// Tüm kıyafet sayısını al
  int getTotalClothingCount() => wardrobe.length;

  /// Favori kıyafetleri al
  List<ClothingItem> getFavorites() =>
      wardrobe.where((item) => item.isFavorite).toList();

  /// Temiz kıyafetleri al
  List<ClothingItem> getCleanClothing() =>
      wardrobe.where((item) => item.cleaningStatus == CleaningStatus.clean).toList();
}

class ClothingNotifier extends StateNotifier<ClothingState> {
  late final LaundryService _laundryService;
  late final OutfitSuggestionService _outfitService;
  final UserService _userService = UserService();
  final ClothingDbService _clothingDbService = ClothingDbService();
  ClothingStorageService? _storageService;

  ClothingNotifier() : super(ClothingState()) {
    _initializeServices();
    _initializeStorage();
  }

  void _initializeServices() {
    final serviceLocator = FitCheckServiceLocator();
    _laundryService = serviceLocator.laundry;
    _outfitService = serviceLocator.outfitSuggestion;
  }

  /// Storage'ı başlat ve verileri yükle
  Future<void> _initializeStorage() async {
    try {
      // Veritabanından kıyafetleri yükle
      final savedWardrobe = await _clothingDbService.getAllClothing();
      
      // Eğer veritabanı boşsa mock data ekle
      if (savedWardrobe.isEmpty) {
        final mockWardrobe = _generateMockWardrobe();
        for (final item in mockWardrobe) {
          await _clothingDbService.addClothing(item);
        }
        _updateLaundryCount(mockWardrobe);
        state = state.copyWith(wardrobe: mockWardrobe);
      } else {
        // Veritabanındaki verileri kullan
        _updateLaundryCount(savedWardrobe);
        state = state.copyWith(wardrobe: savedWardrobe);
      }
    } catch (e) {
      print('Storage initialization error: $e');
      // Hata durumunda boş liste ile devam et
      state = state.copyWith(wardrobe: []);
    }
  }

  /// Mock veri ile başlangıç (test amacıyla)
  void _initializeWithMockData() {
    final mockWardrobe = _generateMockWardrobe();
    _updateLaundryCount(mockWardrobe);
    state = state.copyWith(wardrobe: mockWardrobe);
    _saveWardrobe(); // İlk mock data'yı kaydet
  }

  /// Mock kıyafet verisi oluştur
  List<ClothingItem> _generateMockWardrobe() {
    const uuid = Uuid();
    final now = DateTime.now();

    return [
      // OFİS / İŞ İÇİN
      ClothingItem(
        id: uuid.v4(),
        name: 'Mavi Gömlek',
        type: ClothingType.shirt,
        color: 'Mavi',
        brand: 'Nike',
        size: 'M',
        occasion: ClothingOccasion.work,
        cleaningStatus: CleaningStatus.clean,
        lastWornDate: now.subtract(const Duration(days: 5)),
        dateAdded: now.subtract(const Duration(days: 30)),
        isFavorite: true,
      ),
      ClothingItem(
        id: uuid.v4(),
        name: 'Beyaz Gömlek',
        type: ClothingType.shirt,
        color: 'Beyaz',
        brand: 'Tommy Hilfiger',
        size: 'M',
        occasion: ClothingOccasion.work,
        cleaningStatus: CleaningStatus.clean,
        lastWornDate: now.subtract(const Duration(days: 8)),
        dateAdded: now.subtract(const Duration(days: 25)),
      ),
      ClothingItem(
        id: uuid.v4(),
        name: 'Siyah Pantolon',
        type: ClothingType.pants,
        color: 'Siyah',
        brand: 'Zara',
        size: 'M',
        occasion: ClothingOccasion.work,
        cleaningStatus: CleaningStatus.clean,
        lastWornDate: now.subtract(const Duration(days: 3)),
        dateAdded: now.subtract(const Duration(days: 45)),
      ),
      ClothingItem(
        id: uuid.v4(),
        name: 'Gri Blazer',
        type: ClothingType.jacket,
        color: 'Gri',
        brand: 'Mango',
        size: 'M',
        occasion: ClothingOccasion.work,
        cleaningStatus: CleaningStatus.clean,
        lastWornDate: now.subtract(const Duration(days: 6)),
        dateAdded: now.subtract(const Duration(days: 50)),
      ),
      
      // OKUL / GÜNLÜK
      ClothingItem(
        id: uuid.v4(),
        name: 'Gri Hoodie',
        type: ClothingType.sweater,
        color: 'Gri',
        brand: 'Adidas',
        size: 'M',
        occasion: ClothingOccasion.casual,
        cleaningStatus: CleaningStatus.clean,
        lastWornDate: now.subtract(const Duration(days: 1)),
        dateAdded: now.subtract(const Duration(days: 20)),
      ),
      ClothingItem(
        id: uuid.v4(),
        name: 'Lacivert Sweatshirt',
        type: ClothingType.sweater,
        color: 'Lacivert',
        brand: 'Pull&Bear',
        size: 'M',
        occasion: ClothingOccasion.casual,
        cleaningStatus: CleaningStatus.clean,
        lastWornDate: now.subtract(const Duration(days: 4)),
        dateAdded: now.subtract(const Duration(days: 15)),
      ),
      ClothingItem(
        id: uuid.v4(),
        name: 'Koyu Mavi Jeans',
        type: ClothingType.pants,
        color: 'Mavi',
        brand: 'Levi\'s',
        size: 'M',
        occasion: ClothingOccasion.casual,
        cleaningStatus: CleaningStatus.inLaundry,
        lastWornDate: now.subtract(const Duration(days: 2)),
        dateAdded: now.subtract(const Duration(days: 60)),
      ),
      ClothingItem(
        id: uuid.v4(),
        name: 'Beyaz T-Shirt',
        type: ClothingType.tshirt,
        color: 'Beyaz',
        brand: 'H&M',
        size: 'M',
        occasion: ClothingOccasion.casual,
        cleaningStatus: CleaningStatus.clean,
        lastWornDate: now.subtract(const Duration(days: 1)),
        dateAdded: now.subtract(const Duration(days: 10)),
      ),
      ClothingItem(
        id: uuid.v4(),
        name: 'Siyah T-Shirt',
        type: ClothingType.tshirt,
        color: 'Siyah',
        brand: 'Zara',
        size: 'M',
        occasion: ClothingOccasion.casual,
        cleaningStatus: CleaningStatus.clean,
        lastWornDate: now.subtract(const Duration(days: 3)),
        dateAdded: now.subtract(const Duration(days: 12)),
      ),
      ClothingItem(
        id: uuid.v4(),
        name: 'Gri Eşofman Altı',
        type: ClothingType.pants,
        color: 'Gri',
        brand: 'Nike',
        size: 'M',
        occasion: ClothingOccasion.casual,
        cleaningStatus: CleaningStatus.clean,
        lastWornDate: now.subtract(const Duration(days: 2)),
        dateAdded: now.subtract(const Duration(days: 18)),
      ),
      
      // SPOR
      ClothingItem(
        id: uuid.v4(),
        name: 'Mor Sporcu Tayt',
        type: ClothingType.pants,
        color: 'Mor',
        brand: 'Nike',
        size: 'S',
        occasion: ClothingOccasion.sports,
        cleaningStatus: CleaningStatus.clean,
        lastWornDate: now.subtract(const Duration(days: 1)),
        dateAdded: now.subtract(const Duration(days: 22)),
      ),
      ClothingItem(
        id: uuid.v4(),
        name: 'Yeşil Sporcu Üst',
        type: ClothingType.tshirt,
        color: 'Yeşil',
        brand: 'Adidas',
        size: 'M',
        occasion: ClothingOccasion.sports,
        cleaningStatus: CleaningStatus.inLaundry,
        lastWornDate: now.subtract(const Duration(days: 1)),
        dateAdded: now.subtract(const Duration(days: 28)),
      ),
      ClothingItem(
        id: uuid.v4(),
        name: 'Siyah Şort',
        type: ClothingType.shorts,
        color: 'Siyah',
        brand: 'Under Armour',
        size: 'S',
        occasion: ClothingOccasion.sports,
        cleaningStatus: CleaningStatus.clean,
        lastWornDate: now.subtract(const Duration(days: 3)),
        dateAdded: now.subtract(const Duration(days: 26)),
      ),
      
      // BULUŞMA / PARTI
      ClothingItem(
        id: uuid.v4(),
        name: 'Kırmızı Elbise',
        type: ClothingType.dress,
        color: 'Kırmızı',
        brand: 'MANGO',
        size: 'S',
        occasion: ClothingOccasion.party,
        cleaningStatus: CleaningStatus.clean,
        lastWornDate: now.subtract(const Duration(days: 7)),
        dateAdded: now.subtract(const Duration(days: 40)),
        isFavorite: true,
      ),
      ClothingItem(
        id: uuid.v4(),
        name: 'Siyah Mini Etek',
        type: ClothingType.skirt,
        color: 'Siyah',
        brand: 'Bershka',
        size: 'S',
        occasion: ClothingOccasion.party,
        cleaningStatus: CleaningStatus.clean,
        lastWornDate: now.subtract(const Duration(days: 10)),
        dateAdded: now.subtract(const Duration(days: 35)),
      ),
      ClothingItem(
        id: uuid.v4(),
        name: 'Mavi Kot Ceket',
        type: ClothingType.jacket,
        color: 'Mavi',
        brand: 'Levi\'s',
        size: 'M',
        occasion: ClothingOccasion.party,
        cleaningStatus: CleaningStatus.clean,
        lastWornDate: now.subtract(const Duration(days: 12)),
        dateAdded: now.subtract(const Duration(days: 55)),
      ),
      
      // AYAKKABILAR
      ClothingItem(
        id: uuid.v4(),
        name: 'Beyaz Sneaker',
        type: ClothingType.shoes,
        color: 'Beyaz',
        brand: 'Converse',
        size: '37',
        occasion: ClothingOccasion.casual,
        cleaningStatus: CleaningStatus.clean,
        lastWornDate: now.subtract(const Duration(days: 2)),
        dateAdded: now.subtract(const Duration(days: 50)),
      ),
      ClothingItem(
        id: uuid.v4(),
        name: 'Siyah Oxford Ayakkabı',
        type: ClothingType.shoes,
        color: 'Siyah',
        brand: 'Clarks',
        size: '37',
        occasion: ClothingOccasion.formal,
        cleaningStatus: CleaningStatus.clean,
        lastWornDate: now.subtract(const Duration(days: 10)),
        dateAdded: now.subtract(const Duration(days: 35)),
      ),
      ClothingItem(
        id: uuid.v4(),
        name: 'Kahverengi Bot',
        type: ClothingType.shoes,
        color: 'Kahverengi',
        brand: 'Timberland',
        size: '37',
        occasion: ClothingOccasion.casual,
        cleaningStatus: CleaningStatus.clean,
        lastWornDate: now.subtract(const Duration(days: 5)),
        dateAdded: now.subtract(const Duration(days: 42)),
      ),
      ClothingItem(
        id: uuid.v4(),
        name: 'Kırmızı Topuklu',
        type: ClothingType.shoes,
        color: 'Kırmızı',
        brand: 'Nine West',
        size: '37',
        occasion: ClothingOccasion.party,
        cleaningStatus: CleaningStatus.clean,
        lastWornDate: now.subtract(const Duration(days: 15)),
        dateAdded: now.subtract(const Duration(days: 48)),
      ),
    ];
  }

  /// Çamaşır sayısını güncelle
  void _updateLaundryCount(List<ClothingItem> wardrobe) {
    final laundryCount = wardrobe
        .where((item) => item.inLaundry)
        .length;
    state = state.copyWith(laundryCount: laundryCount);
  }

  /// Tüm kıyafetlerin çamaşır durumlarını otomatik güncelle
  Future<void> updateLaundryStatus() async {
    try {
      state = state.copyWith(isLoading: true, error: null);

      final updatedWardrobe =
          _laundryService.updateAutoLaundryStatus(state.wardrobe);

      _updateLaundryCount(updatedWardrobe);
      state = state.copyWith(
        wardrobe: updatedWardrobe,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        error: 'Çamaşır durumu güncellenirken hata oluştu: $e',
        isLoading: false,
      );
    }
  }

  /// Kıyafet giyildi olarak işaretle
  Future<void> markClothingAsWorn(String clothingItemId) async {
    try {
      final itemIndex =
          state.wardrobe.indexWhere((item) => item.id == clothingItemId);

      if (itemIndex == -1) return;

      final updatedItem =
          _laundryService.markAsWorn(state.wardrobe[itemIndex]);

      final updatedWardrobe = [...state.wardrobe];
      updatedWardrobe[itemIndex] = updatedItem;

      _updateLaundryCount(updatedWardrobe);
      state = state.copyWith(wardrobe: updatedWardrobe);
    } catch (e) {
      state = state.copyWith(error: 'Kıyafet işaretlenirken hata oluştu: $e');
    }
  }

  /// Belirtilen kategoriye göre kombin önerisi al
  Future<void> suggestOutfitForOccasion(OutfitOccasion occasion) async {
    try {
      state = state.copyWith(isLoading: true, error: null);

      // Çamaşır durumlarını önce güncelle
      final updatedWardrobe =
          _laundryService.updateAutoLaundryStatus(state.wardrobe);

      // Kombinleri öner
      final suggestions = _outfitService.suggestMultipleOutfits(
        wardrobe: updatedWardrobe,
        occasion: occasion,
        suggestionCount: 3,
      );

      state = state.copyWith(
        wardrobe: updatedWardrobe,
        suggestedOutfits: suggestions,
        isLoading: false,
      );

      _updateLaundryCount(updatedWardrobe);
    } catch (e) {
      state = state.copyWith(
        error: 'Kombin önerisi alınırken hata oluştu: $e',
        isLoading: false,
      );
    }
  }

  /// Favori olarak işaretle/kaldır
  void toggleFavorite(String clothingItemId) async {
    final itemIndex =
        state.wardrobe.indexWhere((item) => item.id == clothingItemId);

    if (itemIndex == -1) return;

    final wasNotFavorite = !state.wardrobe[itemIndex].isFavorite;
    final updatedItem =
        state.wardrobe[itemIndex].copyWith(isFavorite: wasNotFavorite);

    final updatedWardrobe = [...state.wardrobe];
    updatedWardrobe[itemIndex] = updatedItem;

    state = state.copyWith(wardrobe: updatedWardrobe);
    
    // Veritabanını güncelle
    await _clothingDbService.updateClothing(updatedItem);
    
    // Favoriye eklendiyse XP kazan
    if (wasNotFavorite) {
      await _userService.addXP(5, 'Favorilere eklendi: ${updatedItem.name}');
      final favoriteCount = updatedWardrobe.where((item) => item.isFavorite).length;
      await _userService.updateFavoriteCount(favoriteCount);
    }
  }

  /// Kıyafet ekle
  void addClothingItem(ClothingItem item) async {
    final updatedWardrobe = [...state.wardrobe, item];
    _updateLaundryCount(updatedWardrobe);
    state = state.copyWith(wardrobe: updatedWardrobe);
    
    // Veritabanına kaydet
    await _clothingDbService.addClothing(item);
    
    // XP kazan ve kullanıcı istatistiklerini güncelle
    await _userService.addXP(10, 'Yeni kıyafet eklendi: ${item.name}');
    await _userService.updateOutfitCount(updatedWardrobe.length);
  }

  /// Kıyafeti sil
  void removeClothingItem(String clothingItemId) async {
    final updatedWardrobe = state.wardrobe
        .where((item) => item.id != clothingItemId)
        .toList();
    _updateLaundryCount(updatedWardrobe);
    state = state.copyWith(wardrobe: updatedWardrobe);
    
    // Veritabanından sil
    await _clothingDbService.deleteClothing(clothingItemId);
    await _userService.updateOutfitCount(updatedWardrobe.length);
  }

  /// Belirtilen kategorideki kıyafetleri filtrele
  List<ClothingItem> getClothingByOccasion(ClothingOccasion occasion) {
    return state.wardrobe
        .where((item) => item.occasion == occasion)
        .toList();
  }

  /// Belirtilen tipte kıyafetleri filtrele
  List<ClothingItem> getClothingByType(ClothingType type) {
    return state.wardrobe
        .where((item) => item.type == type)
        .toList();
  }

  /// Favori kıyafetleri al
  List<ClothingItem> getFavorites() {
    return state.wardrobe.where((item) => item.isFavorite).toList();
  }

  /// Temiz kıyafetleri al
  List<ClothingItem> getCleanClothing() {
    return state.wardrobe
        .where((item) => _laundryService.canBeRecommended(item))
        .toList();
  }

  /// Çamaşırdaki kıyafet sayısını al
  int getLaundryCount() {
    return state.laundryCount;
  }

  /// Tüm kıyafet sayısını al
  int getTotalClothingCount() {
    return state.wardrobe.length;
  }

  /// Wardrobe'u storage'a kaydet
  Future<void> _saveWardrobe() async {
    if (_storageService != null) {
      try {
        await _storageService!.saveWardrobe(state.wardrobe);
      } catch (e) {
        print('Save wardrobe error: $e');
      }
    }
  }

  /// Tüm verileri temizle
  Future<void> clearAllData() async {
    if (_storageService != null) {
      await _storageService!.clearWardrobe();
    }
    state = ClothingState();
  }

  /// Bugünün kombinini getir
  Future<List<ClothingItem>> getTodayOutfit() async {
    return await _clothingDbService.getTodayOutfit();
  }

  /// Kıyafeti bugünün kombinineekle/çıkar
  Future<void> toggleTodayOutfit(String clothingId) async {
    await _clothingDbService.toggleTodayOutfit(clothingId);
    // Veritabanından yeniden yükle
    final updatedWardrobe = await _clothingDbService.getAllClothing();
    state = state.copyWith(wardrobe: updatedWardrobe);
    _updateLaundryCount(updatedWardrobe);
  }

  /// Kıyafeti çamaşıra at/çıkar
  Future<void> toggleLaundry(String clothingId) async {
    await _clothingDbService.toggleLaundry(clothingId);
    // Veritabanından yeniden yükle
    final updatedWardrobe = await _clothingDbService.getAllClothing();
    state = state.copyWith(wardrobe: updatedWardrobe);
    _updateLaundryCount(updatedWardrobe);
  }
}
