
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../services/chat_service.dart';

class MessagesScreen extends StatefulWidget {
  const MessagesScreen({super.key});

  @override
  State<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends State<MessagesScreen> {
  final ChatService chatService = ChatService();
  final TextEditingController searchController =
      TextEditingController();

  int selectedTab = 0;

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
              Expanded(
                child: _buildConversationList(),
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
            _openNewChat,
          ),
          const SizedBox(width: 10),
          _glassIcon(
            Icons.more_horiz,
            _showOptions,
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
    final tabs = ['All', 'Archived'];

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

  Widget _buildConversationList() {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: chatService.watchConversations(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return _messageState(
            'Could not load conversations.',
            Icons.error_outline,
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(
              color: Color(0xFF9B8CFF),
            ),
          );
        }

        final conversations = snapshot.data?.docs ?? [];

        final filtered = conversations.where((doc) {
          final data = doc.data();
          final archived = data['isArchived'] == true;

          if (selectedTab == 1 && !archived) return false;
          if (selectedTab == 0 && archived) return false;

          final participants =
              List<String>.from(data['participantIds'] ?? []);

          final myId = FirebaseAuth.instance.currentUser?.uid;

          final otherId = participants.firstWhere(
            (id) => id != myId,
            orElse: () => '',
          );

          return otherId.isNotEmpty;
        }).toList();

        if (filtered.isEmpty) {
          return _messageState(
            selectedTab == 1
                ? 'No archived conversations'
                : 'No conversations yet. Start a new chat!',
            Icons.chat_bubble_outline,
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
            itemCount: filtered.length,
            itemBuilder: (context, index) {
              final doc = filtered[index];
              final data = doc.data();

              final participants =
                  List<String>.from(data['participantIds'] ?? []);

              final myId =
                  FirebaseAuth.instance.currentUser!.uid;

              final otherId = participants.firstWhere(
                (id) => id != myId,
                orElse: () => '',
              );

              if (otherId.isEmpty) {
                return const SizedBox.shrink();
              }

              final query = searchController.text.trim().toLowerCase();

              return FutureBuilder<
                  DocumentSnapshot<Map<String, dynamic>>>(
                future: FirebaseFirestore.instance
                    .collection('users')
                    .doc(otherId)
                    .get(),
                builder: (context, userSnapshot) {
                  if (!userSnapshot.hasData ||
                      !userSnapshot.data!.exists) {
                    return const SizedBox.shrink();
                  }

                  final user = userSnapshot.data!.data()!;

                  final name =
                      (user['fullName'] ?? 'LIVORA User').toString();

                  final username =
                      (user['username'] ?? '').toString();

                  if (query.isNotEmpty &&
                      !name.toLowerCase().contains(query) &&
                      !username.toLowerCase().contains(query)) {
                    return const SizedBox.shrink();
                  }

                  return _buildChatTile(
                    conversationId: doc.id,
                    otherId: otherId,
                    conversation: data,
                    user: user,
                  );
                },
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildChatTile({
    required String conversationId,
    required String otherId,
    required Map<String, dynamic> conversation,
    required Map<String, dynamic> user,
  }) {
    final name = (user['fullName'] ?? 'LIVORA User').toString();
    final username = (user['username'] ?? '').toString();
    final image = (user['profileImage'] ?? '').toString();

    final lastMessage =
        (conversation['lastMessageText'] ?? '').toString();

    final time = _formatTime(conversation['lastMessageAt']);

    return InkWell(
      onTap: () {
        _openChat(
          conversationId: conversationId,
          otherId: otherId,
          user: user,
        );
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 12,
        ),
        child: Row(
          children: [
            _avatar(name, image, 57),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    lastMessage.isEmpty
                        ? '@$username'
                        : lastMessage,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white54,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              time,
              style: const TextStyle(
                color: Colors.white38,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _avatar(String name, String image, double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: Colors.white.withOpacity(0.20),
        ),
      ),
      child: ClipOval(
        child: image.isNotEmpty
            ? Image.network(
                image,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) =>
                    _avatarLetter(name, size),
              )
            : _avatarLetter(name, size),
      ),
    );
  }

  Widget _avatarLetter(String name, double size) {
    return Container(
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(0xFF925CFF),
            Color(0xFF596CFF),
          ],
        ),
      ),
      child: Text(
        name.isEmpty ? 'L' : name[0].toUpperCase(),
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

  Widget _messageState(String message, IconData icon) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white38, size: 48),
          const SizedBox(height: 12),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white54),
          ),
        ],
      ),
    );
  }

  String _formatTime(dynamic value) {
    if (value is! Timestamp) return '';

    final date = value.toDate();
    final difference = DateTime.now().difference(date);

    if (difference.inMinutes < 1) return 'Now';
    if (difference.inHours < 1) return '${difference.inMinutes}m';
    if (difference.inDays < 1) return '${difference.inHours}h';
    if (difference.inDays == 1) return 'Yesterday';

    return '${date.day}/${date.month}';
  }

  Future<void> _openChat({
    required String conversationId,
    required String otherId,
    required Map<String, dynamic> user,
  }) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => LivoraChatScreen(
          conversationId: conversationId,
          otherId: otherId,
          user: user,
        ),
      ),
    );
  }

  Future<void> _openNewChat() async {
    await showDialog(
      context: context,
      builder: (_) => _NewChatDialog(
        onSelected: (userId, user) async {
          try {
            final conversationId =
                await chatService.createOrGetPrivateConversation(
              userId,
            );

            if (!mounted) return;

            Navigator.pop(context);

            _openChat(
              conversationId: conversationId,
              otherId: userId,
              user: user,
            );
          } catch (e) {
            if (!mounted) return;

            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Error: $e')),
            );
          }
        },
      ),
    );
  }

  void _showOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF191B36),
      builder: (context) {
        return const SafeArea(
          child: Padding(
            padding: EdgeInsets.all(22),
            child: Text(
              'LIVORA Messages',
              style: TextStyle(
                color: Colors.white,
                fontSize: 17,
              ),
            ),
          ),
        );
      },
    );
  }
}

