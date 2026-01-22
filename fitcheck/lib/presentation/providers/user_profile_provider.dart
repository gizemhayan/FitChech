import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fitcheck/domain/models/user_profile.dart';
import 'package:fitcheck/data/services/user_service.dart';

final userServiceProvider = Provider<UserService>((ref) => UserService());

final userProfileProvider = FutureProvider<UserProfile?>((ref) async {
  final userService = ref.watch(userServiceProvider);
  return await userService.getUserProfile();
});

// XP ekleme için notifier
class UserProfileNotifier extends StateNotifier<AsyncValue<UserProfile?>> {
  final UserService _userService;

  UserProfileNotifier(this._userService) : super(const AsyncValue.loading()) {
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _userService.getUserProfile());
  }

  Future<void> addXP(int xp, String reason) async {
    final updatedProfile = await _userService.addXP(xp, reason);
    if (updatedProfile != null) {
      state = AsyncValue.data(updatedProfile);
    }
  }

  Future<void> updateStreak() async {
    await _userService.updateStreak();
    await _loadProfile();
  }

  Future<void> updateOutfitCount(int count) async {
    await _userService.updateOutfitCount(count);
    await _loadProfile();
  }

  Future<void> updateFavoriteCount(int count) async {
    await _userService.updateFavoriteCount(count);
    await _loadProfile();
  }

  Future<void> refresh() async {
    await _loadProfile();
  }
}

final userProfileNotifierProvider = StateNotifierProvider<UserProfileNotifier, AsyncValue<UserProfile?>>((ref) {
  final userService = ref.watch(userServiceProvider);
  return UserProfileNotifier(userService);
});
