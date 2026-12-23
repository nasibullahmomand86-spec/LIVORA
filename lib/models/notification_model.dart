class LivoraNotification {
  final String notificationId;
  final String recipientId;
  final String senderId;

  final String senderUsername;
  final String senderAvatar;

  final String type;
  final String title;
  final String message;

  final String targetId;
  final String targetType;
  final String imageUrl;

  final bool isRead;
  final bool isArchived;

  final DateTime createdAt;
  final DateTime? readAt;

  const LivoraNotification({
    required this.notificationId,
    required this.recipientId,
    required this.senderId,
    this.senderUsername = '',
    this.senderAvatar = '',
    this.type = 'general',
    this.title = '',
    this.message = '',
    this.targetId = '',
    this.targetType = '',
    this.imageUrl = '',
    this.isRead = false,
    this.isArchived = false,
    required this.createdAt,
    this.readAt,
  });

  factory LivoraNotification.fromJson(Map<String, dynamic> json) {
    DateTime parseDate(dynamic value) {
      if (value is DateTime) return value;
      if (value is String) {
        return DateTime.tryParse(value) ?? DateTime.now();
      }
      return DateTime.now();
    }

    return LivoraNotification(
      notificationId: json['notificationId']?.toString() ?? '',
      recipientId: json['recipientId']?.toString() ?? '',
      senderId: json['senderId']?.toString() ?? '',
      senderUsername: json['senderUsername']?.toString() ?? '',
      senderAvatar: json['senderAvatar']?.toString() ?? '',
      type: json['type']?.toString() ?? 'general',
      title: json['title']?.toString() ?? '',
      message: json['message']?.toString() ?? '',
      targetId: json['targetId']?.toString() ?? '',
      targetType: json['targetType']?.toString() ?? '',
      imageUrl: json['imageUrl']?.toString() ?? '',
      isRead: json['isRead'] == true,
      isArchived: json['isArchived'] == true,
      createdAt: parseDate(json['createdAt']),
      readAt: json['readAt'] == null
          ? null
          : parseDate(json['readAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'notificationId': notificationId,
      'recipientId': recipientId,
      'senderId': senderId,
      'senderUsername': senderUsername,
      'senderAvatar': senderAvatar,
      'type': type,
      'title': title,
      'message': message,
      'targetId': targetId,
      'targetType': targetType,
      'imageUrl': imageUrl,
      'isRead': isRead,
      'isArchived': isArchived,
      'createdAt': createdAt.toIso8601String(),
      'readAt': readAt?.toIso8601String(),
    };
  }

  LivoraNotification copyWith({
    String? notificationId,
    String? recipientId,
    String? senderId,
    String? senderUsername,
    String? senderAvatar,
    String? type,
    String? title,
    String? message,
    String? targetId,
    String? targetType,
    String? imageUrl,
    bool? isRead,
    bool? isArchived,
    DateTime? createdAt,
    DateTime? readAt,
    bool clearReadAt = false,
  }) {
    return LivoraNotification(
      notificationId: notificationId ?? this.notificationId,
      recipientId: recipientId ?? this.recipientId,
      senderId: senderId ?? this.senderId,
      senderUsername: senderUsername ?? this.senderUsername,
      senderAvatar: senderAvatar ?? this.senderAvatar,
      type: type ?? this.type,
      title: title ?? this.title,
      message: message ?? this.message,
      targetId: targetId ?? this.targetId,
      targetType: targetType ?? this.targetType,
      imageUrl: imageUrl ?? this.imageUrl,
      isRead: isRead ?? this.isRead,
      isArchived: isArchived ?? this.isArchived,
      createdAt: createdAt ?? this.createdAt,
      readAt: clearReadAt ? null : readAt ?? this.readAt,
    );
  }
}
