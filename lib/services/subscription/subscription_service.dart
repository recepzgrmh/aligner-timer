abstract class SubscriptionService {
  Future<bool> isPremium();
  Future<void> activatePremium({required Duration duration, String type = 'monthly'});
  Future<void> deactivatePremium();
  Future<bool> restorePurchases();
  Stream<bool> get premiumStatusStream;
}
