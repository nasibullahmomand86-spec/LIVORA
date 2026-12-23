class LivoraStory {
  final String storyId;
  final String userId;
  final String username;
  final String userAvatar;

  final String mediaUrl;
  final String thumbnailUrl;
  final String mediaType;

  final String caption;
  final String musicTitle;
  final String musicArtist;
  final String musicUrl;
  final String location;

  final List<String> viewersIds;
  final List<String> reactionsIds;

  final int viewersCount;
  final int reactionsCount;

  final bool isCloseFriends;
  final bool isArchived;
  final bool isHighlight;
  final bool isMuted;

  final DateTime createdAt;
  final DateTime expiresAt;

  const LivoraStory({
    required this.storyId,
    required this.userId,
    required this.username,
    this.userAvatar = '',
    this.mediaUrl = '',
    this.thumbnailUrl = '',
    this.mediaType = 'image',
    this.caption = '',
    this.musicTitle = '',
    this.musicArtist = '',
    this.musicUrl = '',
    this.location = '',
    this.viewersIds = const [],
    this.reactionsIds = const [],
    this.viewersCount = 0,
    this.reactionsCount = 0,
    this.isCloseFriends = false,
    this.isArchived = false,
    this.isHighlight = false,
    this.isMuted = false,
    required this.createdAt,
    required this.expiresAt,
  });

  factory LivoraStory.fromJson(Map<String, dynamic> json) {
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

    return LivoraStory(
      storyId: json['storyId']?.toString() ?? '',
      userId: json['userId']?.toString() ?? '',
      username: json['username']?.toString() ?? '',
      userAvatar: json['userAvatar']?.toString() ?? '',
      mediaUrl: json['mediaUrl']?.toString() ?? '',
      thumbnailUrl: json['thumbnailUrl']?.toString() ?? '',
      mediaType: json['mediaType']?.toString() ?? 'image',
      caption: json['caption']?.toString() ?? '',
      musicTitle: json['musicTitle']?.toString() ?? '',
      musicArtist: json['musicArtist']?.toString() ?? '',
      musicUrl: json['musicUrl']?.toString() ?? '',
      location: json['location']?.toString() ?? '',
      viewersIds: parseStringList(json['viewersIds']),
      reactionsIds: parseStringList(json['reactionsIds']),
      viewersCount: parseInt(json['viewersCount']),
      reactionsCount: parseInt(json['reactionsCount']),
      isCloseFriends: json['isCloseFriends'] == true,
      isArchived: json['isArchived'] == true,
      isHighlight: json['isHighlight'] == true,
      isMuted: json['isMuted'] == true,
      createdAt: parseDate(json['createdAt']),
      expiresAt: parseDate(json['expiresAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'storyId': storyId,
      'userId': userId,
      'username': username,
      'userAvatar': userAvatar,
      'mediaUrl': mediaUrl,
      'thumbnailUrl': thumbnailUrl,
      'mediaType': mediaType,
      'caption': caption,
      'musicTitle': musicTitle,
      'musicArtist': musicArtist,
      'musicUrl': musicUrl,
      'location': location,
      'viewersIds': viewersIds,
      'reactionsIds': reactionsIds,
      'viewersCount': viewersCount,
      'reactionsCount': reactionsCount,
      'isCloseFriends': isCloseFriends,
      'isArchived': isArchived,
      'isHighlight': isHighlight,
      'isMuted': isMuted,
      'createdAt': createdAt.toIso8601String(),
      'expiresAt': expiresAt.toIso8601String(),
    };
  }

  LivoraStory copyWith({
    String? storyId,
    String? userId,
    String? username,
    String? userAvatar,
    String? mediaUrl,
    String? thumbnailUrl,
    String? mediaType,
    String? caption,
    String? musicTitle,
    String? musicArtist,
    String? musicUrl,
    String? location,
    List<String>? viewersIds,
    List<String>? reactionsIds,
    int? viewersCount,
    int? reactionsCount,
    bool? isCloseFriends,
    bool? isArchived,
    bool? isHighlight,
    bool? isMuted,
    DateTime? createdAt,
    DateTime? expiresAt,
  }) {
    return LivoraStory(
      storyId: storyId ?? this.storyId,
      userId: userId ?? this.userId,
      username: username ?? this.username,
      userAvatar: userAvatar ?? this.userAvatar,
      mediaUrl: mediaUrl ?? this.mediaUrl,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      mediaType: mediaType ?? this.mediaType,
      caption: caption ?? this.caption,
      musicTitle: musicTitle ?? this.musicTitle,
      musicArtist: musicArtist ?? this.musicArtist,
      musicUrl: musicUrl ?? this.musicUrl,
      location: location ?? this.location,
      viewersIds: viewersIds ?? this.viewersIds,
      reactionsIds: reactionsIds ?? this.reactionsIds,
      viewersCount: viewersCount ?? this.viewersCount,
      reactionsCount: reactionsCount ?? this.reactionsCount,
      isCloseFriends: isCloseFriends ?? this.isCloseFriends,
      isArchived: isArchived ?? this.isArchived,
      isHighlight: isHighlight ?? this.isHighlight,
      isMuted: isMuted ?? this.isMuted,
      createdAt: createdAt ?? this.createdAt,
      expiresAt: expiresAt ?? this.expiresAt,
    );
  }

  bool get isExpired => DateTime.now().isAfter(expiresAt);

  Duration get remainingTime {
    final difference = expiresAt.difference(DateTime.now());
    return difference.isNegative ? Duration.zero : difference;
  }
}
