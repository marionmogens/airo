import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Penyimpanan lokal. Setiap akun punya kunci sendiri supaya data tidak tercampur
/// jika beberapa orang memakai HP yang sama.
class StorageService {
  final String _key;
  StorageService(String userId) : _key = 'airo_state_v2_$userId';

  static const _guestKey = 'airo_guest_choice';

  Future<Map<String, dynamic>?> read() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_key);
      if (raw == null) return null;
      return jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  Future<void> write(Map<String, dynamic> data) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_key, jsonEncode(data));
    } catch (_) {
      // Gagal menyimpan tidak boleh menjatuhkan aplikasi.
    }
  }

  static Future<bool> readGuest() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(_guestKey) ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<void> writeGuest(bool v) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_guestKey, v);
    } catch (_) {}
  }
}
