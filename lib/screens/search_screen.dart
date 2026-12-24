
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  static const Color purple = Color(0xFFB58AFF);
  static const Color background = Color(0xFF090916);
  static const Color cardColor = Color(0xFF19192F);

  final TextEditingController searchController =
      TextEditingController();

  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  String selectedCategory = 'All';

  Future<List<QueryDocumentSnapshot<Map<String, dynamic>>>>?
      searchFuture;

  final List<String> categories = [
    'All',
    'People',
    'Posts',
    'Videos',
    'Hashtags',
  ];

  String get currentUserId =>
      FirebaseAuth.instance.currentUser?.uid ?? '';

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  Future<List<QueryDocumentSnapshot<Map<String, dynamic>>>>
      searchUsers(String value) async {
    final query = value.trim();

    if (query.isEmpty) return [];

    final usernameQuery = query.toLowerCase();

    final results = await Future.wait([
      firestore
          .collection('users')
          .where(
            'username',
            isGreaterThanOrEqualTo: usernameQuery,
          )
          .where(
            'username',
            isLessThanOrEqualTo: '$usernameQuery\uf8ff',
          )
          .orderBy('username')
          .limit(20)
          .get(),

      firestore
          .collection('users')
          .where(
            'fullName',
            isGreaterThanOrEqualTo: query,
          )
          .where(
            'fullName',
            isLessThanOrEqualTo: '$query\uf8ff',
          )
          .orderBy('fullName')
          .limit(20)
          .get(),
    ]);

    final Map<String, QueryDocumentSnapshot<Map<String, dynamic>>>
        uniqueUsers = {};

    for (final result in results) {
      for (final document in result.docs) {
        if (document.id != currentUserId) {
          uniqueUsers[document.id] = document;
        }
      }
    }

    return uniqueUsers.values.toList();
  }

  Future<void> toggleFollow(
    String targetId,
    String status,
  ) async {
    if (currentUserId.isEmpty || targetId == currentUserId) {
      return;
    }

    final followId = '${currentUserId}_$targetId';
    final followRef = firestore.collection('follows').doc(followId);

    try {
      final existing = await followRef.get();

      if (existing.exists) {
        await followRef.delete();

        if (mounted) {
          showMessage('Follow removed.');
          setState(() {});
        }
        return;
      }

      final target = await firestore
          .collection('users')
          .doc(targetId)
          .get();

      if (!target.exists) {
        showMessage('This user no longer exists.');
        return;
      }

      final isPrivate = target.data()?['isPrivate'] == true;

      await followRef.set({
        'followId': followId,
        'followerId': currentUserId,
        'followingId': targetId,
        'status': isPrivate ? 'pending' : 'accepted',
        'isMutual': false,
        'isCloseFriend': false,
        'isFavorite': false,
        'isNotified': false,
        'isRestricted': false,
        'createdAt': FieldValue.serverTimestamp(),
        'acceptedAt':
            isPrivate ? null : FieldValue.serverTimestamp(),
      });

      if (mounted) {
        showMessage(
          isPrivate ? 'Follow request sent.' : 'You are now following this user.',
        );
        setState(() {});
      }
    } catch (e) {
      showMessage('Action failed. Please try again.');
    }
  }

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (currentUserId.isEmpty) {
      return const Scaffold(
        backgroundColor: background,
        body: Center(
          child: Text(
            'Please sign in first.',
            style: TextStyle(color: Colors.white),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: const Color(0xFF111126),
        elevation: 0,
        title: const Text(
          'Discover LIVORA',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: searchController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Search people by name or username...',
                hintStyle: const TextStyle(
                  color: Colors.white38,
                  fontSize: 13,
                ),
                prefixIcon: const Icon(
                  Icons.search,
                  color: purple,
                ),
                suffixIcon: IconButton(
                  icon: const Icon(
                    Icons.close,
                    color: Colors.white54,
                  ),
                  onPressed: () {
                    searchController.clear();
                    setState(() {
                      searchFuture = null;
                    });
                  },
                ),
                filled: true,
                fillColor: cardColor,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide: BorderSide.none,
                ),
              ),
              onChanged: (value) {
                setState(() {
                  searchFuture = value.trim().isEmpty
                      ? null
                      : searchUsers(value);
                });
              },
            ),
          ),

          SizedBox(
            height: 45,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: categories.map((category) {
                final active = selectedCategory == category;

                return GestureDetector(
                  onTap: () {
                    setState(() {
                      selectedCategory = category;
                    });
                  },
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 5),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 11,
                    ),
                    decoration: BoxDecoration(
                      color: active
                          ? const Color(0xFF7952D6)
                          : cardColor,
                      borderRadius: BorderRadius.circular(25),
                    ),
                    child: Text(
                      category,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),

          Expanded(
            child: selectedCategory == 'Posts' ||
                    selectedCategory == 'Videos' ||
                    selectedCategory == 'Hashtags'
                ? _comingSoon()
                : searchFuture != null
                    ? _searchResults()
                    : _suggestedPeople(),
          ),
        ],
      ),
    );
  }

  Widget _searchResults() {
    return FutureBuilder<
        List<QueryDocumentSnapshot<Map<String, dynamic>>>>(
      future: searchFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: purple),
          );
        }

        if (snapshot.hasError) {
          return _messageState(
            'Search could not be completed. Please try again.',
            Icons.error_outline,
          );
        }

        final users = snapshot.data ?? [];

        if (users.isEmpty) {
          return _messageState(
            'No users found.',
            Icons.person_search,
          );
        }

        return ListView(
          padding: const EdgeInsets.all(14),
          children: [
            const Padding(
              padding: EdgeInsets.only(bottom: 12),
              child: Text(
                'Search Results',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            ...users.map((user) => _userTile(user)),
          ],
        );
      },
    );
  }

  Widget _suggestedPeople() {
    return StreamBuilder<
        QuerySnapshot<Map<String, dynamic>>>(
      stream: firestore
          .collection('users')
          .orderBy('createdAt', descending: true)
          .limit(20)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return _messageState(
            'Could not load suggested users.',
            Icons.error_outline,
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: purple),
          );
        }

        final users = snapshot.data?.docs
                .where((user) => user.id != currentUserId)
                .toList() ??
            [];

        if (users.isEmpty) {
          return _messageState(
            'No users available yet.',
            Icons.people_outline,
          );
        }

        return ListView(
          padding: const EdgeInsets.all(14),
          children: [
            const Padding(
              padding: EdgeInsets.only(bottom: 12),
              child: Text(
                'Suggested People',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            ...users.map((user) => _userTile(user)),
          ],
        );
      },
    );
  }

  Widget _userTile(
    QueryDocumentSnapshot<Map<String, dynamic>> userDoc,
  ) {
    final user = userDoc.data();

    final name = user['fullName']?.toString() ?? 'LIVORA User';
    final username = user['username']?.toString() ?? '';
    final image = user['profileImage']?.toString() ?? '';

    final followId = '${currentUserId}_${userDoc.id}';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: Colors.white10),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 25,
            backgroundColor: const Color(0xFF8055D8),
            backgroundImage:
                image.isNotEmpty ? NetworkImage(image) : null,
            child: image.isEmpty
                ? const Icon(
                    Icons.person,
                    color: Colors.white,
                  )
                : null,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '@$username',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white54),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          FutureBuilder<DocumentSnapshot<Map<String, dynamic>>>(
            future: firestore
                .collection('follows')
                .doc(followId)
                .get(),
            builder: (context, snapshot) {
              final exists = snapshot.data?.exists == true;
              final status = snapshot.data?.data()?['status'];

              String label = 'Follow';

              if (exists && status == 'accepted') {
                label = 'Following';
              } else if (exists && status == 'pending') {
                label = 'Requested';
              }

              return SizedBox(
                width: 95,
                height: 36,
                child: OutlinedButton(
                  onPressed: snapshot.connectionState ==
                          ConnectionState.waiting
                      ? null
                      : () => toggleFollow(
                            userDoc.id,
                            status?.toString() ?? '',
                          ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: const BorderSide(color: purple),
                    padding: EdgeInsets.zero,
                  ),
                  child: Text(
                    label,
                    style: const TextStyle(fontSize: 11),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _comingSoon() {
    return _messageState(
      '$selectedCategory search is coming soon.',
      Icons.auto_awesome,
    );
  }

  Widget _messageState(String message, IconData icon) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: purple, size: 55),
            const SizedBox(height: 14),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
