import 'package:equatable/equatable.dart';

class FriendWardrobe extends Equatable {
  final String userId;
  final String username;
  final String? profileImageUrl;
  final DateTime addedDate;
  final bool isPublic;
  final String? bio;

  const FriendWardrobe({
    required this.userId,
    required this.username,
    this.profileImageUrl,
    required this.addedDate,
    this.isPublic = true,
    this.bio,
  });

  @override
  List<Object?> get props => [
        userId,
        username,
        profileImageUrl,
        addedDate,
        isPublic,
        bio,
      ];

  FriendWardrobe copyWith({
    String? userId,
    String? username,
    String? profileImageUrl,
    DateTime? addedDate,
    bool? isPublic,
    String? bio,
  }) {
    return FriendWardrobe(
      userId: userId ?? this.userId,
      username: username ?? this.username,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      addedDate: addedDate ?? this.addedDate,
      isPublic: isPublic ?? this.isPublic,
      bio: bio ?? this.bio,
    );
  }
}

class WardrobeAccessLog extends Equatable {
  final String friendWardrobeId;
  final String accessedByUserId;
  final DateTime accessedDate;
  final String? action; // 'view', 'tried_outfit', etc.

  const WardrobeAccessLog({
    required this.friendWardrobeId,
    required this.accessedByUserId,
    required this.accessedDate,
    this.action,
  });

  @override
  List<Object?> get props =>
      [friendWardrobeId, accessedByUserId, accessedDate, action];
}
