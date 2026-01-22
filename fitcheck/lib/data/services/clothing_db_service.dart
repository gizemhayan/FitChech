import 'package:sqflite/sqflite.dart';
import 'package:fitcheck/data/database/app_database.dart';
import 'package:fitcheck/domain/entities/clothing_item.dart';
import 'package:fitcheck/data/services/auth_service.dart';

class ClothingDbService {
  final AppDatabase _db = AppDatabase.instance;
  final AuthService _authService = AuthService();

  // Mevcut kullanıcının ID'sini al
  Future<int?> _getCurrentUserId() async {
    final user = await _authService.getCurrentUser();
    return user?['userId'] as int?;
  }

  // Tüm kıyafetleri getir (sadece mevcut kullanıcının)
  Future<List<ClothingItem>> getAllClothing() async {
    final userId = await _getCurrentUserId();
    if (userId == null) return [];
    
    final db = await _db.database;
    final maps = await db.query(
      'clothing_items',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'created_at DESC',
    );
    
    return maps.map((map) => _clothingFromMap(map)).toList();
  }

  // Kıyafet ekle
  Future<void> addClothing(ClothingItem item) async {
    final userId = await _getCurrentUserId();
    if (userId == null) throw Exception('Kullanıcı oturumu bulunamadı');
    
    final db = await _db.database;
    final itemMap = _clothingToMap(item);
    itemMap['user_id'] = userId; // Kullanıcı ID'sini ekle
    
    await db.insert(
      'clothing_items',
      itemMap,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // Kıyafet güncelle
  Future<void> updateClothing(ClothingItem item) async {
    final db = await _db.database;
    await db.update(
      'clothing_items',
      _clothingToMap(item),
      where: 'id = ?',
      whereArgs: [item.id],
    );
  }

  // Kıyafet sil
  Future<void> deleteClothing(String id) async {
    final db = await _db.database;
    await db.delete(
      'clothing_items',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Kategoriye göre getir
  Future<List<ClothingItem>> getByOccasion(ClothingOccasion occasion) async {
    final userId = await _getCurrentUserId();
    if (userId == null) return [];
    
    final db = await _db.database;
    final maps = await db.query(
      'clothing_items',
      where: 'occasion = ? AND user_id = ?',
      whereArgs: [occasion.toString(), userId],
    );
    
    return maps.map((map) => _clothingFromMap(map)).toList();
  }

  // Favorileri getir
  Future<List<ClothingItem>> getFavorites() async {
    final userId = await _getCurrentUserId();
    if (userId == null) return [];
    
    final db = await _db.database;
    final maps = await db.query(
      'clothing_items',
      where: 'is_favorite = ? AND user_id = ?',
      whereArgs: [1, userId],
    );
    
    return maps.map((map) => _clothingFromMap(map)).toList();
  }

  // Map'ten ClothingItem'a dönüştür
  ClothingItem _clothingFromMap(Map<String, dynamic> map) {
    return ClothingItem(
      id: map['id'] as String,
      name: map['name'] as String,
      type: ClothingType.values.firstWhere(
        (e) => e.toString() == map['type'],
        orElse: () => ClothingType.other,
      ),
      color: map['color'] as String?,
      brand: map['brand'] as String?,
      occasion: ClothingOccasion.values.firstWhere(
        (e) => e.toString() == map['occasion'],
        orElse: () => ClothingOccasion.casual,
      ),
      cleaningStatus: CleaningStatus.values.firstWhere(
        (e) => e.toString() == map['cleaning_status'],
        orElse: () => CleaningStatus.clean,
      ),
      isFavorite: (map['is_favorite'] as int) == 1,
      inTodayOutfit: (map['in_today_outfit'] as int?) == 1,
      inLaundry: (map['in_laundry'] as int?) == 1,
      lastWornDate: map['last_worn'] != null 
        ? DateTime.parse(map['last_worn'] as String) 
        : DateTime.now(),
      dateAdded: map['purchase_date'] != null
        ? DateTime.parse(map['purchase_date'] as String)
        : DateTime.now(),
      imagePath: map['image_path'] as String?,
      size: null,
      tags: map['notes'] != null ? [map['notes'] as String] : null,
    );
  }

  // ClothingItem'dan Map'e dönüştür
  Map<String, dynamic> _clothingToMap(ClothingItem item) {
    return {
      'id': item.id,
      'name': item.name,
      'type': item.type.toString(),
      'color': item.color,
      'brand': item.brand,
      'occasion': item.occasion.toString(),
      'season': 'Season.allSeasons', // Geçici
      'cleaning_status': item.cleaningStatus.toString(),
      'is_favorite': item.isFavorite ? 1 : 0,
      'in_today_outfit': item.inTodayOutfit ? 1 : 0,
      'in_laundry': item.inLaundry ? 1 : 0,
      'last_worn': item.lastWornDate.toIso8601String(),
      'purchase_date': item.dateAdded.toIso8601String(),
      'image_path': item.imagePath,
      'notes': item.tags?.join(', '),
      'created_at': DateTime.now().toIso8601String(),
    };
  }

  // Bugünün kombinini getir
  Future<List<ClothingItem>> getTodayOutfit() async {
    final userId = await _getCurrentUserId();
    if (userId == null) return [];
    
    final db = await _db.database;
    final maps = await db.query(
      'clothing_items',
      where: 'in_today_outfit = ? AND user_id = ?',
      whereArgs: [1, userId],
    );
    
    return maps.map((map) => _clothingFromMap(map)).toList();
  }

  // Kıyafeti bugünün kombinineekle/çıkar
  Future<void> toggleTodayOutfit(String clothingId) async {
    final db = await _db.database;
    
    // Önce mevcut durumu kontrol et
    final result = await db.query(
      'clothing_items',
      where: 'id = ?',
      whereArgs: [clothingId],
    );
    
    if (result.isNotEmpty) {
      final current = result.first['in_today_outfit'] as int;
      await db.update(
        'clothing_items',
        {'in_today_outfit': current == 1 ? 0 : 1},
        where: 'id = ?',
        whereArgs: [clothingId],
      );
    }
  }

  // Kıyafeti çamaşıra at/çıkar
  Future<void> toggleLaundry(String clothingId) async {
    final db = await _db.database;
    
    // Önce mevcut durumu kontrol et
    final result = await db.query(
      'clothing_items',
      where: 'id = ?',
      whereArgs: [clothingId],
    );
    
    if (result.isNotEmpty) {
      final current = result.first['in_laundry'] as int;
      final newInLaundry = current == 1 ? 0 : 1;
      final newCleaningStatus = newInLaundry == 1 ? 'inLaundry' : 'clean';
      
      print('🧺 toggleLaundry: clothingId=$clothingId, current=$current, newInLaundry=$newInLaundry');
      
      await db.update(
        'clothing_items',
        {
          'in_laundry': newInLaundry,
          'cleaning_status': newCleaningStatus,
        },
        where: 'id = ?',
        whereArgs: [clothingId],
      );
      
      print('✅ toggleLaundry: Veritabanı güncellendi');
    } else {
      print('❌ toggleLaundry: Kıyafet bulunamadı - $clothingId');
    }
  }
}
