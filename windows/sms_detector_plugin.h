#ifndef FLUTTER_PLUGIN_SMS_DETECTOR_PLUGIN_H_
#define FLUTTER_PLUGIN_SMS_DETECTOR_PLUGIN_H_

#include <flutter/method_channel.h>
#include <flutter/plugin_registrar_windows.h>

#include <memory>

namespace sms_detector {

class SmsDetectorPlugin : public flutter::Plugin {
 public:
  static void RegisterWithRegistrar(flutter::PluginRegistrarWindows *registrar);

  SmsDetectorPlugin();

  virtual ~SmsDetectorPlugin();

  // Disallow copy and assign.
  SmsDetectorPlugin(const SmsDetectorPlugin&) = delete;
  SmsDetectorPlugin& operator=(const SmsDetectorPlugin&) = delete;

  // Called when a method is called on this plugin's channel from Dart.
  void HandleMethodCall(
      const flutter::MethodCall<flutter::EncodableValue> &method_call,
      std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>> result);
};

}  // namespace sms_detector

#endif  // FLUTTER_PLUGIN_SMS_DETECTOR_PLUGIN_H_
