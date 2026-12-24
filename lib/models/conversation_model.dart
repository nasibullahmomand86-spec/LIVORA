
import 'package:cloud_firestore/cloud_firestore.dart';

class LivoraConversation {
  final String conversationId;
  final List<String> participantIds;
  final String title;
  final String conversationType;
  final String imageUrl;
  final String lastMessageId;
  final String lastMessageText;
  final String lastMessageSenderId;
  final DateTime? lastMessageAt;
  final int unreadCount;
  final bool isGroup;
  final bool isMuted;
  final bool isPinned;
  final bool isArchived;
  final bool isBlocked;
  final DateTime createdAt;
  final DateTime? updatedAt;

  const LivoraConversation({
    required this.conversationId,
    this.participantIds = const [],
    this.title = '',
    this.conversationType = 'private',
    this.imageUrl = '',
    this.lastMessageId = '',
    this.lastMessageText = '',
    this.lastMessageSenderId = '',
    this.lastMessageAt,
    this.unreadCount = 0,
    this.isGroup = false,
    this.isMuted = false,
    this.isPinned = false,
    this.isArchived = false,
    this.isBlocked = false,
    required this.createdAt,
    this.updatedAt,
  });

  factory LivoraConversation.fromJson(Map<String, dynamic> json) {
    DateTime parseDate(dynamic value) {
      if (value is Timestamp) return value.toDate();
      if (value is DateTime) return value;
      if (value is String) {
        return DateTime.tryParse(value) ?? DateTime.now();
      }
      return DateTime.now();
    }

    int parseInt(dynamic value) {
      if (value is int) return value;
      if (value is num) return value.toInt();
      if (value is String) return int.tryParse(value) ?? 0;
      return 0;
    }

    return LivoraConversation(
      conversationId: json['conversationId']?.toString() ?? '',
      participantIds: json['participantIds'] is List
          ? (json['participantIds'] as List)
              .map((item) => item.toString())
              .toList()
          : [],
      title: json['title']?.toString() ?? '',
      conversationType:
          json['conversationType']?.toString() ?? 'private',
      imageUrl: json['imageUrl']?.toString() ?? '',
      lastMessageId: json['lastMessageId']?.toString() ?? '',
      lastMessageText: json['lastMessageText']?.toString() ?? '',
      lastMessageSenderId:
          json['lastMessageSenderId']?.toString() ?? '',
      lastMessageAt: json['lastMessageAt'] == null
          ? null
          : parseDate(json['lastMessageAt']),
      unreadCount: parseInt(json['unreadCount']),
      isGroup: json['isGroup'] == true,
      isMuted: json['isMuted'] == true,
      isPinned: json['isPinned'] == true,
      isArchived: json['isArchived'] == true,
      isBlocked: json['isBlocked'] == true,
      createdAt: parseDate(json['createdAt']),
      updatedAt: json['updatedAt'] == null
          ? null
          : parseDate(json['updatedAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'conversationId': conversationId,
      'participantIds': participantIds,
      'title': title,
      'conversationType': conversationType,
      'imageUrl': imageUrl,
      'lastMessageId': lastMessageId,
      'lastMessageText': lastMessageText,
      'lastMessageSenderId': lastMessageSenderId,
      'lastMessageAt': lastMessageAt == null
          ? null
          : Timestamp.fromDate(lastMessageAt!),
      'unreadCount': unreadCount,
      'isGroup': isGroup,
      'isMuted': isMuted,
      'isPinned': isPinned,
      'isArchived': isArchived,
      'isBlocked': isBlocked,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': updatedAt == null
          ? null
          : Timestamp.fromDate(updatedAt!),
    };
  }

  LivoraConversation copyWith({
    String? conversationId,
    List<String>? participantIds,
    String? title,
    String? conversationType,
    String? imageUrl,
    String? lastMessageId,
    String? lastMessageText,
    String? lastMessageSenderId,
    DateTime? lastMessageAt,
    bool clearLastMessageAt = false,
    int? unreadCount,
    bool? isGroup,
    bool? isMuted,
    bool? isPinned,
    bool? isArchived,
    bool? isBlocked,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool clearUpdatedAt = false,
  }) {
    return LivoraConversation(
      conversationId: conversationId ?? this.conversationId,
      participantIds: participantIds ?? this.participantIds,
      title: title ?? this.title,
      conversationType: conversationType ?? this.conversationType,
      imageUrl: imageUrl ?? this.imageUrl,
      lastMessageId: lastMessageId ?? this.lastMessageId,
      lastMessageText: lastMessageText ?? this.lastMessageText,
      lastMessageSenderId:
          lastMessageSenderId ?? this.lastMessageSenderId,
      lastMessageAt: clearLastMessageAt
          ? null
          : lastMessageAt ?? this.lastMessageAt,
      unreadCount: unreadCount ?? this.unreadCount,
      isGroup: isGroup ?? this.isGroup,
      isMuted: isMuted ?? this.isMuted,
      isPinned: isPinned ?? this.isPinned,
      isArchived: isArchived ?? this.isArchived,
      isBlocked: isBlocked ?? this.isBlocked,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: clearUpdatedAt
          ? null
          : updatedAt ?? this.updatedAt,
    );
  }
}
