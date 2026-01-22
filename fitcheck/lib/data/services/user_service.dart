import 'package:sqflite/sqflite.dart';
import 'package:fitcheck/data/database/app_database.dart';
import 'package:fitcheck/domain/models/user_profile.dart';

class UserService {
  final AppDatabase _db = AppDatabase.instance;

  // Kullanıcı profilini getir
  Future<UserProfile?> getUserProfile() async {
    final db = await _db.database;
    final maps = await db.query('user_profile', limit: 1);
    
    if (maps.isEmpty) return null;
    return UserProfile.fromJson(maps.first);
  }

  // Kullanıcı profilini güncelle
  Future<void> updateUserProfile(UserProfile profile) async {
    final db = await _db.database;
    await db.update(
      'user_profile',
      profile.toJson(),
      where: 'id = ?',
      whereArgs: [profile.id],
    );
  }

  // XP ekle
  Future<UserProfile?> addXP(int xp, String reason) async {
    final profile = await getUserProfile();
    if (profile == null) return null;

    final updatedProfile = profile.addXP(xp);
    await updateUserProfile(updatedProfile);

    // Aktiviteyi kaydet
    await _logActivity('xp_earned', reason, xp);

    return updatedProfile;
  }

  // Streak güncelle
  Future<void> updateStreak() async {
    final profile = await getUserProfile();
    if (profile == null) return;

    final updatedProfile = profile.copyWith(
      streakDays: profile.streakDays + 1,
      updatedAt: DateTime.now(),
    );
    await updateUserProfile(updatedProfile);
  }

  // Kıyafet sayısını güncelle
  Future<void> updateOutfitCount(int count) async {
    final profile = await getUserProfile();
    if (profile == null) return;

    final updatedProfile = profile.copyWith(
      totalOutfits: count,
      updatedAt: DateTime.now(),
    );
    await updateUserProfile(updatedProfile);
  }

  // Favori sayısını güncelle
  Future<void> updateFavoriteCount(int count) async {
    final profile = await getUserProfile();
    if (profile == null) return;

    final updatedProfile = profile.copyWith(
      favoriteCount: count,
      updatedAt: DateTime.now(),
    );
    await updateUserProfile(updatedProfile);
  }

  // Aktivite kaydet
  Future<void> _logActivity(String type, String description, int xp) async {
    final db = await _db.database;
    await db.insert('daily_activities', {
      'activity_type': type,
      'description': description,
      'xp_earned': xp,
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  // Bugünün aktivitelerini getir
  Future<List<Map<String, dynamic>>> getTodayActivities() async {
    final db = await _db.database;
    final today = DateTime.now();
    final startOfDay = DateTime(today.year, today.month, today.day);
    
    return await db.query(
      'daily_activities',
      where: 'created_at >= ?',
      whereArgs: [startOfDay.toIso8601String()],
      orderBy: 'created_at DESC',
    );
  }

  // Toplam kazanılan XP
  Future<int> getTotalXPEarned() async {
    final db = await _db.database;
    final result = await db.rawQuery(
      'SELECT SUM(xp_earned) as total FROM daily_activities'
    );
    return (result.first['total'] as int?) ?? 0;
  }
}
