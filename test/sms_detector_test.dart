import 'package:flutter_test/flutter_test.dart';
import 'package:sms_detector/sms_detector.dart';
import 'package:sms_detector/sms_detector_platform_interface.dart';
import 'package:sms_detector/sms_detector_method_channel.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

class MockSmsDetectorPlatform
    with MockPlatformInterfaceMixin
    implements SmsDetectorPlatform {
  @override
  Future<String?> getPlatformVersion() => Future.value('42');
}

void main() {
  final SmsDetectorPlatform initialPlatform = SmsDetectorPlatform.instance;

  test('$MethodChannelSmsDetector is the default instance', () {
    expect(initialPlatform, isInstanceOf<MethodChannelSmsDetector>());
  });
}
