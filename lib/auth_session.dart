import 'package:shared_preferences/shared_preferences.dart';

/// Menyimpan preferensi "Ingat saya" (hanya nomor WA, bukan password).
/// Status login sebenarnya dipegang oleh Firebase Authentication.
class AuthSession {
  static const String _keyRemember = 'remember_me';
  static const String _keyPhone = 'saved_phone';

  static Future<bool> isRemembered() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyRemember) ?? false;
  }

  static Future<String?> loadPhone() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(_keyRemember) != true) return null;
    return prefs.getString(_keyPhone);
  }

  static Future<void> savePhone(String phone) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyRemember, true);
    await prefs.setString(_keyPhone, phone);
  }

  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyRemember);
    await prefs.remove(_keyPhone);
  }
}
