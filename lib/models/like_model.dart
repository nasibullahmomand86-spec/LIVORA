class LivoraLike {
  final String likeId;
  final String userId;
  final String targetId;
  final String targetType;

  final String reactionType;

  final DateTime createdAt;

  const LivoraLike({
    required this.likeId,
    required this.userId,
    required this.targetId,
    this.targetType = 'post',
    this.reactionType = 'like',
    required this.createdAt,
  });

  factory LivoraLike.fromJson(Map<String, dynamic> json) {
    DateTime parseDate(dynamic value) {
      if (value is DateTime) return value;

      if (value is String) {
        return DateTime.tryParse(value) ?? DateTime.now();
      }

      return DateTime.now();
    }

    return LivoraLike(
      likeId: json['likeId']?.toString() ?? '',
      userId: json['userId']?.toString() ?? '',
      targetId: json['targetId']?.toString() ?? '',
      targetType: json['targetType']?.toString() ?? 'post',
      reactionType: json['reactionType']?.toString() ?? 'like',
      createdAt: parseDate(json['createdAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'likeId': likeId,
      'userId': userId,
      'targetId': targetId,
      'targetType': targetType,
      'reactionType': reactionType,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  LivoraLike copyWith({
    String? likeId,
    String? userId,
    String? targetId,
    String? targetType,
    String? reactionType,
    DateTime? createdAt,
  }) {
    return LivoraLike(
      likeId: likeId ?? this.likeId,
      userId: userId ?? this.userId,
      targetId: targetId ?? this.targetId,
      targetType: targetType ?? this.targetType,
      reactionType: reactionType ?? this.reactionType,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
