#include "include/freya/freya_plugin_c_api.h"

#include <flutter/plugin_registrar_windows.h>

#include "freya_plugin.h"

void FreyaPluginCApiRegisterWithRegistrar(
    FlutterDesktopPluginRegistrarRef registrar) {
  freya::FreyaPlugin::RegisterWithRegistrar(
      flutter::PluginRegistrarManager::GetInstance()
          ->GetRegistrar<flutter::PluginRegistrarWindows>(registrar));
}
