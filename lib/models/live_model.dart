class LivoraLive {
  final String liveId;
  final String hostId;
  final String hostUsername;
  final String hostAvatar;

  final String title;
  final String description;
  final String coverImageUrl;
  final String streamUrl;

  final String status;
  final String category;
  final String language;

  final int viewersCount;
  final int likesCount;
  final int commentsCount;
  final int giftsCount;

  final List<String> guestIds;
  final List<String> moderatorIds;

  final bool isPrivate;
  final bool allowComments;
  final bool allowGuests;
  final bool isRecording;

  final DateTime createdAt;
  final DateTime? startedAt;
  final DateTime? endedAt;

  const LivoraLive({
    required this.liveId,
    required this.hostId,
    required this.hostUsername,
    this.hostAvatar = '',
    this.title = '',
    this.description = '',
    this.coverImageUrl = '',
    this.streamUrl = '',
    this.status = 'scheduled',
    this.category = 'general',
    this.language = 'en',
    this.viewersCount = 0,
    this.likesCount = 0,
    this.commentsCount = 0,
    this.giftsCount = 0,
    this.guestIds = const [],
    this.moderatorIds = const [],
    this.isPrivate = false,
    this.allowComments = true,
    this.allowGuests = true,
    this.isRecording = false,
    required this.createdAt,
    this.startedAt,
    this.endedAt,
  });

  factory LivoraLive.fromJson(Map<String, dynamic> json) {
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

    return LivoraLive(
      liveId: json['liveId']?.toString() ?? '',
      hostId: json['hostId']?.toString() ?? '',
      hostUsername: json['hostUsername']?.toString() ?? '',
      hostAvatar: json['hostAvatar']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      coverImageUrl: json['coverImageUrl']?.toString() ?? '',
      streamUrl: json['streamUrl']?.toString() ?? '',
      status: json['status']?.toString() ?? 'scheduled',
      category: json['category']?.toString() ?? 'general',
      language: json['language']?.toString() ?? 'en',
      viewersCount: parseInt(json['viewersCount']),
      likesCount: parseInt(json['likesCount']),
      commentsCount: parseInt(json['commentsCount']),
      giftsCount: parseInt(json['giftsCount']),
      guestIds: parseStringList(json['guestIds']),
      moderatorIds: parseStringList(json['moderatorIds']),
      isPrivate: json['isPrivate'] == true,
      allowComments: json['allowComments'] != false,
      allowGuests: json['allowGuests'] != false,
      isRecording: json['isRecording'] == true,
      createdAt: parseDate(json['createdAt']),
      startedAt: json['startedAt'] == null
          ? null
          : parseDate(json['startedAt']),
      endedAt: json['endedAt'] == null
          ? null
          : parseDate(json['endedAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'liveId': liveId,
      'hostId': hostId,
      'hostUsername': hostUsername,
      'hostAvatar': hostAvatar,
      'title': title,
      'description': description,
      'coverImageUrl': coverImageUrl,
      'streamUrl': streamUrl,
      'status': status,
      'category': category,
      'language': language,
      'viewersCount': viewersCount,
      'likesCount': likesCount,
      'commentsCount': commentsCount,
      'giftsCount': giftsCount,
      'guestIds': guestIds,
      'moderatorIds': moderatorIds,
      'isPrivate': isPrivate,
      'allowComments': allowComments,
      'allowGuests': allowGuests,
      'isRecording': isRecording,
      'createdAt': createdAt.toIso8601String(),
      'startedAt': startedAt?.toIso8601String(),
      'endedAt': endedAt?.toIso8601String(),
    };
  }

  LivoraLive copyWith({
    String? liveId,
    String? hostId,
    String? hostUsername,
    String? hostAvatar,
    String? title,
    String? description,
    String? coverImageUrl,
    String? streamUrl,
    String? status,
    String? category,
    String? language,
    int? viewersCount,
    int? likesCount,
    int? commentsCount,
    int? giftsCount,
    List<String>? guestIds,
    List<String>? moderatorIds,
    bool? isPrivate,
    bool? allowComments,
    bool? allowGuests,
    bool? isRecording,
    DateTime? createdAt,
    DateTime? startedAt,
    bool clearStartedAt = false,
    DateTime? endedAt,
    bool clearEndedAt = false,
  }) {
    return LivoraLive(
      liveId: liveId ?? this.liveId,
      hostId: hostId ?? this.hostId,
      hostUsername: hostUsername ?? this.hostUsername,
      hostAvatar: hostAvatar ?? this.hostAvatar,
      title: title ?? this.title,
      description: description ?? this.description,
      coverImageUrl: coverImageUrl ?? this.coverImageUrl,
      streamUrl: streamUrl ?? this.streamUrl,
      status: status ?? this.status,
      category: category ?? this.category,
      language: language ?? this.language,
      viewersCount: viewersCount ?? this.viewersCount,
      likesCount: likesCount ?? this.likesCount,
      commentsCount: commentsCount ?? this.commentsCount,
      giftsCount: giftsCount ?? this.giftsCount,
      guestIds: guestIds ?? this.guestIds,
      moderatorIds: moderatorIds ?? this.moderatorIds,
      isPrivate: isPrivate ?? this.isPrivate,
      allowComments: allowComments ?? this.allowComments,
      allowGuests: allowGuests ?? this.allowGuests,
      isRecording: isRecording ?? this.isRecording,
      createdAt: createdAt ?? this.createdAt,
      startedAt: clearStartedAt
          ? null
          : startedAt ?? this.startedAt,
      endedAt: clearEndedAt
          ? null
          : endedAt ?? this.endedAt,
    );
  }
}
