import 'package:shared_preferences/shared_preferences.dart';

class PrefsHelper {
  static const _kUserEmail = 'user_email';
  static const _kLastCategory = 'last_category';
  static const _kLastZone = 'last_zone';

  static Future<void> saveUserEmail(String email) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kUserEmail, email.trim());
  }

  static Future<String> getUserEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_kUserEmail) ?? '';
  }

  static Future<void> saveFilters({
    required String category,
    required String zone,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kLastCategory, category);
    await prefs.setString(_kLastZone, zone);
  }

  static Future<({String category, String zone})> getFilters() async {
    final prefs = await SharedPreferences.getInstance();
    return (
      category: prefs.getString(_kLastCategory) ?? '',
      zone: prefs.getString(_kLastZone) ?? 'All',
    );
  }
}