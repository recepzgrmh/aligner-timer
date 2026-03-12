abstract class SubscriptionService {
  Future<bool> isPremium();
  Future<void> activatePremium({required Duration duration, String type = 'monthly'});
  Future<void> deactivatePremium();
  Stream<bool> get premiumStatusStream;
}
