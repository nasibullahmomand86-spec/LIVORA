
import 'package:cloud_firestore/cloud_firestore.dart';

class LivoraMessage {
  final String messageId;
  final String conversationId;
  final String senderId;
  final String receiverId;
  final String text;
  final String messageType;
  final String mediaUrl;
  final String thumbnailUrl;
  final String? replyToMessageId;
  final String? replyToText;
  final bool isRead;
  final bool isDelivered;
  final bool isEdited;
  final bool isDeleted;
  final bool isForwarded;
  final bool isPinned;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final DateTime? readAt;

  const LivoraMessage({
    required this.messageId,
    required this.conversationId,
    required this.senderId,
    required this.receiverId,
    this.text = '',
    this.messageType = 'text',
    this.mediaUrl = '',
    this.thumbnailUrl = '',
    this.replyToMessageId,
    this.replyToText,
    this.isRead = false,
    this.isDelivered = false,
    this.isEdited = false,
    this.isDeleted = false,
    this.isForwarded = false,
    this.isPinned = false,
    required this.createdAt,
    this.updatedAt,
    this.readAt,
  });

  factory LivoraMessage.fromJson(Map<String, dynamic> json) {
    DateTime parseDate(dynamic value) {
      if (value is Timestamp) return value.toDate();
      if (value is DateTime) return value;
      if (value is String) {
        return DateTime.tryParse(value) ?? DateTime.now();
      }
      return DateTime.now();
    }

    return LivoraMessage(
      messageId: json['messageId']?.toString() ?? '',
      conversationId: json['conversationId']?.toString() ?? '',
      senderId: json['senderId']?.toString() ?? '',
      receiverId: json['receiverId']?.toString() ?? '',
      text: json['text']?.toString() ?? '',
      messageType: json['messageType']?.toString() ?? 'text',
      mediaUrl: json['mediaUrl']?.toString() ?? '',
      thumbnailUrl: json['thumbnailUrl']?.toString() ?? '',
      replyToMessageId: json['replyToMessageId']?.toString(),
      replyToText: json['replyToText']?.toString(),
      isRead: json['isRead'] == true,
      isDelivered: json['isDelivered'] == true,
      isEdited: json['isEdited'] == true,
      isDeleted: json['isDeleted'] == true,
      isForwarded: json['isForwarded'] == true,
      isPinned: json['isPinned'] == true,
      createdAt: parseDate(json['createdAt']),
      updatedAt: json['updatedAt'] == null
          ? null
          : parseDate(json['updatedAt']),
      readAt: json['readAt'] == null
          ? null
          : parseDate(json['readAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'messageId': messageId,
      'conversationId': conversationId,
      'senderId': senderId,
      'receiverId': receiverId,
      'text': text,
      'messageType': messageType,
      'mediaUrl': mediaUrl,
      'thumbnailUrl': thumbnailUrl,
      'replyToMessageId': replyToMessageId,
      'replyToText': replyToText,
      'isRead': isRead,
      'isDelivered': isDelivered,
      'isEdited': isEdited,
      'isDeleted': isDeleted,
      'isForwarded': isForwarded,
      'isPinned': isPinned,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': updatedAt == null
          ? null
          : Timestamp.fromDate(updatedAt!),
      'readAt': readAt == null
          ? null
          : Timestamp.fromDate(readAt!),
    };
  }

  LivoraMessage copyWith({
    String? messageId,
    String? conversationId,
    String? senderId,
    String? receiverId,
    String? text,
    String? messageType,
    String? mediaUrl,
    String? thumbnailUrl,
    String? replyToMessageId,
    bool clearReplyToMessageId = false,
    String? replyToText,
    bool clearReplyToText = false,
    bool? isRead,
    bool? isDelivered,
    bool? isEdited,
    bool? isDeleted,
    bool? isForwarded,
    bool? isPinned,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool clearUpdatedAt = false,
    DateTime? readAt,
    bool clearReadAt = false,
  }) {
    return LivoraMessage(
      messageId: messageId ?? this.messageId,
      conversationId: conversationId ?? this.conversationId,
      senderId: senderId ?? this.senderId,
      receiverId: receiverId ?? this.receiverId,
      text: text ?? this.text,
      messageType: messageType ?? this.messageType,
      mediaUrl: mediaUrl ?? this.mediaUrl,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      replyToMessageId: clearReplyToMessageId
          ? null
          : replyToMessageId ?? this.replyToMessageId,
      replyToText: clearReplyToText
          ? null
          : replyToText ?? this.replyToText,
      isRead: isRead ?? this.isRead,
      isDelivered: isDelivered ?? this.isDelivered,
      isEdited: isEdited ?? this.isEdited,
      isDeleted: isDeleted ?? this.isDeleted,
      isForwarded: isForwarded ?? this.isForwarded,
      isPinned: isPinned ?? this.isPinned,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: clearUpdatedAt ? null : updatedAt ?? this.updatedAt,
      readAt: clearReadAt ? null : readAt ?? this.readAt,
    );
  }
}
