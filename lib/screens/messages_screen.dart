
import 'package:flutter/material.dart';

class MessagesScreen extends StatefulWidget {
  const MessagesScreen({super.key});

  @override
  State<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends State<MessagesScreen> {
  final TextEditingController searchController =
      TextEditingController();

  int selectedTab = 0;

  final List<Map<String, dynamic>> conversations = [
    {
      'name': 'Sarah Williams',
      'message': 'That video was amazing! ❤️',
      'time': '2 min',
      'avatar': 'S',
      'color': Color(0xFF9B6BFF),
      'unread': 3,
      'online': true,
    },
    {
      'name': 'Alex Morgan',
      'message': 'Are you coming today?',
      'time': '15 min',
      'avatar': 'A',
      'color': Color(0xFF00BFA6),
      'unread': 1,
      'online': true,
    },
    {
      'name': 'Emma Johnson',
      'message': 'Thank you so much!',
      'time': '1 hour',
      'avatar': 'E',
      'color': Color(0xFFFF8A65),
      'unread': 0,
      'online': false,
    },
    {
      'name': 'David Smith',
      'message': 'Voice message',
      'time': '3 hours',
      'avatar': 'D',
      'color': Color(0xFF448AFF),
      'unread': 0,
      'online': false,
    },
    {
      'name': 'Olivia Brown',
      'message': 'See you soon 😊',
      'time': 'Yesterday',
      'avatar': 'O',
      'color': Color(0xFFE85DAB),
      'unread': 0,
      'online': true,
    },
    {
      'name': 'James Wilson',
      'message': 'Shared a photo',
      'time': 'Yesterday',
      'avatar': 'J',
      'color': Color(0xFF9575CD),
      'unread': 0,
      'online': false,
    },
  ];

  List<Map<String, dynamic>> get filteredConversations {
    final query = searchController.text.toLowerCase();

    return conversations.where((chat) {
      final name = chat['name'].toString().toLowerCase();

      if (selectedTab == 1 && chat['unread'] == 0) {
        return false;
      }

      if (selectedTab == 2 && chat['online'] != true) {
        return false;
      }

      return name.contains(query);
    }).toList();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final chats = filteredConversations;

    return Scaffold(
      backgroundColor: const Color(0xFF090B18),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF17152F),
              Color(0xFF090B18),
              Color(0xFF101C35),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(),
              _buildSearch(),
              _buildTabs(),
              _buildOnlineFriends(),
              Expanded(
                child: _buildConversationList(chats),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
      child: Row(
        children: [
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Messages',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 29,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'Connect with your people',
                  style: TextStyle(
                    color: Colors.white54,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          _glassIcon(
            Icons.edit_square,
            () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('New message feature'),
                ),
              );
            },
          ),
          const SizedBox(width: 10),
          _glassIcon(
            Icons.more_horiz,
            () {
              _showOptions();
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSearch() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Container(
        height: 52,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.07),
          borderRadius: BorderRadius.circular(17),
          border: Border.all(
            color: Colors.white.withOpacity(0.12),
          ),
        ),
        child: TextField(
          controller: searchController,
          onChanged: (_) => setState(() {}),
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            hintText: 'Search conversations...',
            hintStyle: TextStyle(color: Colors.white38),
            prefixIcon: Icon(
              Icons.search,
              color: Colors.white54,
            ),
            border: InputBorder.none,
            contentPadding: EdgeInsets.symmetric(vertical: 15),
          ),
        ),
      ),
    );
  }

