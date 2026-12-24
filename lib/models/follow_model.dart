
import 'package:cloud_firestore/cloud_firestore.dart';

class LivoraFollow {
  final String followId;
  final String followerId;
  final String followingId;
  final String status;

  final bool isMutual;
  final bool isCloseFriend;
  final bool isFavorite;
  final bool isNotified;
  final bool isRestricted;

  final DateTime createdAt;
  final DateTime? acceptedAt;

  const LivoraFollow({
    required this.followId,
    required this.followerId,
    required this.followingId,
    this.status = 'accepted',
    this.isMutual = false,
    this.isCloseFriend = false,
    this.isFavorite = false,
    this.isNotified = false,
    this.isRestricted = false,
    required this.createdAt,
    this.acceptedAt,
  });

  factory LivoraFollow.fromJson(Map<String, dynamic> json) {
    DateTime parseDate(dynamic value) {
      if (value is Timestamp) return value.toDate();
      if (value is DateTime) return value;
      if (value is String) {
        return DateTime.tryParse(value) ?? DateTime.now();
      }
      return DateTime.now();
    }

    return LivoraFollow(
      followId: json['followId']?.toString() ?? '',
      followerId: json['followerId']?.toString() ?? '',
      followingId: json['followingId']?.toString() ?? '',
      status: json['status']?.toString() ?? 'accepted',
      isMutual: json['isMutual'] == true,
      isCloseFriend: json['isCloseFriend'] == true,
      isFavorite: json['isFavorite'] == true,
      isNotified: json['isNotified'] == true,
      isRestricted: json['isRestricted'] == true,
      createdAt: parseDate(json['createdAt']),
      acceptedAt: json['acceptedAt'] == null
          ? null
          : parseDate(json['acceptedAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'followId': followId,
      'followerId': followerId,
      'followingId': followingId,
      'status': status,
      'isMutual': isMutual,
      'isCloseFriend': isCloseFriend,
      'isFavorite': isFavorite,
      'isNotified': isNotified,
      'isRestricted': isRestricted,
      'createdAt': Timestamp.fromDate(createdAt),
      'acceptedAt':
          acceptedAt == null ? null : Timestamp.fromDate(acceptedAt!),
    };
  }

  LivoraFollow copyWith({
    String? followId,
    String? followerId,
    String? followingId,
    String? status,
    bool? isMutual,
    bool? isCloseFriend,
    bool? isFavorite,
    bool? isNotified,
    bool? isRestricted,
    DateTime? createdAt,
    DateTime? acceptedAt,
    bool clearAcceptedAt = false,
  }) {
    return LivoraFollow(
      followId: followId ?? this.followId,
      followerId: followerId ?? this.followerId,
      followingId: followingId ?? this.followingId,
      status: status ?? this.status,
      isMutual: isMutual ?? this.isMutual,
      isCloseFriend: isCloseFriend ?? this.isCloseFriend,
      isFavorite: isFavorite ?? this.isFavorite,
      isNotified: isNotified ?? this.isNotified,
      isRestricted: isRestricted ?? this.isRestricted,
      createdAt: createdAt ?? this.createdAt,
      acceptedAt: clearAcceptedAt ? null : acceptedAt ?? this.acceptedAt,
    );
  }
}
