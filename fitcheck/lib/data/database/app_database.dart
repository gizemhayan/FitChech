import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class AppDatabase {
  static final AppDatabase instance = AppDatabase._init();
  static Database? _database;

  AppDatabase._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('fitcheck_v2.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 4,
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );
  }

  Future _upgradeDB(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      // Version 1'den 2'ye: email ve password kolonları ekle
      try {
        await db.execute('ALTER TABLE user_profile ADD COLUMN email TEXT UNIQUE');
      } catch (e) {
        // Kolon zaten varsa hata vermez
      }
      try {
        await db.execute('ALTER TABLE user_profile ADD COLUMN password TEXT');
      } catch (e) {
        // Kolon zaten varsa hata vermez
      }
    }
    if (oldVersion < 3) {
      // Version 2'den 3'e: clothing_items tablosuna user_id ekle
      try {
        await db.execute('ALTER TABLE clothing_items ADD COLUMN user_id INTEGER');
      } catch (e) {
        // Kolon zaten varsa hata vermez
      }
    }
    if (oldVersion < 4) {
      // Version 3'ten 4'e: bugünün kombini ve çamaşır sepeti kolonları ekle
      try {
        await db.execute('ALTER TABLE clothing_items ADD COLUMN in_today_outfit INTEGER DEFAULT 0');
      } catch (e) {}
      try {
        await db.execute('ALTER TABLE clothing_items ADD COLUMN in_laundry INTEGER DEFAULT 0');
      } catch (e) {}
    }
  }

  Future _createDB(Database db, int version) async {
    const idType = 'INTEGER PRIMARY KEY AUTOINCREMENT';
    const textType = 'TEXT NOT NULL';
    const integerType = 'INTEGER NOT NULL';
    const realType = 'REAL NOT NULL';

    // Kıyafetler Tablosu
    await db.execute('''
      CREATE TABLE clothing_items (
        id $textType,
        user_id $integerType,
        name $textType,
        type $textType,
        color $textType,
        brand TEXT,
        occasion $textType,
        season $textType,
        cleaning_status $textType,
        is_favorite INTEGER NOT NULL DEFAULT 0,
        in_today_outfit INTEGER NOT NULL DEFAULT 0,
        in_laundry INTEGER NOT NULL DEFAULT 0,
        last_worn TEXT,
        purchase_date TEXT,
        image_path TEXT,
        notes TEXT,
        created_at $textType,
        PRIMARY KEY (id)
      )
    ''');

    // Kullanıcı Profili Tablosu
    await db.execute('''
      CREATE TABLE user_profile (
        id $idType,
        name $textType,
        email TEXT UNIQUE,
        password TEXT,
        level $integerType,
        current_xp $integerType,
        max_xp $integerType,
        total_outfits $integerType,
        favorite_count $integerType,
        streak_days $integerType,
        created_at $textType,
        updated_at $textType
      )
    ''');

    // Başarımlar/Rozetler Tablosu
    await db.execute('''
      CREATE TABLE achievements (
        id $idType,
        title $textType,
        description $textType,
        icon $textType,
        is_unlocked INTEGER NOT NULL DEFAULT 0,
        unlocked_at TEXT,
        xp_reward $integerType
      )
    ''');

    // Günlük Aktiviteler Tablosu
    await db.execute('''
      CREATE TABLE daily_activities (
        id $idType,
        activity_type $textType,
        description $textType,
        xp_earned $integerType,
        created_at $textType
      )
    ''');

    // Kullanıcı İstatistikleri Tablosu
    await db.execute('''
      CREATE TABLE user_stats (
        id $idType,
        date $textType,
        outfits_created $integerType,
        outfits_worn $integerType,
        favorites_added $integerType,
        time_spent_minutes $integerType
      )
    ''');

    // Örnek başarımlar ekle
    await _insertInitialAchievements(db);
  }

  Future _insertInitialAchievements(Database db) async {
    final achievements = [
      {
        'title': 'İlk Adım',
        'description': 'İlk kıyafetini ekle',
        'icon': 'star',
        'xp_reward': 10,
      },
      {
        'title': 'Moda Tutkunu',
        'description': '10 kıyafet ekle',
        'icon': 'trending_up',
        'xp_reward': 50,
      },
      {
        'title': 'Kombin Ustası',
        'description': 'İlk kombini oluştur',
        'icon': 'palette',
        'xp_reward': 25,
      },
      {
        'title': 'Ateş Gibi',
        'description': '7 gün üst üste giriş yap',
        'icon': 'local_fire_department',
        'xp_reward': 100,
      },
      {
        'title': 'Favori Avcısı',
        'description': '5 kıyafeti favorilere ekle',
        'icon': 'favorite',
        'xp_reward': 30,
      },
      {
        'title': 'Gardırop Kralı',
        'description': '50 kıyafet koleksiyonu',
        'icon': 'castle',
        'xp_reward': 200,
      },
      {
        'title': 'Stil İkonu',
        'description': 'Level 10\'a ulaş',
        'icon': 'emoji_events',
        'xp_reward': 500,
      },
    ];

    for (var achievement in achievements) {
      await db.insert('achievements', achievement);
    }
  }

  Future close() async {
    final db = await instance.database;
    db.close();
  }
}
