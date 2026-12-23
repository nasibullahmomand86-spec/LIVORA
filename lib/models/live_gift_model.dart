class LivoraLiveGift {
  final String giftId;
  final String liveId;
  final String senderId;
  final String receiverId;

  final String giftName;
  final String giftImageUrl;
  final String animationUrl;
  final String category;

  final int quantity;
  final int coinPrice;
  final int totalCoins;

  final String message;
  final bool isAnimated;
  final bool isSpecial;

  final DateTime createdAt;

  const LivoraLiveGift({
    required this.giftId,
    required this.liveId,
    required this.senderId,
    required this.receiverId,
    required this.giftName,
    this.giftImageUrl = '',
    this.animationUrl = '',
    this.category = 'basic',
    this.quantity = 1,
    this.coinPrice = 0,
    this.totalCoins = 0,
    this.message = '',
    this.isAnimated = true,
    this.isSpecial = false,
    required this.createdAt,
  });

  factory LivoraLiveGift.fromJson(Map<String, dynamic> json) {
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

    return LivoraLiveGift(
      giftId: json['giftId']?.toString() ?? '',
      liveId: json['liveId']?.toString() ?? '',
      senderId: json['senderId']?.toString() ?? '',
      receiverId: json['receiverId']?.toString() ?? '',
      giftName: json['giftName']?.toString() ?? '',
      giftImageUrl: json['giftImageUrl']?.toString() ?? '',
      animationUrl: json['animationUrl']?.toString() ?? '',
      category: json['category']?.toString() ?? 'basic',
      quantity: parseInt(json['quantity']),
      coinPrice: parseInt(json['coinPrice']),
      totalCoins: parseInt(json['totalCoins']),
      message: json['message']?.toString() ?? '',
      isAnimated: json['isAnimated'] != false,
      isSpecial: json['isSpecial'] == true,
      createdAt: parseDate(json['createdAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'giftId': giftId,
      'liveId': liveId,
      'senderId': senderId,
      'receiverId': receiverId,
      'giftName': giftName,
      'giftImageUrl': giftImageUrl,
      'animationUrl': animationUrl,
      'category': category,
      'quantity': quantity,
      'coinPrice': coinPrice,
      'totalCoins': totalCoins,
      'message': message,
      'isAnimated': isAnimated,
      'isSpecial': isSpecial,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  LivoraLiveGift copyWith({
    String? giftId,
    String? liveId,
    String? senderId,
    String? receiverId,
    String? giftName,
    String? giftImageUrl,
    String? animationUrl,
    String? category,
    int? quantity,
    int? coinPrice,
    int? totalCoins,
    String? message,
    bool? isAnimated,
    bool? isSpecial,
    DateTime? createdAt,
  }) {
    return LivoraLiveGift(
      giftId: giftId ?? this.giftId,
      liveId: liveId ?? this.liveId,
      senderId: senderId ?? this.senderId,
      receiverId: receiverId ?? this.receiverId,
      giftName: giftName ?? this.giftName,
      giftImageUrl: giftImageUrl ?? this.giftImageUrl,
      animationUrl: animationUrl ?? this.animationUrl,
      category: category ?? this.category,
      quantity: quantity ?? this.quantity,
      coinPrice: coinPrice ?? this.coinPrice,
      totalCoins: totalCoins ?? this.totalCoins,
      message: message ?? this.message,
      isAnimated: isAnimated ?? this.isAnimated,
      isSpecial: isSpecial ?? this.isSpecial,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