  Widget _buildTabs() {
    final tabs = ['All', 'Unread', 'Online'];

    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 20, 18, 12),
      child: Row(
        children: List.generate(tabs.length, (index) {
          final selected = selectedTab == index;

          return Padding(
            padding: const EdgeInsets.only(right: 10),
            child: GestureDetector(
              onTap: () {
                setState(() {
                  selectedTab = index;
                });
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(
                  horizontal: 21,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  gradient: selected
                      ? const LinearGradient(
                          colors: [
                            Color(0xFF925CFF),
                            Color(0xFF5C6CFF),
                          ],
                        )
                      : null,
                  color: selected
                      ? null
                      : Colors.white.withOpacity(0.06),
                  borderRadius: BorderRadius.circular(25),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.10),
                  ),
                ),
                child: Text(
                  tabs[index],
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: selected
                        ? FontWeight.bold
                        : FontWeight.normal,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildOnlineFriends() {
    final onlineUsers = conversations
        .where((user) => user['online'] == true)
        .toList();

    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Text(
                'Active Now',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(width: 8),
              Icon(
                Icons.circle,
                color: Color(0xFF36DC9A),
                size: 8,
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 82,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: onlineUsers.length,
              separatorBuilder: (_, __) =>
                  const SizedBox(width: 19),
              itemBuilder: (context, index) {
                final user = onlineUsers[index];

                return GestureDetector(
                  onTap: () => _openChat(user),
                  child: Column(
                    children: [
                      Stack(
                        children: [
                          _avatar(user, 53),
                          Positioned(
                            right: 1,
                            bottom: 1,
                            child: Container(
                              width: 13,
                              height: 13,
                              decoration: BoxDecoration(
                                color: const Color(0xFF36DC9A),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: const Color(0xFF11152B),
                                  width: 2,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      SizedBox(
                        width: 65,
                        child: Text(
                          user['name'].toString().split(' ')[0],
                          maxLines: 1,
                          textAlign: TextAlign.center,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 11,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConversationList(
    List<Map<String, dynamic>> chats,
  ) {
    if (chats.isEmpty) {
      return const Center(
        child: Text(
          'No conversations found',
          style: TextStyle(color: Colors.white54),
        ),
      );
    }

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.035),
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(28),
        ),
        border: Border(
          top: BorderSide(
            color: Colors.white.withOpacity(0.09),
          ),
        ),
      ),
      child: ListView.builder(
        padding: const EdgeInsets.only(top: 15, bottom: 20),
        itemCount: chats.length,
        itemBuilder: (context, index) {
          final chat = chats[index];

          return _buildChatTile(chat);
        },
      ),
    );
  }

  Widget _buildChatTile(Map<String, dynamic> chat) {
    final unread = chat['unread'] as int;

    return InkWell(
      onTap: () => _openChat(chat),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 12,
        ),
        child: Row(
          children: [
            _avatar(chat, 57),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    chat['name'],
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    chat['message'],
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: unread > 0
                          ? Colors.white70
                          : Colors.white38,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  chat['time'],
                  style: const TextStyle(
                    color: Colors.white38,
                    fontSize: 10,
                  ),
                ),
                const SizedBox(height: 9),
                if (unread > 0)
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: const BoxDecoration(
                      color: Color(0xFF885CFF),
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '$unread',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _avatar(Map<String, dynamic> user, double size) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            user['color'] as Color,
            (user['color'] as Color).withOpacity(0.45),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        shape: BoxShape.circle,
        border: Border.all(
          color: Colors.white.withOpacity(0.22),
          width: 1.5,
        ),
      ),
      child: Text(
        user['avatar'],
        style: TextStyle(
          color: Colors.white,
          fontSize: size * 0.40,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _glassIcon(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 43,
        height: 43,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.08),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: Colors.white.withOpacity(0.12),
          ),
        ),
        child: Icon(
          icon,
          color: Colors.white,
          size: 21,
        ),
      ),
    );
  }

  void _openChat(Map<String, dynamic> user) {
    setState(() {
      user['unread'] = 0;
    });

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => LivoraChatScreen(user: user),
      ),
    );
  }

  void _showOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF191B36),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(
                  Icons.archive_outlined,
                  color: Colors.white,
                ),
                title: const Text(
                  'Archived Chats',
                  style: TextStyle(color: Colors.white),
                ),
                onTap: () => Navigator.pop(context),
              ),
              ListTile(
                leading: const Icon(
                  Icons.settings_outlined,
                  color: Colors.white,
                ),
                title: const Text(
                  'Message Settings',
                  style: TextStyle(color: Colors.white),
                ),
                onTap: () => Navigator.pop(context),
              ),
              const SizedBox(height: 12),
            ],
          ),
        );
      },
    );
  }
}

class LivoraChatScreen extends StatefulWidget {
  final Map<String, dynamic> user;

  const LivoraChatScreen({
    super.key,
    required this.user,
  });

  @override
  State<LivoraChatScreen> createState() =>
      _LivoraChatScreenState();
}

class _LivoraChatScreenState extends State<LivoraChatScreen> {
  final TextEditingController messageController =
      TextEditingController();

  final ScrollController scrollController = ScrollController();

  final List<Map<String, dynamic>> messages = [
    {
      'text': 'Hey! How are you?',
      'mine': false,
      'time': '10:30',
    },
    {
      'text': 'I am doing great! How about you?',
      'mine': true,
      'time': '10:32',
    },
    {
      'text': 'Everything is going well 😊',
      'mine': false,
      'time': '10:33',
    },
  ];

  @override
  void dispose() {
    messageController.dispose();
    scrollController.dispose();
    super.dispose();
  }

  void sendMessage() {
    final text = messageController.text.trim();

    if (text.isEmpty) return;

    setState(() {
      messages.add({
        'text': text,
        'mine': true,
        'time': TimeOfDay.now().format(context),
      });
    });

    messageController.clear();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (scrollController.hasClients) {
        scrollController.animateTo(
          scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.user;

    return Scaffold(
      backgroundColor: const Color(0xFF090B18),
      appBar: AppBar(
        backgroundColor: const Color(0xFF15162D),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Row(
          children: [
            CircleAvatar(
              backgroundColor: user['color'] as Color,
              child: Text(
                user['avatar'],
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
                      fontSize: 15,
                    ),
                  ),
                  Text(
                    user['online'] == true
                        ? 'Online'
                        : 'Offline',
                    style: TextStyle(
                      color: user['online'] == true
                          ? const Color(0xFF36DC9A)
                          : Colors.white38,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () => _showCallMessage('Voice call'),
            icon: const Icon(Icons.call_outlined),
          ),
          IconButton(
            onPressed: () => _showCallMessage('Video call'),
            icon: const Icon(Icons.videocam_outlined),
          ),
          const SizedBox(width: 5),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF17152F),
              Color(0xFF090B18),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          children: [
            Expanded(
              child: ListView.builder(
                controller: scrollController,
                padding: const EdgeInsets.all(18),
                itemCount: messages.length,
                itemBuilder: (context, index) {
                  final message = messages[index];

                  return _messageBubble(message);
                },
              ),
            ),
            _buildMessageInput(),
          ],
        ),
      ),
    );
  }

  Widget _messageBubble(Map<String, dynamic> message) {
    final mine = message['mine'] as bool;

    return Align(
      alignment:
          mine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.76,
        ),
        margin: const EdgeInsets.only(bottom: 13),
        padding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
        decoration: BoxDecoration(
          gradient: mine
              ? const LinearGradient(
                  colors: [
                    Color(0xFF925CFF),
                    Color(0xFF596CFF),
                  ],
                )
              : null,
          color: mine ? null : Colors.white.withOpacity(0.09),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft: Radius.circular(mine ? 18 : 4),
            bottomRight: Radius.circular(mine ? 4 : 18),
          ),
          border: Border.all(
            color: Colors.white.withOpacity(0.08),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              message['text'],
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              message['time'],
              style: const TextStyle(
                color: Colors.white60,
                fontSize: 9,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMessageInput() {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 18),
      decoration: BoxDecoration(
        color: const Color(0xFF15162D),
        border: Border(
          top: BorderSide(
            color: Colors.white.withOpacity(0.09),
          ),
        ),
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: () => _showCallMessage('Attachment'),
            icon: const Icon(
              Icons.add_circle_outline,
              color: Color(0xFFAB8AFF),
            ),
          ),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.08),
                borderRadius: BorderRadius.circular(25),
              ),
              child: TextField(
                controller: messageController,
                style: const TextStyle(color: Colors.white),
                minLines: 1,
                maxLines: 4,
                decoration: const InputDecoration(
                  hintText: 'Write a message...',
                  hintStyle: TextStyle(color: Colors.white38),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 17,
                    vertical: 12,
                  ),
                ),
                onSubmitted: (_) => sendMessage(),
              ),
            ),
          ),
          const SizedBox(width: 9),
          GestureDetector(
            onTap: sendMessage,
            child: Container(
              width: 45,
              height: 45,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0xFF925CFF),
                    Color(0xFF596CFF),
                  ],
                ),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.send_rounded,
                color: Colors.white,
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showCallMessage(String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '$feature will be connected to the LIVORA server.',
        ),
      ),
    );
  }
}
