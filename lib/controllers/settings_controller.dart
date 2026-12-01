import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsController extends GetxController {
  final displayName = 'Pengguna MagnetFlow'.obs;
  final isDark = true.obs;
  final feedbackEntries = <String>[].obs;

  @override
  void onInit() {
    super.onInit();
    unawaited(_loadPreferences());
  }

  Future<void> _loadPreferences() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      displayName.value =
          preferences.getString('display_name') ?? displayName.value;
      isDark.value = preferences.getBool('dark_theme') ?? true;
      feedbackEntries.assignAll(preferences.getStringList('feedback') ?? []);
    } catch (error) {
      debugPrint('Preferensi tidak dapat dimuat: $error');
    }
  }

  Future<bool> updateName(String name) async {
    final value = name.trim();
    if (value.isEmpty) return false;
    try {
      final preferences = await SharedPreferences.getInstance();
      await preferences.setString('display_name', value);
      displayName.value = value;
      return true;
    } catch (error) {
      debugPrint('Nama profil tidak dapat disimpan: $error');
      Get.snackbar('Profil gagal disimpan', 'Preferensi lokal tidak tersedia.');
      return false;
    }
  }

  Future<bool> setDarkTheme(bool value) async {
    try {
      final preferences = await SharedPreferences.getInstance();
      await preferences.setBool('dark_theme', value);
      isDark.value = value;
      return true;
    } catch (error) {
      debugPrint('Preferensi tema tidak dapat disimpan: $error');
      Get.snackbar('Tema gagal disimpan', 'Preferensi lokal tidak tersedia.');
      return false;
    }
  }

  Future<bool> saveFeedback(String studentName, String message) async {
    final entry =
        '${DateTime.now().toIso8601String()}|${studentName.trim()}|${message.trim()}';
    try {
      final preferences = await SharedPreferences.getInstance();
      final entries = [entry, ...feedbackEntries];
      await preferences.setStringList('feedback', entries);
      feedbackEntries.assignAll(entries);
      return true;
    } catch (error) {
      debugPrint('Umpan balik tidak dapat disimpan: $error');
      Get.snackbar(
        'Masukan gagal disimpan',
        'Penyimpanan lokal tidak tersedia.',
      );
      return false;
    }
  }
}
