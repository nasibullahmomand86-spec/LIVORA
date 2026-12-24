
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  static const Color purple = Color(0xFF9B8CFF);

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Scaffold(
        backgroundColor: Color(0xFF080B18),
        body: Center(
          child: Text(
            'Please sign in.',
            style: TextStyle(color: Colors.white),
          ),
        ),
      );
    }

    final firestore = FirebaseFirestore.instance;

    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: firestore.collection('users').doc(user.uid).snapshots(),
      builder: (context, profileSnapshot) {
        if (profileSnapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            backgroundColor: Color(0xFF080B18),
            body: Center(
              child: CircularProgressIndicator(color: purple),
            ),
          );
        }

        if (!profileSnapshot.hasData || !profileSnapshot.data!.exists) {
          return const Scaffold(
            backgroundColor: Color(0xFF080B18),
            body: Center(
              child: Text(
                'Profile not found.',
                style: TextStyle(color: Colors.white),
              ),
            ),
          );
        }

        final data = profileSnapshot.data!.data() ?? {};

        final fullName = data['fullName'] ?? 'LIVORA User';
        final username = data['username'] ?? '';
        final bio = data['bio'] ?? '';
        final profileImage = data['profileImage'] ?? '';
        final postsCount = data['postsCount'] ?? 0;
        final isVerified = data['isVerified'] == true;

        return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: firestore
              .collection('follows')
              .where('followingId', isEqualTo: user.uid)
              .where('status', isEqualTo: 'accepted')
              .snapshots(),
          builder: (context, followersSnapshot) {
            return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: firestore
                  .collection('follows')
                  .where('followerId', isEqualTo: user.uid)
                  .where('status', isEqualTo: 'accepted')
                  .snapshots(),
              builder: (context, followingSnapshot) {
                final followersCount =
                    followersSnapshot.data?.docs.length ?? 0;
                final followingCount =
                    followingSnapshot.data?.docs.length ?? 0;

                return Scaffold(
                  backgroundColor: const Color(0xFF080B18),
                  body: Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Color(0xFF111A35),
                          Color(0xFF080B18),
                          Color(0xFF24113A),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: SafeArea(
                      child: ListView(
                        padding: const EdgeInsets.all(20),
                        children: [
                          Row(
                            mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'My Profile',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 25,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              IconButton(
                                onPressed: () {},
                                icon: const Icon(
                                  Icons.settings_outlined,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 30),
                          Center(
                            child: CircleAvatar(
                              radius: 53,
                              backgroundColor: purple,
                              child: CircleAvatar(
                                radius: 49,
                                backgroundColor:
                                    const Color(0xFF292747),
                                backgroundImage:
                                    profileImage.toString().isNotEmpty
                                        ? NetworkImage(
                                            profileImage.toString(),
                                          )
                                        : null,
                                child: profileImage.toString().isEmpty
                                    ? const Icon(
                                        Icons.person,
                                        size: 55,
                                        color: Colors.white,
                                      )
                                    : null,
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Center(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Flexible(
                                  child: Text(
                                    fullName.toString(),
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 23,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                if (isVerified) ...[
                                  const SizedBox(width: 6),
                                  const Icon(
                                    Icons.verified,
                                    color: purple,
                                    size: 20,
                                  ),
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(height: 6),
                          Center(
                            child: Text(
                              '@$username',
                              style: const TextStyle(
                                color: Colors.white54,
                                fontSize: 14,
                              ),
                            ),
                          ),
                          const SizedBox(height: 15),
                          Center(
                            child: Text(
                              bio.toString().isEmpty
                                  ? 'Welcome to my world ✨'
                                  : bio.toString(),
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 14,
                              ),
                            ),
                          ),
                          const SizedBox(height: 25),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              vertical: 20,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.08),
                              borderRadius: BorderRadius.circular(22),
                              border: Border.all(color: Colors.white12),
                            ),
                            child: Row(
                              mainAxisAlignment:
                                  MainAxisAlignment.spaceEvenly,
                              children: [
                                _StatItem(
                                  'Posts',
                                  postsCount.toString(),
                                ),
                                _StatItem(
                                  'Followers',
                                  followersSnapshot.hasError
                                      ? '—'
                                      : followersCount.toString(),
                                ),
                                _StatItem(
                                  'Following',
                                  followingSnapshot.hasError
                                      ? '—'
                                      : followingCount.toString(),
                                ),
                              ],
                            ),
                          ),
                          if (followersSnapshot.hasError ||
                              followingSnapshot.hasError) ...[
                            const SizedBox(height: 8),
                            const Text(
                              'Could not load connection counts.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.orangeAccent,
                                fontSize: 12,
                              ),
                            ),
                          ],
                          const SizedBox(height: 20),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: () {
                                _editProfile(
                                  context,
                                  data,
                                  user.uid,
                                );
                              },
                              icon: const Icon(Icons.edit),
                              label: const Text('Edit Profile'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: purple,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.all(14),
                              ),
                            ),
                          ),
                          const SizedBox(height: 30),
                          const Text(
                            'My Posts',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 21,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 18),
                          Container(
                            height: 180,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.06),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: Colors.white12),
                            ),
                            child: const Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.photo_library_outlined,
                                  color: purple,
                                  size: 45,
                                ),
                                SizedBox(height: 12),
                                Text(
                                  'No posts yet',
                                  style: TextStyle(
                                    color: Colors.white70,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  Future<void> _editProfile(
    BuildContext context,
    Map<String, dynamic> data,
    String userId,
  ) async {
    final nameController = TextEditingController(
      text: data['fullName']?.toString() ?? '',
    );
    final bioController = TextEditingController(
      text: data['bio']?.toString() ?? '',
    );
    final countryController = TextEditingController(
      text: data['country']?.toString() ?? 'Afghanistan',
    );
    final languageController = TextEditingController(
      text: data['language']?.toString() ?? 'fa',
    );

    bool isPrivate = data['isPrivate'] == true;

    try {
      final result = await showDialog<Map<String, dynamic>>(
        context: context,
        builder: (dialogContext) {
          return StatefulBuilder(
            builder: (context, setDialogState) {
              return AlertDialog(
                backgroundColor: const Color(0xFF171B32),
                title: const Text(
                  'Edit Profile',
                  style: TextStyle(color: Colors.white),
                ),
                content: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _editField(nameController, 'Full Name'),
                      const SizedBox(height: 12),
                      _editField(
                        bioController,
                        'Bio',
                        maxLines: 3,
                      ),
                      const SizedBox(height: 12),
                      _editField(countryController, 'Country'),
                      const SizedBox(height: 12),
                      _editField(
                        languageController,
                        'Language Code',
                      ),
                      const SizedBox(height: 12),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text(
                          'Private Account',
                          style: TextStyle(color: Colors.white),
                        ),
                        value: isPrivate,
                        activeColor: purple,
                        onChanged: (value) {
                          setDialogState(() {
                            isPrivate = value;
                          });
                        },
                      ),
                    ],
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: () =>
                        Navigator.pop(dialogContext),
                    child: const Text('Cancel'),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      if (nameController.text.trim().isEmpty) {
                        ScaffoldMessenger.of(dialogContext)
                            .showSnackBar(
                          const SnackBar(
                            content: Text('Name cannot be empty.'),
                          ),
                        );
                        return;
                      }

                      Navigator.pop(dialogContext, {
                        'fullName': nameController.text.trim(),
                        'bio': bioController.text.trim(),
                        'country': countryController.text.trim(),
                        'language': languageController.text.trim(),
                        'isPrivate': isPrivate,
                      });
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: purple,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Save'),
                  ),
                ],
              );
            },
          );
        },
      );

      if (result == null) return;

      await FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .update(result);

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profile updated successfully.'),
        ),
      );
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not update profile: $e'),
        ),
      );
    } finally {
      nameController.dispose();
      bioController.dispose();
      countryController.dispose();
      languageController.dispose();
    }
  }

  Widget _editField(
    TextEditingController controller,
    String label, {
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white60),
        enabledBorder: const OutlineInputBorder(
          borderSide: BorderSide(color: Colors.white24),
        ),
        focusedBorder: const OutlineInputBorder(
          borderSide: BorderSide(color: purple),
        ),
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String title;
  final String count;

  const _StatItem(this.title, this.count);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          count,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          title,
          style: const TextStyle(
            color: Colors.white60,
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}
