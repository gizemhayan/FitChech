import 'package:fitcheck/domain/entities/friend_wardrobe.dart';

class FriendWardrobeModel {
  final String userId;
  final String username;
  final String? profileImageUrl;
  final DateTime addedDate;
  final bool isPublic;
  final String? bio;

  FriendWardrobeModel({
    required this.userId,
    required this.username,
    this.profileImageUrl,
    required this.addedDate,
    this.isPublic = true,
    this.bio,
  });

  factory FriendWardrobeModel.fromJson(Map<String, dynamic> json) {
    // TODO: Implement JSON deserialization after build_runner generation
    throw UnimplementedError();
  }

  Map<String, dynamic> toJson() {
    // TODO: Implement JSON serialization after build_runner generation
    throw UnimplementedError();
  }

  factory FriendWardrobeModel.fromEntity(FriendWardrobe entity) {
    return FriendWardrobeModel(
      userId: entity.userId,
      username: entity.username,
      profileImageUrl: entity.profileImageUrl,
      addedDate: entity.addedDate,
      isPublic: entity.isPublic,
      bio: entity.bio,
    );
  }

  FriendWardrobe toEntity() {
    return FriendWardrobe(
      userId: userId,
      username: username,
      profileImageUrl: profileImageUrl,
      addedDate: addedDate,
      isPublic: isPublic,
      bio: bio,
    );
  }
}

class WardrobeAccessLogModel {
  final String friendWardrobeId;
  final String accessedByUserId;
  final DateTime accessedDate;
  final String? action;

  WardrobeAccessLogModel({
    required this.friendWardrobeId,
    required this.accessedByUserId,
    required this.accessedDate,
    this.action,
  });

  factory WardrobeAccessLogModel.fromJson(Map<String, dynamic> json) {
    // TODO: Implement JSON deserialization after build_runner generation
    throw UnimplementedError();
  }

  Map<String, dynamic> toJson() {
    // TODO: Implement JSON serialization after build_runner generation
    throw UnimplementedError();
  }
}
