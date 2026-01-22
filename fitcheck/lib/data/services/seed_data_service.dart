import 'package:fitcheck/data/database/app_database.dart';
import 'package:sqflite/sqflite.dart';

class SeedDataService {
  static Future<void> seedInitialData() async {
    final db = await AppDatabase.instance.database;
    
    try {
      // Zaten veri var mı kontrol et
      final existingClothing = await db.query('clothing_items', limit: 1);
      if (existingClothing.isNotEmpty) {
        print('Veri zaten mevcut, seed data atlanıyor.');
        return;
      }
    } catch (e) {
      print('Tablo kontrol hatası (normal olabilir): $e');
      // Tablo yoksa devam et, onCreate onu oluşturacak
      return;
    }

    print('İlk veri oluşturuluyor...');
    
    // Örnek kıyafetler ekle
    final sampleClothes = [
      {
        'id': 'cloth_001',
        'name': 'Beyaz Gömlek',
        'type': 'Üst',
        'color': 'Beyaz',
        'brand': 'Mavi',
        'occasion': 'Günlük',
        'season': 'Tüm Sezonlar',
        'cleaning_status': 'Temiz',
        'is_favorite': 1,
        'image_path': null,
        'created_at': DateTime.now().toIso8601String(),
      },
      {
        'id': 'cloth_002',
        'name': 'Mavi Jean',
        'type': 'Alt',
        'color': 'Mavi',
        'brand': 'Levi\'s',
        'occasion': 'Günlük',
        'season': 'Tüm Sezonlar',
        'cleaning_status': 'Temiz',
        'is_favorite': 1,
        'image_path': null,
        'created_at': DateTime.now().toIso8601String(),
      },
      {
        'id': 'cloth_003',
        'name': 'Siyah Pantolon',
        'type': 'Alt',
        'color': 'Siyah',
        'brand': 'Koton',
        'occasion': 'İş',
        'season': 'Tüm Sezonlar',
        'cleaning_status': 'Kirli',
        'is_favorite': 0,
        'image_path': null,
        'created_at': DateTime.now().toIso8601String(),
      },
      {
        'id': 'cloth_004',
        'name': 'Beyaz Tişört',
        'type': 'Üst',
        'color': 'Beyaz',
        'brand': 'H&M',
        'occasion': 'Günlük',
        'season': 'Yaz',
        'cleaning_status': 'Kirli',
        'is_favorite': 0,
        'image_path': null,
        'created_at': DateTime.now().toIso8601String(),
      },
      {
        'id': 'cloth_005',
        'name': 'Gri Kazak',
        'type': 'Üst',
        'color': 'Gri',
        'brand': 'Zara',
        'occasion': 'Günlük',
        'season': 'Kış',
        'cleaning_status': 'Temiz',
        'is_favorite': 1,
        'image_path': null,
        'created_at': DateTime.now().toIso8601String(),
      },
      {
        'id': 'cloth_006',
        'name': 'Siyah Etek',
        'type': 'Alt',
        'color': 'Siyah',
        'brand': 'Mango',
        'occasion': 'Özel',
        'season': 'Tüm Sezonlar',
        'cleaning_status': 'Temiz',
        'is_favorite': 0,
        'image_path': null,
        'created_at': DateTime.now().toIso8601String(),
      },
      {
        'id': 'cloth_007',
        'name': 'Lacivert Blazer',
        'type': 'Üst',
        'color': 'Lacivert',
        'brand': 'Network',
        'occasion': 'İş',
        'season': 'Tüm Sezonlar',
        'cleaning_status': 'Temiz',
        'is_favorite': 1,
        'image_path': null,
        'created_at': DateTime.now().toIso8601String(),
      },
      {
        'id': 'cloth_008',
        'name': 'Kahverengi Sweatshirt',
        'type': 'Üst',
        'color': 'Kahverengi',
        'brand': 'Pull&Bear',
        'occasion': 'Günlük',
        'season': 'Sonbahar',
        'cleaning_status': 'Temiz',
        'is_favorite': 0,
        'image_path': null,
        'created_at': DateTime.now().toIso8601String(),
      },
      {
        'id': 'cloth_009',
        'name': 'Kırmızı Elbise',
        'type': 'Elbise',
        'color': 'Kırmızı',
        'brand': 'LC Waikiki',
        'occasion': 'Özel',
        'season': 'Yaz',
        'cleaning_status': 'Kirli',
        'is_favorite': 1,
        'image_path': null,
        'created_at': DateTime.now().toIso8601String(),
      },
      {
        'id': 'cloth_010',
        'name': 'Spor Ayakkabı',
        'type': 'Ayakkabı',
        'color': 'Beyaz',
        'brand': 'Nike',
        'occasion': 'Spor',
        'season': 'Tüm Sezonlar',
        'cleaning_status': 'Temiz',
        'is_favorite': 0,
        'image_path': null,
        'created_at': DateTime.now().toIso8601String(),
      },
    ];

    // Batch insert
    final batch = db.batch();
    for (var clothing in sampleClothes) {
      batch.insert('clothing_items', clothing);
    }
    await batch.commit(noResult: true);

    // Kullanıcı profilini güncelle
    await db.update(
      'user_profile',
      {
        'total_outfits': 10,
        'favorite_count': 5,
        'current_xp': 100, // 10 kıyafet * 10 XP
        'updated_at': DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [1],
    );

    print('İlk veri başarıyla oluşturuldu: 10 kıyafet, 3 kirli, 5 favori');
  }
}
