import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/detected_payment.dart';
import 'automation_provider.dart';

final detectionInboxProvider =
    AsyncNotifierProvider<DetectionInboxController, List<DetectedPayment>>(
      DetectionInboxController.new,
    );

final pendingPaymentCountProvider = Provider<int>((ref) {
  final inbox = ref.watch(detectionInboxProvider);

  return inbox.asData?.value.length ?? 0;
});

class DetectionInboxController extends AsyncNotifier<List<DetectedPayment>> {
  @override
  Future<List<DetectedPayment>> build() {
    return _loadPayments();
  }

  Future<List<DetectedPayment>> _loadPayments() {
    return ref.read(notificationBridgeProvider).getPendingPayments();
  }

  Future<void> refresh() async {
    state = await AsyncValue.guard(_loadPayments);
  }

  Future<void> dismiss(String id) async {
    final removed = await ref
        .read(notificationBridgeProvider)
        .removePendingPayment(id);

    if (!removed) {
      throw StateError('Unable to dismiss detected payment');
    }

    await refresh();
  }
}
