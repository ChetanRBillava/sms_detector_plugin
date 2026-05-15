import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'sms_detector_platform_interface.dart';

/// An implementation of [SmsDetectorPlatform] that uses method channels.
class MethodChannelSmsDetector extends SmsDetectorPlatform {
  /// The method channel used to interact with the native platform.
  @visibleForTesting
  final methodChannel = const MethodChannel('sms_detector');

  @override
  Future<String?> getPlatformVersion() async {
    final version = await methodChannel.invokeMethod<String>('getPlatformVersion');
    return version;
  }
}
