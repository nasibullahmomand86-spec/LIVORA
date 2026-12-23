import 'package:flutter/foundation.dart';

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
  final bool isOnline;
  final bool isPrivate;
  final bool isFollowing;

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
    this.isOnline = false,
    this.isPrivate = false,
    this.isFollowing = false,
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
    bool? isOnline,
    bool? isPrivate,
    bool? isFollowing,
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
      isOnline: isOnline ?? this.isOnline,
      isPrivate: isPrivate ?? this.isPrivate,
      isFollowing: isFollowing ?? this.isFollowing,
      lastSeen: clearLastSeen ? null : lastSeen ?? this.lastSeen,
      createdAt: createdAt ?? this.createdAt,
    );
  }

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
      'isOnline': isOnline,
      'isPrivate': isPrivate,
      'isFollowing': isFollowing,
      'lastSeen': lastSeen?.toIso8601String(),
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
      isOnline: json['isOnline'] == true,
      isPrivate: json['isPrivate'] == true,
      isFollowing: json['isFollowing'] == true,
      lastSeen: json['lastSeen'] != null
          ? DateTime.tryParse(json['lastSeen'].toString())
          : null,
      createdAt: DateTime.tryParse(
            json['createdAt']?.toString() ?? '',
          ) ??
          DateTime.now(),
    );
  }

  static int _toInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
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

    return DateTime.now().difference(lastSeen!).inMinutes < 5;
  }
}
