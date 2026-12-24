
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class FollowersScreen extends StatefulWidget {
  const FollowersScreen({super.key});

  @override
  State<FollowersScreen> createState() => _FollowersScreenState();
}

class _FollowersScreenState extends State<FollowersScreen>
    with SingleTickerProviderStateMixin {
  static const Color purple = Color(0xFFB58AFF);
  static const Color background = Color(0xFF090916);
  static const Color cardColor = Color(0xFF17172D);

  late TabController tabController;

  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  String get currentUserId =>
      FirebaseAuth.instance.currentUser?.uid ?? '';

  @override
  void initState() {
    super.initState();
    tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    tabController.dispose();
    super.dispose();
  }

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> followUser(String targetId) async {
    if (currentUserId.isEmpty || targetId == currentUserId) return;

    try {
      final target = await firestore
          .collection('users')
          .doc(targetId)
          .get();

      if (!target.exists) {
        showMessage('This account no longer exists.');
        return;
      }

      final isPrivate = target.data()?['isPrivate'] == true;

      final followId = '${currentUserId}_$targetId';

      await firestore.collection('follows').doc(followId).set({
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

      showMessage(
        isPrivate ? 'Follow request sent.' : 'You are now following this user.',
      );
    } catch (e) {
      showMessage('Could not follow this user. Try again.');
    }
  }

  Future<void> acceptRequest(String followId) async {
    try {
      await firestore.collection('follows').doc(followId).update({
        'status': 'accepted',
        'acceptedAt': FieldValue.serverTimestamp(),
      });

      showMessage('Follow request accepted.');
    } catch (e) {
      showMessage('Could not accept this request.');
    }
  }

  Future<void> deleteFollow(String followId, String message) async {
    try {
      await firestore.collection('follows').doc(followId).delete();
      showMessage(message);
    } catch (e) {
      showMessage('Could not complete this action.');
    }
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
          'Connections',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        bottom: TabBar(
          controller: tabController,
          indicatorColor: purple,
          labelColor: purple,
          unselectedLabelColor: Colors.white54,
          tabs: const [
            Tab(text: 'Followers'),
            Tab(text: 'Following'),
            Tab(text: 'Requests'),
          ],
        ),
      ),
      body: TabBarView(
        controller: tabController,
        children: [
          _buildStreamTab(
            field: 'followingId',
            mode: 'followers',
          ),
          _buildStreamTab(
            field: 'followerId',
            mode: 'following',
          ),
          _buildStreamTab(
            field: 'followingId',
            mode: 'requests',
          ),
        ],
      ),
    );
  }

  Widget _buildStreamTab({
    required String field,
    required String mode,
  }) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: firestore
          .collection('follows')
          .where(field, isEqualTo: currentUserId)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'Could not load connections. Check your internet and Firebase rules.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white70),
              ),
            ),
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: purple),
          );
        }

        final allDocs = snapshot.data?.docs ?? [];

        final users = allDocs.where((doc) {
          final status = doc.data()['status'];
          if (mode == 'requests') return status == 'pending';
          return status == 'accepted';
        }).toList();

        if (users.isEmpty) {
          return _emptyState(mode);
        }

        return ListView.builder(
          padding: const EdgeInsets.all(14),
          itemCount: users.length,
          itemBuilder: (context, index) {
            return _connectionTile(users[index], mode);
          },
        );
      },
    );
  }

  Widget _emptyState(String mode) {
    final String message;

    if (mode == 'followers') {
      message = 'You do not have any followers yet.';
    } else if (mode == 'following') {
      message = 'You are not following anyone yet.';
    } else {
      message = 'No follow requests right now.';
    }

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.people_outline,
            color: purple,
            size: 55,
          ),
          const SizedBox(height: 14),
          Text(
            message,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _connectionTile(
    QueryDocumentSnapshot<Map<String, dynamic>> followDoc,
    String mode,
  ) {
    final follow = followDoc.data();

    final personId = mode == 'following'
        ? follow['followingId']?.toString() ?? ''
        : follow['followerId']?.toString() ?? '';

    return FutureBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      future: firestore.collection('users').doc(personId).get(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            height: 82,
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(17),
            ),
            child: const Center(
              child: LinearProgressIndicator(color: purple),
            ),
          );
        }

        if (!snapshot.hasData || !snapshot.data!.exists) {
          return const SizedBox.shrink();
        }

        final user = snapshot.data!.data() ?? {};

        final name = user['fullName']?.toString() ?? 'LIVORA User';
        final username = user['username']?.toString() ?? '';
        final image = user['profileImage']?.toString() ?? '';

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
                child: ClipOval(
                  child: image.isEmpty
                      ? const Icon(
                          Icons.person,
                          color: Colors.white,
                          size: 27,
                        )
                      : Image.network(
                          image,
                          width: 50,
                          height: 50,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return const Icon(
                              Icons.person,
                              color: Colors.white,
                              size: 27,
                            );
                          },
                        ),
                ),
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
              _actionButtons(
                followDoc: followDoc,
                mode: mode,
                personId: personId,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _actionButtons({
    required QueryDocumentSnapshot<Map<String, dynamic>> followDoc,
    required String mode,
    required String personId,
  }) {
    if (mode == 'requests') {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 88,
            height: 34,
            child: ElevatedButton(
              onPressed: () => acceptRequest(followDoc.id),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF7952D6),
                foregroundColor: Colors.white,
                padding: EdgeInsets.zero,
              ),
              child: const Text('Accept', style: TextStyle(fontSize: 12)),
            ),
          ),
          const SizedBox(height: 5),
          SizedBox(
            width: 88,
            height: 32,
            child: OutlinedButton(
              onPressed: () => deleteFollow(
                followDoc.id,
                'Request deleted.',
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                padding: EdgeInsets.zero,
                side: const BorderSide(color: Colors.white24),
              ),
              child: const Text('Delete', style: TextStyle(fontSize: 12)),
            ),
          ),
        ],
      );
    }

    if (mode == 'following') {
      return SizedBox(
        width: 92,
        height: 36,
        child: OutlinedButton(
          onPressed: () => deleteFollow(
            followDoc.id,
            'You unfollowed this user.',
          ),
          style: OutlinedButton.styleFrom(
            foregroundColor: Colors.white,
            padding: EdgeInsets.zero,
            side: const BorderSide(color: purple),
          ),
          child: const Text(
            'Following',
            style: TextStyle(fontSize: 11),
          ),
        ),
      );
    }

    return SizedBox(
      width: 92,
      height: 36,
      child: ElevatedButton(
        onPressed: () => followUser(personId),
        style: ElevatedButton.styleFrom(
          backgroundColor: purple,
          foregroundColor: Colors.white,
          padding: EdgeInsets.zero,
        ),
        child: const Text(
          'Follow back',
          style: TextStyle(fontSize: 11),
        ),
      ),
    );
  }
}
