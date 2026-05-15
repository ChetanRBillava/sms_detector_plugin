#include "include/sms_detector/sms_detector_plugin_c_api.h"

#include <flutter/plugin_registrar_windows.h>

#include "sms_detector_plugin.h"

void SmsDetectorPluginCApiRegisterWithRegistrar(
    FlutterDesktopPluginRegistrarRef registrar) {
  sms_detector::SmsDetectorPlugin::RegisterWithRegistrar(
      flutter::PluginRegistrarManager::GetInstance()
          ->GetRegistrar<flutter::PluginRegistrarWindows>(registrar));
}
