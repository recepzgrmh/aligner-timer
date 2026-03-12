import 'package:hive/hive.dart';

part 'subscription_status.g.dart';

@HiveType(typeId: 4)
class SubscriptionStatus extends HiveObject {
  @HiveField(0)
  bool isPremium;

  @HiveField(1)
  DateTime? expiryDate;

  @HiveField(2)
  String? subscriptionType; // 'monthly', 'yearly', vb.

  SubscriptionStatus({
    this.isPremium = false,
    this.expiryDate,
    this.subscriptionType,
  });

  bool get isValid {
    if (!isPremium) return false;
    if (expiryDate == null) return false;
    return DateTime.now().isBefore(expiryDate!);
  }

  factory SubscriptionStatus.free() {
    return SubscriptionStatus(
      isPremium: false,
    );
  }

  factory SubscriptionStatus.premium({
    required DateTime expiryDate,
    String type = 'monthly',
  }) {
    return SubscriptionStatus(
      isPremium: true,
      expiryDate: expiryDate,
      subscriptionType: type,
    );
  }
}
