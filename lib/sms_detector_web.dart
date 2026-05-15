// In order to *not* need this ignore, consider extracting the "web" version
// of your plugin as a separate package, instead of inlining it in the same
// package as the core of your plugin.
// ignore: avoid_web_libraries_in_flutter

import 'package:flutter_web_plugins/flutter_web_plugins.dart';
import 'package:web/web.dart' as web;

import 'sms_detector_platform_interface.dart';

/// A web implementation of the SmsDetectorPlatform of the SmsDetector plugin.
class SmsDetectorWeb extends SmsDetectorPlatform {
  /// Constructs a SmsDetectorWeb
  SmsDetectorWeb();

  static void registerWith(Registrar registrar) {
    SmsDetectorPlatform.instance = SmsDetectorWeb();
  }

  /// Returns a [String] containing the version of the platform.
  @override
  Future<String?> getPlatformVersion() async {
    final version = web.window.navigator.userAgent;
    return version;
  }
}
