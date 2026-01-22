import 'package:fitcheck/data/database/app_database.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:crypto/crypto.dart';
import 'dart:convert';

class AuthService {
  static const String _keyLoggedIn = 'is_logged_in';
  static const String _keyUserId = 'user_id';
  static const String _keyUserName = 'user_name';

  /// Kullanıcı kayıt ol
  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final db = await AppDatabase.instance.database;

    // Email kontrolü
    final existing = await db.query(
      'user_profile',
      where: 'email = ?',
      whereArgs: [email],
    );

    if (existing.isNotEmpty) {
      return {'success': false, 'message': 'Bu e-posta zaten kayıtlı'};
    }

    // Şifreyi hashle
    final hashedPassword = _hashPassword(password);

    // Kullanıcı oluştur
    final userId = await db.insert('user_profile', {
      'name': name,
      'email': email,
      'password': hashedPassword,
      'level': 1,
      'current_xp': 0,
      'max_xp': 100,
      'total_outfits': 0,
      'favorite_count': 0,
      'streak_days': 0,
      'created_at': DateTime.now().toIso8601String(),
      'updated_at': DateTime.now().toIso8601String(),
    });

    // Oturumu başlat
    await _saveSession(userId, name);

    return {'success': true, 'userId': userId, 'name': name};
  }

  /// Kullanıcı giriş yap
  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final db = await AppDatabase.instance.database;

    final hashedPassword = _hashPassword(password);

    final result = await db.query(
      'user_profile',
      where: 'email = ? AND password = ?',
      whereArgs: [email, hashedPassword],
    );

    if (result.isEmpty) {
      return {'success': false, 'message': 'E-posta veya şifre hatalı'};
    }

    final user = result.first;
    await _saveSession(user['id'] as int, user['name'] as String);

    return {
      'success': true,
      'userId': user['id'],
      'name': user['name'],
    };
  }

  /// Çıkış yap
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }

  /// Oturum durumunu kontrol et
  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyLoggedIn) ?? false;
  }

  /// Mevcut kullanıcı bilgilerini al
  Future<Map<String, dynamic>?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final isLoggedIn = prefs.getBool(_keyLoggedIn) ?? false;

    if (!isLoggedIn) return null;

    return {
      'userId': prefs.getInt(_keyUserId),
      'name': prefs.getString(_keyUserName),
    };
  }

  /// Oturumu kaydet
  Future<void> _saveSession(int userId, String name) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyLoggedIn, true);
    await prefs.setInt(_keyUserId, userId);
    await prefs.setString(_keyUserName, name);
  }

  /// Şifreyi hashle
  String _hashPassword(String password) {
    final bytes = utf8.encode(password);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }
}
