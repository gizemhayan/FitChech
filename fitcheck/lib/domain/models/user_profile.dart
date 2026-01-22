class UserProfile {
  final int? id;
  final String name;
  final int level;
  final int currentXP;
  final int maxXP;
  final int totalOutfits;
  final int favoriteCount;
  final int streakDays;
  final DateTime createdAt;
  final DateTime updatedAt;

  UserProfile({
    this.id,
    required this.name,
    required this.level,
    required this.currentXP,
    required this.maxXP,
    required this.totalOutfits,
    required this.favoriteCount,
    required this.streakDays,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'level': level,
        'current_xp': currentXP,
        'max_xp': maxXP,
        'total_outfits': totalOutfits,
        'favorite_count': favoriteCount,
        'streak_days': streakDays,
        'created_at': createdAt.toIso8601String(),
        'updated_at': updatedAt.toIso8601String(),
      };

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
        id: json['id'] as int?,
        name: json['name'] as String,
        level: json['level'] as int,
        currentXP: json['current_xp'] as int,
        maxXP: json['max_xp'] as int,
        totalOutfits: json['total_outfits'] as int,
        favoriteCount: json['favorite_count'] as int,
        streakDays: json['streak_days'] as int,
        createdAt: DateTime.parse(json['created_at'] as String),
        updatedAt: DateTime.parse(json['updated_at'] as String),
      );

  UserProfile copyWith({
    int? id,
    String? name,
    int? level,
    int? currentXP,
    int? maxXP,
    int? totalOutfits,
    int? favoriteCount,
    int? streakDays,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      level: level ?? this.level,
      currentXP: currentXP ?? this.currentXP,
      maxXP: maxXP ?? this.maxXP,
      totalOutfits: totalOutfits ?? this.totalOutfits,
      favoriteCount: favoriteCount ?? this.favoriteCount,
      streakDays: streakDays ?? this.streakDays,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  // XP ekle ve level up kontrolü yap
  UserProfile addXP(int xp) {
    int newXP = currentXP + xp;
    int newLevel = level;
    int newMaxXP = maxXP;

    // Level up kontrolü
    while (newXP >= newMaxXP) {
      newXP -= newMaxXP;
      newLevel++;
      newMaxXP = _calculateMaxXP(newLevel);
    }

    return copyWith(
      currentXP: newXP,
      level: newLevel,
      maxXP: newMaxXP,
      updatedAt: DateTime.now(),
    );
  }

  // Her level için gereken XP hesapla (artan zorluk)
  int _calculateMaxXP(int level) {
    return (100 * level * 1.5).round();
  }

  double get progressPercentage => currentXP / maxXP;
}
