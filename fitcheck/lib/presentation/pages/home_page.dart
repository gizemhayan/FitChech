import 'package:fitcheck/data/services/laundry_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fitcheck/domain/entities/outfit.dart';
import 'package:fitcheck/domain/entities/clothing_item.dart';
import 'package:fitcheck/domain/entities/friend_wardrobe.dart';
import 'package:fitcheck/domain/models/outfit_category_data.dart';
import 'package:fitcheck/data/services/fitcheck_service_locator.dart';
import 'package:fitcheck/data/services/auth_service.dart';
import 'package:fitcheck/presentation/providers/clothing_provider.dart';
import 'package:fitcheck/presentation/widgets/staggered_category_grid.dart';
import 'package:fitcheck/presentation/widgets/laundry_counter_widget.dart';
import 'package:fitcheck/presentation/widgets/social_wardrobe_section.dart';
import 'package:fitcheck/presentation/widgets/laundry_basket_view.dart';
import 'package:fitcheck/presentation/widgets/outfit_of_the_day_card.dart';
import 'package:fitcheck/presentation/widgets/notification_card_widget.dart';
import 'package:fitcheck/presentation/widgets/user_stats_widget.dart';
import 'package:fitcheck/presentation/pages/category_detail_page.dart';
import 'package:fitcheck/presentation/pages/login_page.dart';
import 'package:fitcheck/presentation/pages/all_friends_page.dart';
import 'package:fitcheck/presentation/pages/profile_page.dart';
import 'package:fitcheck/presentation/pages/laundry_detail_page.dart';
import 'package:fitcheck/presentation/widgets/modern_friend_wardrobes_widget.dart';
import 'package:fitcheck/presentation/widgets/mood_selector_widget.dart';
import 'package:fitcheck/presentation/widgets/compact_level_widget.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  static const String routeName = '/';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final clothingState = ref.watch(clothingProvider);

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFFFF5E6),
            Color(0xFFE8F5FF),
          ],
        ),
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),

              // Mood Selector
              MoodSelectorWidget(
                onMoodSelected: (occasion) {
                  ref.read(clothingProvider.notifier).suggestOutfitForOccasion(
                    _clothingOccasionToOutfitOccasion(occasion),
                  );
                },
              ),

              const SizedBox(height: 16),

              // Bugünün Kombini
              FutureBuilder<List<ClothingItem>>(
                  future: ref.read(clothingProvider.notifier).getTodayOutfit(),
                  builder: (context, snapshot) {
                    if (snapshot.hasData && snapshot.data!.isNotEmpty) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '✨ Bugünün Kombini',
                              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.5,
                                  ),
                            ),
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(20),
                                gradient: LinearGradient(
                                  colors: [
                                    const Color(0xFFE53935).withValues(alpha: 0.1),
                                    const Color(0xFFFF6F61).withValues(alpha: 0.1),
                                  ],
                                ),
                                border: Border.all(
                                  color: const Color(0xFFE53935).withValues(alpha: 0.3),
                                  width: 2,
                                ),
                              ),
                              child: Wrap(
                                spacing: 12,
                                runSpacing: 12,
                                children: snapshot.data!.map((item) {
                                  return Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(12),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withValues(alpha: 0.1),
                                          blurRadius: 4,
                                          offset: const Offset(0, 2),
                                        ),
                                      ],
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(Icons.checkroom, size: 20, color: Color(0xFFE53935)),
                                        const SizedBox(width: 8),
                                        Text(
                                          item.name,
                                          style: const TextStyle(fontWeight: FontWeight.w600),
                                        ),
                                      ],
                                    ),
                                  );
                                }).toList(),
                              ),
                            ),
                          ],
                        ),
                      );
                    }
                    return const SizedBox.shrink();
                },
              ),
              const SizedBox(height: 32),

              // Kategori başlığı
              Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Text(
                    'Hangi tarzdasınız?',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.5,
                        ),
                ),
              ),
              const SizedBox(height: 16),

              // Staggered Kategori Grid
              SizedBox(
                  width: double.infinity,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: StaggeredCategoryGrid(
                      categories: _getCategories(),
                      onCategoryTap: (category) =>
                          _handleCategoryTap(context, ref, category),
                      isLoading: clothingState.isLoading,
                  ),
                ),
              ),

              const SizedBox(height: 32),

              // Çamaşır Sepeti - Tam Genişlik
              Container(
                  width: MediaQuery.of(context).size.width,
                  child: GestureDetector(
                    onTap: clothingState.laundryCount > 0
                        ? () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const LaundryDetailPage(),
                              ),
                            );
                          }
                        : null,
                    child: Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE53935),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFE53935).withValues(alpha: 0.3),
                            blurRadius: 15,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                    child: Column(
                      children: [
                        // Sepet Görseli
                        Image.asset(
                          clothingState.laundryCount > 0
                              ? 'assets/images/basket_full.png'
                              : 'assets/images/basket_empty.png',
                          height: 120,
                          fit: BoxFit.contain,
                        ),
                        const SizedBox(height: 16),
                        // Başlık
                        Text(
                          'Çamaşır Sepeti',
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 8),
                        // Alt yazı
                        Text(
                          clothingState.laundryCount > 0
                              ? '${clothingState.laundryCount} kirli kıyafet'
                              : 'Çamaşırda kıyafet yok',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.white.withValues(alpha: 0.9),
                          ),
                        ),
                        ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 32),

              // Sosyal Wardrobe Bölümü
              ModernFriendWardrobesWidget(
                  friendWardrobes: _getMockFriendWardrobes(),
                onViewAll: () => _viewAllFriends(context),
              ),

              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  /// Hoş geldiniz bölümü
  Widget _buildWelcomeSection(ClothingState state) {
    final hour = DateTime.now().hour;
    final greeting = hour < 12
        ? 'Günaydın! ☀️'
        : hour < 17
            ? 'İyi öğlenler! 🌤️'
            : 'İyi akşamlar! 🌙';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            greeting,
            style: const TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Dolapında ${state.getTotalClothingCount()} kıyafet',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey[600],
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.blue.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: Colors.blue.withValues(alpha: 0.3),
                  ),
                ),
                child: Text(
                  '${state.getFavorites().length} ♥',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Colors.blue,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Kategori verisi
  List<OutfitCategoryData> _getCategories() {
    return [
      OutfitCategoryData(
        occasion: OutfitOccasion.casual,
        title: 'Rahat Tarz',
        emoji: '👕',
        color: Colors.blue,
      ),
      OutfitCategoryData(
        occasion: OutfitOccasion.work,
        title: 'İş Kıyafeti',
        emoji: '💼',
        color: Colors.purple,
      ),
      OutfitCategoryData(
        occasion: OutfitOccasion.formal,
        title: 'Resmi',
        emoji: '🎩',
        color: Colors.indigo,
      ),
      OutfitCategoryData(
        occasion: OutfitOccasion.party,
        title: 'Parti',
        emoji: '🎉',
        color: Colors.red,
      ),
      OutfitCategoryData(
        occasion: OutfitOccasion.date,
        title: 'Randevu',
        emoji: '💝',
        color: Colors.pink,
      ),
      OutfitCategoryData(
        occasion: OutfitOccasion.nightOut,
        title: 'Gece Çıkışı',
        emoji: '🌃',
        color: Colors.deepPurple,
      ),
      OutfitCategoryData(
        occasion: OutfitOccasion.beach,
        title: 'Plaj',
        emoji: '🏖️',
        color: Colors.lightBlue,
      ),
      OutfitCategoryData(
        occasion: OutfitOccasion.home,
        title: 'Ev Kıyafeti',
        emoji: '🏠',
        color: Colors.cyan,
      ),
      OutfitCategoryData(
        occasion: OutfitOccasion.sleep,
        title: 'Uyku Kıyafeti',
        emoji: '🛌',
        color: Colors.blueGrey,
      ),
      OutfitCategoryData(
        occasion: OutfitOccasion.sports,
        title: 'Spor',
        emoji: '⚽',
        color: Colors.teal,
      ),
      OutfitCategoryData(
        occasion: OutfitOccasion.outdoor,
        title: 'Dış Mekan',
        emoji: '🏕️',
        color: Colors.green,
      ),
    ];
  }

  /// Mock arkadaş dolapları
  List<FriendWardrobe> _getMockFriendWardrobes() {
    return [
      FriendWardrobe(
        userId: 'user1',
        username: 'Ayşe Yılmaz',
        addedDate: DateTime.now().subtract(const Duration(days: 2)),
        isPublic: true,
        bio: 'Fashion lover 💕',
      ),
      FriendWardrobe(
        userId: 'user2',
        username: 'Mehmet Demir',
        addedDate: DateTime.now().subtract(const Duration(days: 5)),
        isPublic: true,
        bio: 'Urban style',
      ),
      FriendWardrobe(
        userId: 'user3',
        username: 'Zeynep Kaya',
        addedDate: DateTime.now().subtract(const Duration(days: 1)),
        isPublic: true,
        bio: 'Minimal aesthetic',
      ),
      FriendWardrobe(
        userId: 'user4',
        username: 'Can Öztürk',
        addedDate: DateTime.now().subtract(const Duration(hours: 3)),
        isPublic: true,
        bio: 'Personal style',
      ),
    ];
  }

  // Laundry service getter (widget içinde kullanılabilir olması için)
  LaundryService get _laundryService => FitCheckServiceLocator().laundry;

  /// Kategori kartına tıklandığında
  void _handleCategoryTap(
    BuildContext context,
    WidgetRef ref,
    OutfitCategoryData data,
  ) {
    final clothingState = ref.read(clothingProvider);
    
    // Bu kategoriye ait kıyafetleri filtrele
    final categoryItems = clothingState.wardrobe
        .where((item) => item.occasion == data.occasion)
        .toList();

    // Kategori detay sayfasına git
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CategoryDetailPage(
          categoryName: data.title,
          categoryEmoji: data.emoji,
          occasion: _outfitOccasionToClothingOccasion(data.occasion),
        ),
      ),
    );

    // Arka planda öneri yap
    ref
        .read(clothingProvider.notifier)
        .suggestOutfitForOccasion(data.occasion);
  }

  void _refreshOutfit(WidgetRef ref, BuildContext context) {
    // Rasgele kategori seç
    final categories = _getCategories();
    final randomCategory = categories[DateTime.now().millisecond % categories.length];
    _handleCategoryTap(context, ref, randomCategory);
  }

  void _saveOutfit(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('✓ Kombin kaydedildi!'),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _viewLaundryDetails(BuildContext context, ClothingState state) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const LaundryDetailPage()),
    );
  }

  void _viewFriendWardrobe(BuildContext context, FriendWardrobe friend) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${friend.username} dolapı açılıyor...'),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  void _viewAllFriends(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AllFriendsPage(
          friends: _getMockFriendWardrobes(),
        ),
      ),
    );
  }

  void _addClothing(BuildContext context) {
    Navigator.of(context).pushNamed('/add-clothing');
  }

  OutfitOccasion _clothingOccasionToOutfitOccasion(ClothingOccasion clothing) {
    return switch (clothing) {
      ClothingOccasion.casual => OutfitOccasion.casual,
      ClothingOccasion.formal => OutfitOccasion.formal,
      ClothingOccasion.sports => OutfitOccasion.sports,
      ClothingOccasion.party => OutfitOccasion.party,
      ClothingOccasion.date => OutfitOccasion.date,
      ClothingOccasion.work => OutfitOccasion.work,
      ClothingOccasion.outdoor => OutfitOccasion.outdoor,
      ClothingOccasion.sleep => OutfitOccasion.sleep,
      ClothingOccasion.home => OutfitOccasion.home,
      ClothingOccasion.beach => OutfitOccasion.beach,
      ClothingOccasion.nightOut => OutfitOccasion.nightOut,
      ClothingOccasion.other => OutfitOccasion.other,
    };
  }

  ClothingOccasion _outfitOccasionToClothingOccasion(OutfitOccasion outfit) {
    return switch (outfit) {
      OutfitOccasion.casual => ClothingOccasion.casual,
      OutfitOccasion.formal => ClothingOccasion.formal,
      OutfitOccasion.sports => ClothingOccasion.sports,
      OutfitOccasion.party => ClothingOccasion.party,
      OutfitOccasion.date => ClothingOccasion.date,
      OutfitOccasion.nightOut => ClothingOccasion.nightOut,
      OutfitOccasion.outdoor => ClothingOccasion.outdoor,
      OutfitOccasion.sleep => ClothingOccasion.sleep,
      OutfitOccasion.home => ClothingOccasion.home,
      OutfitOccasion.beach => ClothingOccasion.beach,
      OutfitOccasion.work => ClothingOccasion.work,
      OutfitOccasion.other => ClothingOccasion.other,
    };
  }
}