class _NewChatDialog extends StatefulWidget {
  final Function(String, Map<String, dynamic>) onSelected;

  const _NewChatDialog({
    required this.onSelected,
  });

  @override
  State<_NewChatDialog> createState() => _NewChatDialogState();
}

class _NewChatDialogState extends State<_NewChatDialog> {
  final TextEditingController controller = TextEditingController();

  Future<QuerySnapshot<Map<String, dynamic>>>? searchFuture;

  @override
  void initState() {
    super.initState();
    searchFuture = _searchUsers('');
  }

  Future<QuerySnapshot<Map<String, dynamic>>> _searchUsers(
    String query,
  ) {
    final users = FirebaseFirestore.instance.collection('users');

    if (query.trim().isEmpty) {
      return users.orderBy('createdAt', descending: true).limit(30).get();
    }

    final clean = query.trim().toLowerCase();

    return users
        .orderBy('username')
        .startAt([clean])
        .endAt(['$clean\uf8ff'])
        .limit(20)
        .get();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: const Color(0xFF191B36),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
      ),
      child: SizedBox(
        height: 470,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            children: [
              const Text(
                'New Message',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 15),
              TextField(
                controller: controller,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'Search by username...',
                  hintStyle: const TextStyle(color: Colors.white38),
                  prefixIcon: const Icon(
                    Icons.search,
                    color: Colors.white54,
                  ),
                  filled: true,
                  fillColor: Colors.white.withOpacity(0.07),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
                onChanged: (value) {
                  setState(() {
                    searchFuture = _searchUsers(value);
                  });
                },
              ),
              const SizedBox(height: 12),
              Expanded(
                child: FutureBuilder<
                    QuerySnapshot<Map<String, dynamic>>>(
                  future: searchFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState ==
                        ConnectionState.waiting) {
                      return const Center(
                        child: CircularProgressIndicator(
                          color: Color(0xFF9B8CFF),
                        ),
                      );
                    }

                    if (snapshot.hasError) {
                      return const Center(
                        child: Text(
                          'Could not search users.',
                          style: TextStyle(color: Colors.white54),
                        ),
                      );
                    }

                    final users = snapshot.data?.docs ?? [];
                    final myId =
                        FirebaseAuth.instance.currentUser?.uid;

                    final results = users.where((doc) {
                      return doc.id != myId;
                    }).toList();

                    if (results.isEmpty) {
                      return const Center(
                        child: Text(
                          'No users found',
                          style: TextStyle(color: Colors.white54),
                        ),
                      );
                    }

                    return ListView.builder(
                      itemCount: results.length,
                      itemBuilder: (context, index) {
                        final doc = results[index];
                        final user = doc.data();

                        final name =
                            (user['fullName'] ?? 'LIVORA User').toString();

                        final username =
                            (user['username'] ?? '').toString();

                        final image =
                            (user['profileImage'] ?? '').toString();

                        return ListTile(
                          leading: CircleAvatar(
                            backgroundColor: const Color(0xFF7655D8),
                            backgroundImage: image.isNotEmpty
                                ? NetworkImage(image)
                                : null,
                            child: image.isEmpty
                                ? Text(
                                    name.isEmpty ? 'L' : name[0],
                                    style: const TextStyle(
                                      color: Colors.white,
                                    ),
                                  )
                                : null,
                          ),
                          title: Text(
                            name,
                            style: const TextStyle(color: Colors.white),
                          ),
                          subtitle: Text(
                            '@$username',
                            style: const TextStyle(
                              color: Colors.white54,
                            ),
                          ),
                          onTap: () {
                            widget.onSelected(doc.id, user);
                          },
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class LivoraChatScreen extends StatefulWidget {
  final String conversationId;
  final String otherId;
  final Map<String, dynamic> user;

  const LivoraChatScreen({
    super.key,
    required this.conversationId,
    required this.otherId,
    required this.user,
  });

  @override
  State<LivoraChatScreen> createState() =>
      _LivoraChatScreenState();
}

class _LivoraChatScreenState extends State<LivoraChatScreen> {
  final ChatService chatService = ChatService();

  final TextEditingController messageController =
      TextEditingController();

  final ScrollController scrollController = ScrollController();

  bool sending = false;

  @override
  void dispose() {
    messageController.dispose();
    scrollController.dispose();
    super.dispose();
  }

  Future<void> sendMessage() async {
    final text = messageController.text.trim();

    if (text.isEmpty || sending) return;

    setState(() {
      sending = true;
    });

    messageController.clear();

    try {
      await chatService.sendTextMessage(
        conversationId: widget.conversationId,
        receiverId: widget.otherId,
        text: text,
      );
    } catch (e) {
      if (!mounted) return;

      messageController.text = text;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Message could not be sent: $e')),
      );
    } finally {
      if (mounted) {
        setState(() {
          sending = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.user;

    final name = (user['fullName'] ?? 'LIVORA User').toString();
    final image = (user['profileImage'] ?? '').toString();

    return Scaffold(
      backgroundColor: const Color(0xFF090B18),
      appBar: AppBar(
        backgroundColor: const Color(0xFF15162D),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Row(
          children: [
            CircleAvatar(
              backgroundColor: const Color(0xFF7655D8),
              backgroundImage:
                  image.isNotEmpty ? NetworkImage(image) : null,
              child: image.isEmpty
                  ? Text(
                      name.isEmpty ? 'L' : name[0],
                      style: const TextStyle(color: Colors.white),
                    )
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                ),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () => _showUnavailable('Voice call'),
            icon: const Icon(Icons.call_outlined),
          ),
          IconButton(
            onPressed: () => _showUnavailable('Video call'),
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
              child: StreamBuilder<
                  QuerySnapshot<Map<String, dynamic>>>(
                stream: chatService.watchMessages(
                  widget.conversationId,
                ),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return const Center(
                      child: Text(
                        'Could not load messages.',
                        style: TextStyle(color: Colors.white54),
                      ),
                    );
                  }

                  if (snapshot.connectionState ==
                      ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFF9B8CFF),
                      ),
                    );
                  }

                  final messages = snapshot.data?.docs ?? [];

                  if (messages.isEmpty) {
                    return const Center(
                      child: Text(
                        'Start your conversation 👋',
                        style: TextStyle(color: Colors.white54),
                      ),
                    );
                  }

                  return ListView.builder(
                    reverse: true,
                    controller: scrollController,
                    padding: const EdgeInsets.all(18),
                    itemCount: messages.length,
                    itemBuilder: (context, index) {
                      final message = messages[index].data();

                      final mine = message['senderId'] ==
                          FirebaseAuth.instance.currentUser?.uid;

                      return _messageBubble(message, mine);
                    },
                  );
                },
              ),
            ),
            _buildMessageInput(),
          ],
        ),
      ),
    );
  }

  Widget _messageBubble(
    Map<String, dynamic> message,
    bool mine,
  ) {
    final text = (message['text'] ?? '').toString();

    final createdAt = message['createdAt'];
    final time = createdAt is Timestamp
        ? TimeOfDay.fromDateTime(createdAt.toDate()).format(context)
        : '';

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
              text,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              time,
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
            onPressed: () => _showUnavailable('Attachments'),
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
            onTap: sending ? null : sendMessage,
            child: Container(
              width: 45,
              height: 45,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFF925CFF),
                    Color(0xFF596CFF),
                  ],
                ),
                shape: BoxShape.circle,
                color: sending ? Colors.grey : null,
              ),
              child: sending
                  ? const Padding(
                      padding: EdgeInsets.all(13),
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Icon(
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

  void _showUnavailable(String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$feature is not available yet.'),
      ),
    );
  }
}
