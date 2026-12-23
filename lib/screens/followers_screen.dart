
import 'package:flutter/material.dart';

class FollowersScreen extends StatefulWidget {
  const FollowersScreen({super.key});

  @override
  State<FollowersScreen> createState() => _FollowersScreenState();
}

class _FollowersScreenState extends State<FollowersScreen>
    with SingleTickerProviderStateMixin {
  late TabController tabController;

  final List<Map<String, dynamic>> followers = [
    {'name': 'Sarah Johnson', 'username': '@sarah', 'letter': 'S', 'following': true},
    {'name': 'Ahmed Khan', 'username': '@ahmed', 'letter': 'A', 'following': false},
    {'name': 'Sophia Miller', 'username': '@sophia', 'letter': 'S', 'following': true},
    {'name': 'David Smith', 'username': '@david', 'letter': 'D', 'following': false},
  ];

  final List<Map<String, dynamic>> requests = [
    {'name': 'Mohammad Ali', 'username': '@mohammad', 'letter': 'M'},
    {'name': 'John Wilson', 'username': '@john', 'letter': 'J'},
  ];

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF090916),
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
          indicatorColor: const Color(0xFFB58AFF),
          labelColor: const Color(0xFFB58AFF),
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
          _buildUserList(followers, false),
          _buildUserList(followers, true),
          _buildRequests(),
        ],
      ),
    );
  }

  Widget _buildUserList(
    List<Map<String, dynamic>> users,
    bool followingTab,
  ) {
    return ListView.builder(
      padding: const EdgeInsets.all(14),
      itemCount: users.length,
      itemBuilder: (context, index) {
        final user = users[index];

        return _userTile(
          user,
          followingTab,
          index,
        );
      },
    );
  }

  Widget _userTile(
    Map<String, dynamic> user,
    bool followingTab,
    int index,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF17172D),
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: Colors.white10),
      ),
      child: ListTile(
        leading: CircleAvatar(
          radius: 25,
          backgroundColor: const Color(0xFF8055D8),
          child: Text(
            user['letter'],
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
            ),
          ),
        ),
        title: Text(
          user['name'],
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(
          user['username'],
          style: const TextStyle(color: Colors.white54),
        ),
        trailing: SizedBox(
          width: 105,
          child: OutlinedButton(
            onPressed: () {
              setState(() {
                user['following'] = !(user['following'] as bool);
              });
            },
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.white,
              side: const BorderSide(
                color: Color(0xFFB58AFF),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 8),
            ),
            child: Text(
              user['following'] ? 'Following' : 'Follow',
              style: const TextStyle(fontSize: 11),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRequests() {
    return ListView.builder(
      padding: const EdgeInsets.all(14),
      itemCount: requests.length,
      itemBuilder: (context, index) {
        final user = requests[index];

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFF17172D),
            borderRadius: BorderRadius.circular(17),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: const Color(0xFF8055D8),
                    child: Text(
                      user['letter'],
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user['name'],
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          user['username'],
                          style: const TextStyle(color: Colors.white54),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        setState(() {
                          followers.add({
                            'name': user['name'],
                            'username': user['username'],
                            'letter': user['letter'],
                            'following': false,
                          });
                          requests.removeAt(index);
                        });
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF7952D6),
                      ),
                      child: const Text(
                        'Accept',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        setState(() {
                          requests.removeAt(index);
                        });
                      },
                      child: const Text(
                        'Delete',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
