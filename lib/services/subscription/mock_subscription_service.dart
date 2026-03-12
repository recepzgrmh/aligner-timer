import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/subscription_status.dart';
import '../../data/repositories/local_storage_repository.dart';
import 'subscription_service.dart';

final subscriptionServiceProvider = Provider<SubscriptionService>((ref) {
  final localStorage = ref.watch(localStorageRepositoryProvider);
  return MockSubscriptionService(localStorage);
});

class MockSubscriptionService implements SubscriptionService {
  final LocalStorageRepository _localStorage;
  final StreamController<bool> _premiumController = StreamController<bool>.broadcast();

  MockSubscriptionService(this._localStorage);

  @override
  Future<bool> isPremium() async {
    final status = await _localStorage.getSubscriptionStatus();
    return status.isValid;
  }

  @override
  Future<void> activatePremium({required Duration duration, String type = 'monthly'}) async {
    final expiryDate = DateTime.now().add(duration);
    final status = SubscriptionStatus.premium(
      expiryDate: expiryDate,
      type: type,
    );
    await _localStorage.saveSubscriptionStatus(status);
    _premiumController.add(true);
  }

  @override
  Future<void> deactivatePremium() async {
    final status = SubscriptionStatus.free();
    await _localStorage.saveSubscriptionStatus(status);
    _premiumController.add(false);
  }

  @override
  Future<bool> restorePurchases() async {
    // Mock implementation - check if there's a valid subscription in storage
    final status = await _localStorage.getSubscriptionStatus();
    final isValid = status.isValid;
    _premiumController.add(isValid);
    return isValid;
  }

  @override
  Stream<bool> get premiumStatusStream => _premiumController.stream;
}
