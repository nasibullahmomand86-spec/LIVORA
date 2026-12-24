
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ChatService {
  ChatService({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  String get currentUserId {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('برای استفاده از چت باید وارد حساب شوی.');
    }

    return user.uid;
  }

  CollectionReference<Map<String, dynamic>> get _conversations =>
      _firestore.collection('conversations');

  String _privateConversationId(String firstId, String secondId) {
    final ids = [firstId, secondId]..sort();
    return '${ids[0]}_${ids[1]}';
  }

  // ایجاد یا دریافت گفتگوی خصوصی
  Future<String> createOrGetPrivateConversation(
    String otherUserId,
  ) async {
    final myId = currentUserId;

    if (otherUserId.trim().isEmpty || otherUserId == myId) {
      throw Exception('شناسه کاربر معتبر نیست.');
    }

    final conversationId =
        _privateConversationId(myId, otherUserId);

    final conversationRef = _conversations.doc(conversationId);

    await _firestore.runTransaction((transaction) async {
      final conversation = await transaction.get(conversationRef);

      if (conversation.exists) {
        final data = conversation.data()!;
        final participants =
            List<String>.from(data['participantIds'] ?? []);

        if (!participants.contains(myId) ||
            !participants.contains(otherUserId)) {
          throw Exception('اطلاعات گفتگو معتبر نیست.');
        }

        return;
      }

      final otherUser = await transaction.get(
        _firestore.collection('users').doc(otherUserId),
      );

      if (!otherUser.exists) {
        throw Exception('این کاربر پیدا نشد.');
      }

      final now = FieldValue.serverTimestamp();

      transaction.set(conversationRef, {
        'conversationId': conversationId,
        'participantIds': [myId, otherUserId],
        'title': '',
        'conversationType': 'private',
        'imageUrl': '',
        'lastMessageId': '',
        'lastMessageText': '',
        'lastMessageSenderId': '',
        'lastMessageAt': null,
        'unreadCount': 0,
        'isGroup': false,
        'isMuted': false,
        'isPinned': false,
        'isArchived': false,
        'isBlocked': false,
        'createdAt': now,
        'updatedAt': now,
      });
    });

    return conversationId;
  }

  // نمایش زنده گفتگوهای کاربر
  Stream<QuerySnapshot<Map<String, dynamic>>> watchConversations() {
    final myId = currentUserId;

    return _conversations
        .where('participantIds', arrayContains: myId)
        .orderBy('updatedAt', descending: true)
        .snapshots();
  }

  // نمایش زنده پیام‌های یک گفتگو
  Stream<QuerySnapshot<Map<String, dynamic>>> watchMessages(
    String conversationId,
  ) {
    return _conversations
        .doc(conversationId)
        .collection('messages')
        .orderBy('createdAt', descending: true)
        .limit(100)
        .snapshots();
  }

  // ارسال پیام متنی
  Future<void> sendTextMessage({
    required String conversationId,
    required String receiverId,
    required String text,
  }) async {
    final myId = currentUserId;
    final cleanText = text.trim();

    if (cleanText.isEmpty) return;

    if (cleanText.length > 5000) {
      throw Exception('پیام نباید بیشتر از ۵۰۰۰ حرف باشد.');
    }

    if (receiverId == myId) {
      throw Exception('نمی‌توانی به خودت پیام بفرستی.');
    }

    final conversationRef = _conversations.doc(conversationId);
    final messageRef =
        conversationRef.collection('messages').doc();

    await _firestore.runTransaction((transaction) async {
      final conversation = await transaction.get(conversationRef);

      if (!conversation.exists) {
        throw Exception('گفتگو پیدا نشد.');
      }

      final data = conversation.data()!;
      final participants =
          List<String>.from(data['participantIds'] ?? []);

      if (!participants.contains(myId) ||
          !participants.contains(receiverId)) {
        throw Exception('اجازه ارسال پیام در این گفتگو را نداری.');
      }

      final now = FieldValue.serverTimestamp();

      transaction.set(messageRef, {
        'messageId': messageRef.id,
        'conversationId': conversationId,
        'senderId': myId,
        'receiverId': receiverId,
        'text': cleanText,
        'messageType': 'text',
        'mediaUrl': '',
        'thumbnailUrl': '',
        'replyToMessageId': null,
        'replyToText': null,
        'isRead': false,
        'isDelivered': false,
        'isEdited': false,
        'isDeleted': false,
        'isForwarded': false,
        'isPinned': false,
        'createdAt': now,
        'updatedAt': null,
        'readAt': null,
      });

      transaction.update(conversationRef, {
        'lastMessageId': messageRef.id,
        'lastMessageText': cleanText,
        'lastMessageSenderId': myId,
        'lastMessageAt': now,
        'updatedAt': now,
      });
    });
  }
}
