import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/notification_bridge.dart';

final notificationBridgeProvider = Provider<NotificationBridge>((ref) {
  return NotificationBridge();
});

class AutomationStatus {
  const AutomationStatus({
    required this.isSupported,
    required this.hasPermission,
    required this.isConnected,
    required this.isEnabled,
  });

  final bool isSupported;
  final bool hasPermission;
  final bool isConnected;
  final bool isEnabled;

  bool get isActive => isSupported && hasPermission && isConnected && isEnabled;
}

final automationProvider =
    AsyncNotifierProvider<AutomationController, AutomationStatus>(
      AutomationController.new,
    );

class AutomationController extends AsyncNotifier<AutomationStatus> {
  NotificationBridge get _bridge => ref.read(notificationBridgeProvider);

  @override
  Future<AutomationStatus> build() async {
    return _loadStatus();
  }

  Future<AutomationStatus> _loadStatus() async {
    if (!NotificationBridge.isSupported) {
      return const AutomationStatus(
        isSupported: false,
        hasPermission: false,
        isConnected: false,
        isEnabled: false,
      );
    }

    final hasPermission = await _bridge.hasNotificationAccess();
    final isConnected = await _bridge.isListenerConnected();
    final isEnabled = await _bridge.isDetectionEnabled();

    return AutomationStatus(
      isSupported: true,
      hasPermission: hasPermission,
      isConnected: isConnected,
      isEnabled: isEnabled,
    );
  }

  Future<void> refresh() async {
    state = await AsyncValue.guard(_loadStatus);
  }

  Future<void> openPermissionSettings() async {
    await _bridge.openNotificationSettings();
  }

  Future<void> setEnabled(bool enabled) async {
    state = const AsyncLoading();

    state = await AsyncValue.guard(() async {
      await _bridge.setDetectionEnabled(enabled);
      return _loadStatus();
    });
  }
}
