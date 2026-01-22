import 'package:flutter/material.dart';
import 'package:fitcheck/domain/entities/friend_wardrobe.dart';

/// Tüm arkadaşların listelendiği sayfa - arama özelliği ile
class AllFriendsPage extends StatefulWidget {
  final List<FriendWardrobe> friends;

  const AllFriendsPage({
    super.key,
    this.friends = const [], // Default empty list
  });

  @override
  State<AllFriendsPage> createState() => _AllFriendsPageState();
}

class _AllFriendsPageState extends State<AllFriendsPage> {
  final TextEditingController _searchController = TextEditingController();
  List<FriendWardrobe> _filteredFriends = [];
  late List<FriendWardrobe> _allFriends;

  @override
  void initState() {
    super.initState();
    // Eğer friends parametresi boşsa mock data kullan
    _allFriends = widget.friends.isEmpty ? _generateMockFriends() : widget.friends;
    _filteredFriends = _allFriends;
    _searchController.addListener(_filterFriends);
  }

  List<FriendWardrobe> _generateMockFriends() {
    return [
      FriendWardrobe(
        userId: 'user1',
        username: 'Ayşe Yılmaz',
        profileImageUrl: null,
        addedDate: DateTime.now().subtract(const Duration(days: 2)),
      ),
      FriendWardrobe(
        userId: 'user2',
        username: 'Mehmet Demir',
        profileImageUrl: null,
        addedDate: DateTime.now().subtract(const Duration(days: 5)),
      ),
      FriendWardrobe(
        userId: 'user3',
        username: 'Zeynep Kaya',
        profileImageUrl: null,
        addedDate: DateTime.now().subtract(const Duration(days: 1)),
      ),
      FriendWardrobe(
        userId: 'user4',
        username: 'Can Öztürk',
        profileImageUrl: null,
        addedDate: DateTime.now().subtract(const Duration(hours: 3)),
      ),
    ];
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _filterFriends() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      if (query.isEmpty) {
        _filteredFriends = _allFriends;
      } else {
        _filteredFriends = _allFriends
            .where((friend) => friend.username.toLowerCase().contains(query))
            .toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Arkadaşlarım',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        elevation: 0,
        backgroundColor: Colors.transparent,
        automaticallyImplyLeading: false, // Navbar'dan geliyorsa back button olmamalı
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              const Color(0xFFFFF5E6).withValues(alpha: 0.6),
              const Color(0xFFE8F5FF).withValues(alpha: 0.6),
            ],
          ),
        ),
        child: Column(
          children: [
            // Arama çubuğu
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Arkadaş ara...',
                    prefixIcon: Icon(
                      Icons.search,
                      color: Colors.grey[600],
                    ),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                            },
                          )
                        : null,
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 16,
                    ),
                  ),
                ),
              ),
            ),

            // Arkadaş listesi
            Expanded(
              child: _filteredFriends.isEmpty
                  ? _buildEmptyState()
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: _filteredFriends.length,
                      itemBuilder: (context, index) {
                        final friend = _filteredFriends[index];
                        return _buildFriendCard(friend);
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.person_search,
            size: 80,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'Kullanıcı bulunamadı',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Farklı bir isim deneyin',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFriendCard(FriendWardrobe friend) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: ClipOval(
            child: Image.network(
              'https://api.dicebear.com/7.x/avataaars/png?seed=${friend.username}&size=60&backgroundColor=transparent&accessoriesType=Blank&topType=LongHairStraight,ShortHairShortFlat,ShortHairDreads01&facialHairType=Blank',
              width: 60,
              height: 60,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                // Hata durumunda harf göster
                return Center(
                  child: Text(
                    friend.username[0].toUpperCase(),
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF7ED957),
                    ),
                  ),
                );
              },
              loadingBuilder: (context, child, loadingProgress) {
                if (loadingProgress == null) return child;
                return const Center(
                  child: CircularProgressIndicator(strokeWidth: 2),
                );
              },
            ),
          ),
        ),
        title: Text(
          friend.username,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(
          'Wardrobe',
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey[600],
          ),
        ),
        trailing: Icon(
          Icons.arrow_forward_ios,
          size: 16,
          color: Colors.grey[400],
        ),
        onTap: () {
          // Arkadaş detay sayfasına git (gelecekte eklenecek)
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('${friend.username} profili yakında'),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          );
        },
      ),
    );
  }
}
