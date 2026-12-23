
import 'package:flutter/material.dart';

import 'create_screen.dart';
import 'explore_screen.dart';
import 'live_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const Color purple = Color(0xFF9B8CFF);

  int selectedIndex = 0;

  final List<Widget> screens = const [
    SizedBox(),
    ExploreScreen(),
    CreateScreen(),
    LiveScreen(),
    ProfileScreen(),
  ];

  void changePage(int index) {
    setState(() {
      selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF080B18),
      body: IndexedStack(
        index: selectedIndex,
        children: [
          _buildHomeContent(),
          screens[1],
          screens[2],
          screens[3],
          screens[4],
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0xFF151526),
          border: const Border(
            top: BorderSide(color: Colors.white12),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _NavItem(
              icon: Icons.home_rounded,
              label: 'Home',
              selected: selectedIndex == 0,
              onTap: () => changePage(0),
            ),
            _NavItem(
              icon: Icons.explore_outlined,
              label: 'Explore',
              selected: selectedIndex == 1,
              onTap: () => changePage(1),
            ),
            _NavItem(
              icon: Icons.add_circle_outline,
              label: 'Create',
              selected: selectedIndex == 2,
              onTap: () => changePage(2),
            ),
            _NavItem(
              icon: Icons.video_call_outlined,
              label: 'Live',
              selected: selectedIndex == 3,
              onTap: () => changePage(3),
            ),
            _NavItem(
              icon: Icons.person_outline,
              label: 'Profile',
              selected: selectedIndex == 4,
              onTap: () => changePage(4),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHomeContent() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(0xFF111A35),
            Color(0xFF080B18),
            Color(0xFF20102F),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(18),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'LIVORA',
                    style: TextStyle(
                      fontSize: 27,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 3,
                      color: Colors.white,
                    ),
                  ),
                  Row(
                    children: [
                      _glassIcon(Icons.search),
                      const SizedBox(width: 12),
                      _glassIcon(Icons.notifications_none),
                      const SizedBox(width: 12),
                      _glassIcon(Icons.mail_outline),
                    ],
                  ),
                ],
              ),
            ),
            const Divider(color: Colors.white12),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(18),
                children: [
                  const Text(
                    'Discover your world',
                    style: TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 18),
                  _glassCard(
                    child: Row(
                      children: [
                        const CircleAvatar(
                          radius: 25,
                          backgroundColor: purple,
                          child: Icon(
                            Icons.person,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Text(
                            "What's happening today?",
                            style: TextStyle(color: Colors.white70),
                          ),
                        ),
                        const Icon(
                          Icons.add_circle,
                          color: purple,
                          size: 30,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 25),
                  const Text(
                    'Stories',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    height: 95,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        _story('Your Story', true),
                        _story('Alex', false),
                        _story('Sarah', false),
                        _story('David', false),
                        _story('Emma', false),
                      ],
                    ),
                  ),
                  const SizedBox(height: 25),
                  const Text(
                    'Your Feed',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 14),
                  _glassCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: purple,
                              child: Icon(Icons.person),
                            ),
                            SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'LIVORA Community',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            Icon(
                              Icons.more_horiz,
                              color: Colors.white70,
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        const Text(
                          'Welcome to a new social world. '
                          'Connect, create and discover with LIVORA!',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 18),
                        const Row(
                          mainAxisAlignment:
                              MainAxisAlignment.spaceAround,
                          children: [
                            _ActionItem(
                              Icons.favorite_border,
                              'Like',
                            ),
                            _ActionItem(
                              Icons.chat_bubble_outline,
                              'Comment',
                            ),
                            _ActionItem(
                              Icons.share_outlined,
                              'Share',
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Widget _glassIcon(IconData icon) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.09),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white12),
      ),
      child: Icon(icon, color: Colors.white, size: 21),
    );
  }

  static Widget _glassCard({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.08),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white12),
      ),
      child: child,
    );
  }

  static Widget _story(String name, bool isOwn) {
    return Padding(
      padding: const EdgeInsets.only(right: 17),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: purple, width: 2),
            ),
            child: CircleAvatar(
              radius: 25,
              backgroundColor: const Color(0xFF34345A),
              child: Icon(
                isOwn ? Icons.add : Icons.person,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 7),
          Text(
            name,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionItem extends StatelessWidget {
  final IconData icon;
  final String label;

  const _ActionItem(this.icon, this.label);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: Colors.white70),
        const SizedBox(height: 5),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 9,
          vertical: 3,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: selected ? const Color(0xFF9B8CFF) : Colors.white70,
              size: 23,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: selected
                    ? const Color(0xFF9B8CFF)
                    : Colors.white70,
                fontSize: 10,
                fontWeight:
                    selected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
