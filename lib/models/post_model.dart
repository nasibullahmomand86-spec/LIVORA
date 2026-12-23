class LivoraPost {
  final String postId;
  final String userId;
  final String username;
  final String userAvatar;
  final String caption;
  final List<String> mediaUrls;
  final String mediaType;
  final List<String> hashtags;
  final String location;

  final int likesCount;
  final int commentsCount;
  final int sharesCount;
  final int savesCount;

  final bool isLiked;
  final bool isSaved;
  final bool isPinned;
  final bool isSponsored;

  final String visibility;
  final DateTime createdAt;
  final DateTime? updatedAt;

  const LivoraPost({
    required this.postId,
    required this.userId,
    required this.username,
    this.userAvatar = '',
    this.caption = '',
    this.mediaUrls = const [],
    this.mediaType = 'text',
    this.hashtags = const [],
    this.location = '',
    this.likesCount = 0,
    this.commentsCount = 0,
    this.sharesCount = 0,
    this.savesCount = 0,
    this.isLiked = false,
    this.isSaved = false,
    this.isPinned = false,
    this.isSponsored = false,
    this.visibility = 'public',
    required this.createdAt,
    this.updatedAt,
  });

  factory LivoraPost.fromJson(Map<String, dynamic> json) {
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

    List<String> parseStringList(dynamic value) {
      if (value is List) {
        return value.map((item) => item.toString()).toList();
      }
      return [];
    }

    return LivoraPost(
      postId: json['postId']?.toString() ?? '',
      userId: json['userId']?.toString() ?? '',
      username: json['username']?.toString() ?? '',
      userAvatar: json['userAvatar']?.toString() ?? '',
      caption: json['caption']?.toString() ?? '',
      mediaUrls: parseStringList(json['mediaUrls']),
      mediaType: json['mediaType']?.toString() ?? 'text',
      hashtags: parseStringList(json['hashtags']),
      location: json['location']?.toString() ?? '',
      likesCount: parseInt(json['likesCount']),
      commentsCount: parseInt(json['commentsCount']),
      sharesCount: parseInt(json['sharesCount']),
      savesCount: parseInt(json['savesCount']),
      isLiked: json['isLiked'] == true,
      isSaved: json['isSaved'] == true,
      isPinned: json['isPinned'] == true,
      isSponsored: json['isSponsored'] == true,
      visibility: json['visibility']?.toString() ?? 'public',
      createdAt: parseDate(json['createdAt']),
      updatedAt: json['updatedAt'] == null
          ? null
          : parseDate(json['updatedAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'postId': postId,
      'userId': userId,
      'username': username,
      'userAvatar': userAvatar,
      'caption': caption,
      'mediaUrls': mediaUrls,
      'mediaType': mediaType,
      'hashtags': hashtags,
      'location': location,
      'likesCount': likesCount,
      'commentsCount': commentsCount,
      'sharesCount': sharesCount,
      'savesCount': savesCount,
      'isLiked': isLiked,
      'isSaved': isSaved,
      'isPinned': isPinned,
      'isSponsored': isSponsored,
      'visibility': visibility,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  LivoraPost copyWith({
    String? postId,
    String? userId,
    String? username,
    String? userAvatar,
    String? caption,
    List<String>? mediaUrls,
    String? mediaType,
    List<String>? hashtags,
    String? location,
    int? likesCount,
    int? commentsCount,
    int? sharesCount,
    int? savesCount,
    bool? isLiked,
    bool? isSaved,
    bool? isPinned,
    bool? isSponsored,
    String? visibility,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool clearUpdatedAt = false,
  }) {
    return LivoraPost(
      postId: postId ?? this.postId,
      userId: userId ?? this.userId,
      username: username ?? this.username,
      userAvatar: userAvatar ?? this.userAvatar,
      caption: caption ?? this.caption,
      mediaUrls: mediaUrls ?? this.mediaUrls,
      mediaType: mediaType ?? this.mediaType,
      hashtags: hashtags ?? this.hashtags,
      location: location ?? this.location,
      likesCount: likesCount ?? this.likesCount,
      commentsCount: commentsCount ?? this.commentsCount,
      sharesCount: sharesCount ?? this.sharesCount,
      savesCount: savesCount ?? this.savesCount,
      isLiked: isLiked ?? this.isLiked,
      isSaved: isSaved ?? this.isSaved,
      isPinned: isPinned ?? this.isPinned,
      isSponsored: isSponsored ?? this.isSponsored,
      visibility: visibility ?? this.visibility,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: clearUpdatedAt ? null : updatedAt ?? this.updatedAt,
    );
  }
}
