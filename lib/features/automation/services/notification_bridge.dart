import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../models/detected_payment.dart';

class NotificationBridge {
  static const _channel = MethodChannel('com.sohampadalkar.worth/automation');

  static bool get isSupported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  Future<bool> hasNotificationAccess() async {
    if (!isSupported) return false;

    return await _channel.invokeMethod<bool>('hasNotificationAccess') ?? false;
  }

  Future<bool> isListenerConnected() async {
    if (!isSupported) return false;

    return await _channel.invokeMethod<bool>('isListenerConnected') ?? false;
  }

  Future<bool> isDetectionEnabled() async {
    if (!isSupported) return false;

    return await _channel.invokeMethod<bool>('isDetectionEnabled') ?? false;
  }

  Future<bool> openNotificationSettings() async {
    if (!isSupported) return false;

    return await _channel.invokeMethod<bool>('openNotificationSettings') ??
        false;
  }

  Future<bool> setDetectionEnabled(bool enabled) async {
    if (!isSupported) return false;

    return await _channel.invokeMethod<bool>('setDetectionEnabled', {
          'enabled': enabled,
        }) ??
        false;
  }

  Future<List<DetectedPayment>> getPendingPayments() async {
    if (!isSupported) return [];

    final result = await _channel.invokeListMethod<dynamic>(
      'getPendingPayments',
    );

    if (result == null) return [];

    return result
        .map((item) {
          return DetectedPayment.fromMap(
            Map<String, dynamic>.from(item as Map),
          );
        })
        .toList(growable: false);
  }

  Future<bool> removePendingPayment(String id) async {
    if (!isSupported) return false;

    return await _channel.invokeMethod<bool>('removePendingPayment', {
          'id': id,
        }) ??
        false;
  }
}
