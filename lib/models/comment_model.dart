class LivoraComment {
  final String commentId;
  final String postId;
  final String userId;
  final String username;
  final String userAvatar;
  final String text;
  final DateTime createdAt;

  final String? parentCommentId;
  final int likesCount;
  final bool isLiked;
  final DateTime? updatedAt;

  const LivoraComment({
    required this.commentId,
    required this.postId,
    required this.userId,
    required this.username,
    required this.userAvatar,
    required this.text,
    required this.createdAt,
    this.parentCommentId,
    this.likesCount = 0,
    this.isLiked = false,
    this.updatedAt,
  });

  LivoraComment copyWith({
    String? commentId,
    String? postId,
    String? userId,
    String? username,
    String? userAvatar,
    String? text,
    DateTime? createdAt,
    String? parentCommentId,
    bool clearParentCommentId = false,
    int? likesCount,
    bool? isLiked,
    DateTime? updatedAt,
    bool clearUpdatedAt = false,
  }) {
    return LivoraComment(
      commentId: commentId ?? this.commentId,
      postId: postId ?? this.postId,
      userId: userId ?? this.userId,
      username: username ?? this.username,
      userAvatar: userAvatar ?? this.userAvatar,
      text: text ?? this.text,
      createdAt: createdAt ?? this.createdAt,
      parentCommentId: clearParentCommentId
          ? null
          : parentCommentId ?? this.parentCommentId,
      likesCount: likesCount ?? this.likesCount,
      isLiked: isLiked ?? this.isLiked,
      updatedAt: clearUpdatedAt
          ? null
          : updatedAt ?? this.updatedAt,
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
      'createdAt': createdAt.toIso8601String(),
      'parentCommentId': parentCommentId,
      'likesCount': likesCount,
      'isLiked': isLiked,
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  factory LivoraComment.fromJson(Map<String, dynamic> json) {
    return LivoraComment(
      commentId: json['commentId'] as String,
      postId: json['postId'] as String,
      userId: json['userId'] as String,
      username: json['username'] as String,
      userAvatar: json['userAvatar'] as String,
      text: json['text'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      parentCommentId: json['parentCommentId'] as String?,
      likesCount: json['likesCount'] as int? ?? 0,
      isLiked: json['isLiked'] as bool? ?? false,
      updatedAt: json['updatedAt'] == null
          ? null
          : DateTime.parse(json['updatedAt'] as String),
    );
  }
}
