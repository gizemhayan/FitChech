import 'package:flutter/material.dart';
import 'package:fitcheck/data/services/auth_service.dart';
import 'home_page.dart';
import 'profile_page.dart';
import 'all_friends_page.dart';
import 'notifications_page.dart';
import 'add_clothing_page.dart';
import '../widgets/modern_bottom_navbar.dart';

/// Ana navigasyon wrapper'ı - 5 sayfalı bottom navbar ile
class MainNavigationPage extends StatefulWidget {
  const MainNavigationPage({super.key});

  @override
  State<MainNavigationPage> createState() => _MainNavigationPageState();
}

class _MainNavigationPageState extends State<MainNavigationPage> {
  int _currentIndex = 0;

  // Tüm sayfalar
  final List<Widget> _pages = [
    const HomePage(),
    const ProfilePage(),
    const AddClothingPage(),
    const AllFriendsPage(),
    const NotificationsPage(),
  ];

  void _onNavItemTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _currentIndex == 0 ? AppBar(
        title: const Text(
          'FitCheck',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        automaticallyImplyLeading: false,
        actions: [
          // Kullanıcı Bitmoji Avatar (sadece home page'de)
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: FutureBuilder<Map<String, dynamic>?>(
              future: AuthService().getCurrentUser(),
              builder: (context, snapshot) {
                final name = snapshot.data?['name'] as String? ?? 'Gizem';
                final seed = name.replaceAll(' ', '').replaceAll('ı', 'i').replaceAll('ş', 's').replaceAll('ğ', 'g').replaceAll('ü', 'u').replaceAll('ö', 'o').replaceAll('ç', 'c');
                
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _currentIndex = 1; // Profile sayfasına geç
                    });
                  },
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFE53935).withValues(alpha: 0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: ClipOval(
                      child: Image.network(
                        'https://api.dicebear.com/7.x/avataaars/png?seed=$seed&size=80&backgroundColor=b6e3f4&topType=LongHairStraight&hairColor=Brown&clothingType=BlazerShirt',
                        width: 40,
                        height: 40,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [Colors.blue[300]!, Colors.purple[300]!],
                              ),
                            ),
                            child: const Icon(Icons.person, size: 24, color: Colors.white),
                          );
                        },
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ) : null,
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: ModernBottomNavBar(
        currentIndex: _currentIndex,
        onTap: _onNavItemTapped,
      ),
    );
  }
}
