import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/local_storage_repository.dart';

final isPremiumProvider = FutureProvider<bool>((ref) async {
  final localStorage = ref.watch(localStorageRepositoryProvider);
  final status = await localStorage.getSubscriptionStatus();
  return status.isValid;
});
