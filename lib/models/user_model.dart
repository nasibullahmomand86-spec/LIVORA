
class LivoraUser {
  final String id;
  final String username;
  final String fullName;
  final String email;
  final String bio;
  final String profileImage;
  final String coverImage;
  final String country;
  final String language;

  final int followersCount;
  final int followingCount;
  final int postsCount;

  final bool isVerified;
  final bool isPrivate;

  // وضعیت‌های مخصوص کاربر مشاهده‌کننده و حضور زنده
  final bool isFollowing;
  final bool isOnline;
  final DateTime? lastSeen;

  final DateTime createdAt;

  const LivoraUser({
    required this.id,
    required this.username,
    required this.fullName,
    this.email = '',
    this.bio = '',
    this.profileImage = '',
    this.coverImage = '',
    this.country = '',
    this.language = 'en',
    this.followersCount = 0,
    this.followingCount = 0,
    this.postsCount = 0,
    this.isVerified = false,
    this.isPrivate = false,
    this.isFollowing = false,
    this.isOnline = false,
    this.lastSeen,
    required this.createdAt,
  });

  LivoraUser copyWith({
    String? id,
    String? username,
    String? fullName,
    String? email,
    String? bio,
    String? profileImage,
    String? coverImage,
    String? country,
    String? language,
    int? followersCount,
    int? followingCount,
    int? postsCount,
    bool? isVerified,
    bool? isPrivate,
    bool? isFollowing,
    bool? isOnline,
    DateTime? lastSeen,
    bool clearLastSeen = false,
    DateTime? createdAt,
  }) {
    return LivoraUser(
      id: id ?? this.id,
      username: username ?? this.username,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      bio: bio ?? this.bio,
      profileImage: profileImage ?? this.profileImage,
      coverImage: coverImage ?? this.coverImage,
      country: country ?? this.country,
      language: language ?? this.language,
      followersCount: followersCount ?? this.followersCount,
      followingCount: followingCount ?? this.followingCount,
      postsCount: postsCount ?? this.postsCount,
      isVerified: isVerified ?? this.isVerified,
      isPrivate: isPrivate ?? this.isPrivate,
      isFollowing: isFollowing ?? this.isFollowing,
      isOnline: isOnline ?? this.isOnline,
      lastSeen: clearLastSeen ? null : lastSeen ?? this.lastSeen,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  // فقط اطلاعات اصلی پروفایل ذخیره می‌شوند.
  // وضعیت آنلاین و دنبال‌کردن در سرویس‌های جداگانه مدیریت می‌شوند.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'fullName': fullName,
      'email': email,
      'bio': bio,
      'profileImage': profileImage,
      'coverImage': coverImage,
      'country': country,
      'language': language,
      'followersCount': followersCount,
      'followingCount': followingCount,
      'postsCount': postsCount,
      'isVerified': isVerified,
      'isPrivate': isPrivate,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory LivoraUser.fromJson(Map<String, dynamic> json) {
    return LivoraUser(
      id: json['id']?.toString() ?? '',
      username: json['username']?.toString() ?? '',
      fullName: json['fullName']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      bio: json['bio']?.toString() ?? '',
      profileImage: json['profileImage']?.toString() ?? '',
      coverImage: json['coverImage']?.toString() ?? '',
      country: json['country']?.toString() ?? '',
      language: json['language']?.toString() ?? 'en',
      followersCount: _toInt(json['followersCount']),
      followingCount: _toInt(json['followingCount']),
      postsCount: _toInt(json['postsCount']),
      isVerified: json['isVerified'] == true,
      isPrivate: json['isPrivate'] == true,
      createdAt: _toDateTime(json['createdAt']) ?? DateTime.now(),
    );
  }

  static int _toInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  static DateTime? _toDateTime(dynamic value) {
    if (value is DateTime) return value;

    if (value is String) {
      return DateTime.tryParse(value);
    }

    // پشتیبانی از Timestamp بدون وابستگی مستقیم به Firebase
    try {
      final result = (value as dynamic).toDate();
      if (result is DateTime) return result;
    } catch (_) {}

    return null;
  }

  bool get hasProfileImage => profileImage.isNotEmpty;

  String get displayName =>
      fullName.isNotEmpty ? fullName : username;

  String get formattedFollowers {
    if (followersCount >= 1000000) {
      return '${(followersCount / 1000000).toStringAsFixed(1)}M';
    }

    if (followersCount >= 1000) {
      return '${(followersCount / 1000).toStringAsFixed(1)}K';
    }

    return followersCount.toString();
  }

  bool get recentlyOnline {
    if (isOnline) return true;
    if (lastSeen == null) return false;

    final difference = DateTime.now().difference(lastSeen!);

    return !difference.isNegative && difference.inMinutes < 5;
  }
}
