import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class LocalStorageService {
  static const String _userProfileKey = 'userProfile';
  static const String _userActionsKey = 'userActions';
  static const String _notificationsKey = 'userNotifications';

  // Exercise 1: Save and retrieve user profile JSON
  static Future<void> saveUserProfile(Map<String, dynamic> profile) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userProfileKey, jsonEncode(profile));
  }

  static Future?> getUserProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final profileString = prefs.getString(_userProfileKey);
    if (profileString == null) return null;
    return jsonDecode(profileString) as Map<String, dynamic>;
  }

  // Exercise 2: Save and retrieve user actions (lab example key: 'userActions')
  static Future<void> saveUserAction(String action) async {
    final prefs = await SharedPreferences.getInstance();
    final actions = prefs.getStringList(_userActionsKey) ?? [];
    actions.add(action);
    await prefs.setStringList(_userActionsKey, actions);
  }

  static Future<List<String>> getUserActions() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_userActionsKey) ?? [];
  }

  // Exercise 2: Save and retrieve notifications
  static Future<void> saveNotification(String note) async {
    final prefs = await SharedPreferences.getInstance();
    final notes = prefs.getStringList(_notificationsKey) ?? [];
    notes.add(note);
    await prefs.setStringList(_notificationsKey, notes);
  }

  static Future<List<String>> getNotifications() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_notificationsKey) ?? [];
  }
}