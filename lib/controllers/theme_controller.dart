import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

/// Dark / light theme choice. Saved in GetStorage so the customer keeps
/// the theme they picked, even after the app restarts.
/// Dark is the default.
class ThemeController extends GetxController {
  final _storage = GetStorage();

  static const _themeKey = 'is_dark_mode';

  /// True = dark (black) theme, false = light (white) theme.
  final isDark = true.obs;

  @override
  void onInit() {
    super.onInit();
    isDark.value = _storage.read<bool>(_themeKey) ?? true;
  }

  ThemeMode get themeMode => isDark.value ? ThemeMode.dark : ThemeMode.light;

  /// Switches the theme and saves the choice.
  void toggleTheme() {
    isDark.value = !isDark.value;
    _storage.write(_themeKey, isDark.value);
    Get.changeThemeMode(themeMode);
  }
}
