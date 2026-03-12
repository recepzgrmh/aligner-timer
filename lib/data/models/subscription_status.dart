import 'package:hive/hive.dart';

part 'subscription_status.g.dart';

/// Model for subscription/premium status
/// 
/// Tracks whether the user has premium access and when it expires.
@HiveType(typeId: 4)
class SubscriptionStatus extends HiveObject {
  @HiveField(0)
  bool isPremium;

  @HiveField(1)
  DateTime? expiryDate;

  /// Subscription type: 'monthly', 'yearly', 'lifetime', etc.
  @HiveField(2)
  String? subscriptionType;

  @HiveField(3)
  DateTime? activatedAt;

  SubscriptionStatus({
    this.isPremium = false,
    this.expiryDate,
    this.subscriptionType,
    this.activatedAt,
  }) {
    // Validate: if isPremium is true, expiryDate should be set
    if (isPremium && expiryDate == null && subscriptionType != 'lifetime') {
      throw ArgumentError('Expiry date required for non-lifetime premium subscriptions');
    }
  }

  /// Whether the subscription is currently valid
  /// 
  /// Returns false if:
  /// - Not premium
  /// - No expiry date (unless lifetime)
  /// - Expiry date has passed
  bool get isValid {
    if (!isPremium) return false;
    if (subscriptionType == 'lifetime') return true;
    if (expiryDate == null) return false;
    return DateTime.now().isBefore(expiryDate!);
  }

  /// Days until expiry (null if not applicable)
  int? get daysUntilExpiry {
    if (!isPremium || expiryDate == null) return null;
    return expiryDate!.difference(DateTime.now()).inDays;
  }

  /// Whether subscription expires soon (within 7 days)
  bool get expiresSoon {
    final days = daysUntilExpiry;
    return days != null && days <= 7 && days >= 0;
  }

  /// Whether subscription has expired
  bool get hasExpired {
    return isPremium && !isValid;
  }

  /// Factory for free tier
  factory SubscriptionStatus.free() {
    return SubscriptionStatus(
      isPremium: false,
    );
  }

  /// Factory for premium subscription
  factory SubscriptionStatus.premium({
    required DateTime expiryDate,
    String type = 'monthly',
  }) {
    return SubscriptionStatus(
      isPremium: true,
      expiryDate: expiryDate,
      subscriptionType: type,
      activatedAt: DateTime.now(),
    );
  }

  /// Factory for lifetime subscription
  factory SubscriptionStatus.lifetime() {
    return SubscriptionStatus(
      isPremium: true,
      subscriptionType: 'lifetime',
      activatedAt: DateTime.now(),
    );
  }

  /// Create a copy with updated values
  SubscriptionStatus copyWith({
    bool? isPremium,
    DateTime? expiryDate,
    String? subscriptionType,
    DateTime? activatedAt,
  }) {
    return SubscriptionStatus(
      isPremium: isPremium ?? this.isPremium,
      expiryDate: expiryDate ?? this.expiryDate,
      subscriptionType: subscriptionType ?? this.subscriptionType,
      activatedAt: activatedAt ?? this.activatedAt,
    );
  }

  /// Extend subscription by a duration
  SubscriptionStatus extend(Duration extension) {
    if (!isPremium) {
      throw StateError('Cannot extend non-premium subscription');
    }
    
    final newExpiry = isValid
        ? expiryDate!.add(extension)
        : DateTime.now().add(extension);
    
    return copyWith(expiryDate: newExpiry);
  }

  @override
  String toString() {
    return 'SubscriptionStatus(isPremium: $isPremium, type: $subscriptionType, valid: $isValid)';
  }
}
