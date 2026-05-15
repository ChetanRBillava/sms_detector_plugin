import 'dart:async';
import 'package:flutter/services.dart';

class IncomingSms {
  final String? address;
  final String body;
  final int timestamp;
  final int partsCount;

  IncomingSms({
    required this.address,
    required this.body,
    required this.timestamp,
    required this.partsCount,
  });

  factory IncomingSms.fromMap(Map<dynamic, dynamic> map) {
    return IncomingSms(
      address: map['address'] as String?,
      body: map['body'] as String? ?? '',
      timestamp: (map['timestamp'] as num?)?.toInt() ?? 0,
      partsCount: (map['partsCount'] as num?)?.toInt() ?? 1,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'address': address,
      'body': body,
      'timestamp': timestamp,
      'partsCount': partsCount,
    };
  }
}

class SmsDetector {
  static const EventChannel _eventChannel = EventChannel(
    'sms_detector/incoming',
  );

  static const MethodChannel _methodChannel = MethodChannel(
    'sms_detector/methods',
  );

  Stream<IncomingSms> get incomingSmsStream {
    return _eventChannel.receiveBroadcastStream().map((dynamic event) {
      return IncomingSms.fromMap(Map<dynamic, dynamic>.from(event));
    });
  }

  Future<IncomingSms?> getLastSms() async {
    final result = await _methodChannel.invokeMethod<dynamic>('getLastSms');
    if (result == null) return null;
    return IncomingSms.fromMap(Map<dynamic, dynamic>.from(result));
  }

  Future<List<IncomingSms>> getSmsHistory({int? limit}) async {
    final result = await _methodChannel.invokeMethod<List<dynamic>>(
      'getSmsHistory',
      {'limit': limit},
    );
    if (result == null) return [];
    return result
        .map((e) => IncomingSms.fromMap(Map<dynamic, dynamic>.from(e)))
        .toList();
  }

  Future<bool> hasNewSms() async {
    final result = await _methodChannel.invokeMethod<bool>('hasNewSms');
    return result ?? false;
  }

  Future<void> markSmsAsRead() async {
    await _methodChannel.invokeMethod('markSmsAsRead');
  }

  Future<void> clearSmsHistory() async {
    await _methodChannel.invokeMethod('clearSmsHistory');
  }
}
