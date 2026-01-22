import 'package:fitcheck/domain/entities/friend_wardrobe.dart';

/// Sosyal dolap özelliği servisi
/// Arkadaş dolaplarına erişim ve paylaşım yönetimi
class SocialWardrobeService {
  /// Arkadaş dolaplarının listesi (şu an lokal, later API'den gelecek)
  final Map<String, FriendWardrobe> _friendWardrobes = {};
  
  /// Erişim logları
  final List<WardrobeAccessLog> _accessLogs = [];

  /// Arkadaş dolaplarına verilen izinler
  final Map<String, bool> _accessPermissions = {};

  /// Tüm arkadaş dolaplarını getir
  List<FriendWardrobe> getAllFriendWardrobes() {
    return _friendWardrobes.values.toList();
  }

  /// Herkese açık arkadaş dolaplarını getir
  List<FriendWardrobe> getPublicFriendWardrobes() {
    return _friendWardrobes.values
        .where((wardrobe) => wardrobe.isPublic)
        .toList();
  }

  /// Belirtilen arkadaşın dolapını getir
  FriendWardrobe? getFriendWardrobe(String userId) {
    return _friendWardrobes[userId];
  }

  /// Arkadaş dolapı ekle
  void addFriendWardrobe(FriendWardrobe friendWardrobe) {
    _friendWardrobes[friendWardrobe.userId] = friendWardrobe;
    _accessPermissions[friendWardrobe.userId] = friendWardrobe.isPublic;
  }

  /// Arkadaş dolapını kaldır
  void removeFriendWardrobe(String userId) {
    _friendWardrobes.remove(userId);
    _accessPermissions.remove(userId);
  }

  /// Arkadaşın dolapına erişim izni kontrol et
  bool hasAccessToWardrobe(String userId, String currentUserId) {
    final friendWardrobe = _friendWardrobes[userId];

    if (friendWardrobe == null) {
      return false;
    }

    // Kendi dolapına her zaman erişim
    if (userId == currentUserId) {
      return true;
    }

    // Herkese açık ise erişim var
    if (friendWardrobe.isPublic) {
      return true;
    }

    // Specific permission varsa kontrol et
    return _accessPermissions[userId] ?? false;
  }

  /// Arkadaş dolapına erişim izni ver
  void grantWardrobeAccess(String userId) {
    _accessPermissions[userId] = true;
    _logAccess(userId, 'granted_access');
  }

  /// Arkadaş dolapına erişim izni kaldır
  void revokeWardrobeAccess(String userId) {
    _accessPermissions[userId] = false;
    _logAccess(userId, 'revoked_access');
  }

  /// Arkadaşın dolapından kıyafet ödünç al (future)
  void borrowClothingItem({
    required String fromUserId,
    required String clothingItemId,
    required String currentUserId,
  }) {
    _logAccess(
      fromUserId,
      'borrowed_item_$clothingItemId',
    );
  }

  /// Ödünç alınan kıyafeti geri ver
  void returnBorrowedItem({
    required String fromUserId,
    required String clothingItemId,
    required String currentUserId,
  }) {
    _logAccess(
      fromUserId,
      'returned_item_$clothingItemId',
    );
  }

  /// Arkadaşın kombinini beğen
  void likeOutfit({
    required String friendUserId,
    required String outfitId,
    required String currentUserId,
  }) {
    _logAccess(
      friendUserId,
      'liked_outfit_$outfitId',
    );
  }

  /// Kombinini arkadaşa öner
  void suggestOutfitToFriend({
    required String toUserId,
    required String outfitId,
    required String fromUserId,
    String? message,
  }) {
    _logAccess(
      toUserId,
      'received_outfit_suggestion_$outfitId',
    );
  }

  /// Erişim loğu getir
  List<WardrobeAccessLog> getAccessLogs(String userId) {
    return _accessLogs
        .where((log) => log.friendWardrobeId == userId)
        .toList();
  }

  /// Son erişim loğu getir
  DateTime? getLastAccessTime(String userId) {
    final logs = getAccessLogs(userId);
    if (logs.isEmpty) return null;
    return logs.last.accessedDate;
  }

  /// Belirtilen tarihten sonraki erişimleri getir
  List<WardrobeAccessLog> getAccessLogsSince(
    String userId,
    DateTime since,
  ) {
    return _accessLogs
        .where((log) =>
            log.friendWardrobeId == userId && log.accessedDate.isAfter(since))
        .toList();
  }

  /// Arkadaş dolapı istatistikleri
  Map<String, dynamic> getWardrobeStats(String userId) {
    return {
      'userId': userId,
      'totalAccesses': getAccessLogs(userId).length,
      'lastAccessed': getLastAccessTime(userId),
      'isPublic': _friendWardrobes[userId]?.isPublic ?? false,
      'allowedUsers': _accessPermissions.entries
          .where((e) => e.value && e.key == userId)
          .length,
    };
  }

  /// İç yardımcı: Erişim loğu ekle
  void _logAccess(String wardrobeId, String action) {
    _accessLogs.add(
      WardrobeAccessLog(
        friendWardrobeId: wardrobeId,
        accessedByUserId: 'current_user', // Future: auth servisten gelecek
        accessedDate: DateTime.now(),
        action: action,
      ),
    );
  }

  /// Dolapları arama (username veya bio ile)
  List<FriendWardrobe> searchWardrobes(String query) {
    final lowerQuery = query.toLowerCase();

    return _friendWardrobes.values
        .where((wardrobe) =>
            wardrobe.username.toLowerCase().contains(lowerQuery) ||
            (wardrobe.bio?.toLowerCase().contains(lowerQuery) ?? false))
        .toList();
  }

  /// En çok ziyaret edilen dolaplar
  List<FriendWardrobe> getMostVisitedWardrobes({int limit = 5}) {
    final stats = <String, int>{};

    for (var log in _accessLogs) {
      stats[log.friendWardrobeId] =
          (stats[log.friendWardrobeId] ?? 0) + 1;
    }

    final sortedUserIds = stats.entries
        .toList()
        ..sort((a, b) => b.value.compareTo(a.value));

    return sortedUserIds
        .take(limit)
        .map((e) => _friendWardrobes[e.key])
        .whereType<FriendWardrobe>()
        .toList();
  }
}
