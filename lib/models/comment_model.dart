class LivoraComment {
  final String commentId;
  final String postId;
  final String userId;
  final String username;
  final String userAvatar;
  final String text;

  final String? parentCommentId;
  final List<String> mentionedUserIds;

  final int likesCount;
  final int repliesCount;

  final bool isLiked;
  final bool isEdited;
  final bool isPinned;

  final DateTime createdAt;
  final DateTime? updatedAt;

  const LivoraComment({
    required this.commentId,
    required this.postId,
    required this.userId,
    required this.username,
    this.userAvatar = '',
    required this.text,
    this.parentCommentId,
    this.mentionedUserIds = const [],
    this.likesCount = 0,
    this.repliesCount = 0,
    this.isLiked = false,
    this.isEdited = false,
    this.isPinned = false,
    required this.createdAt,
    this.updatedAt,
  });

  factory LivoraComment.fromJson(Map<String, dynamic> json) {
    DateTime parseDate(dynamic value) {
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

    return LivoraComment(
      commentId: json['commentId']?.toString() ?? '',
      postId: json['postId']?.toString() ?? '',
      userId: json['userId']?.toString() ?? '',
      username: json['username']?.toString() ?? '',
      userAvatar: json['userAvatar']?.toString() ?? '',
      text: json['text']?.toString() ?? '',
      parentCommentId: json['parentCommentId']?.toString(),
      mentionedUserIds: json['mentionedUserIds'] is List
          ? (json['mentionedUserIds'] as List)
              .map((item) => item.toString())
              .toList()
          : [],
      likesCount: parseInt(json['likesCount']),
      repliesCount: parseInt(json['repliesCount']),
      isLiked: json['isLiked'] == true,
      isEdited: json['isEdited'] == true,
      isPinned: json['isPinned'] == true,
      createdAt: parseDate(json['createdAt']),
      updatedAt: json['updatedAt'] == null
          ? null
          : parseDate(json['updatedAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'commentId': commentId,
      'postId': postId,
      'userId': userId,
      'username': username,
      'userAvatar': userAvatar,
      'text': text,
      'parentCommentId': parentCommentId,
      'mentionedUserIds': mentionedUserIds,
      'likesCount': likesCount,
      'repliesCount': repliesCount,
      'isLiked': isLiked,
      'isEdited': isEdited,
      'isPinned': isPinned,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  LivoraComment copyWith({
    String? commentId,
    String? postId,
    String? userId,
    String? username,
    String? userAvatar,
    String? text,
    String? parentCommentId,
    List<String>? mentionedUserIds,
    int? likesCount,
    int? repliesCount,
    bool? isLiked,
    bool? isEdited,
    bool? isPinned,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return LivoraComment(
      commentId: commentId ?? this.commentId,
      postId: postId ?? this.postId,
      userId: userId ?? this.userId,
      username: username ?? this.username,
      userAvatar: userAvatar ?? this.userAvatar,
      text: text ?? this.text,
      parentCommentId: parentCommentId ?? this.parentCommentId,
      mentionedUserIds: mentionedUserIds ?? this.mentionedUserIds,
      likesCount: likesCount ?? this.likesCount,
      repliesCount: repliesCount ?? this.repliesCount,
      isLiked: isLiked ?? this.isLiked,
      isEdited: isEdited ?? this.isEdited,
      isPinned: isPinned ?? this.isPinned,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
