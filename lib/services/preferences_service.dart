import 'package:shared_preferences/shared_preferences.dart';

/// Service for handling SharedPreferences with error handling
class PreferencesService {
  static SharedPreferences? _prefs;
  static bool _initialized = false;

  /// Initialize SharedPreferences
  static Future<bool> initialize() async {
    if (_initialized) return true;
    
    try {
      _prefs = await SharedPreferences.getInstance();
      _initialized = true;
      return true;
    } catch (e) {
      print('Failed to initialize SharedPreferences: $e');
      return false;
    }
  }

  /// Get a boolean value
  static Future<bool?> getBool(String key) async {
    if (!await initialize()) return null;
    
    try {
      return _prefs?.getBool(key);
    } catch (e) {
      print('Failed to get bool for key $key: $e');
      return null;
    }
  }

  /// Set a boolean value
  static Future<bool> setBool(String key, bool value) async {
    if (!await initialize()) return false;
    
    try {
      return await _prefs?.setBool(key, value) ?? false;
    } catch (e) {
      print('Failed to set bool for key $key: $e');
      return false;
    }
  }

  /// Get a string value
  static Future<String?> getString(String key) async {
    if (!await initialize()) return null;
    
    try {
      return _prefs?.getString(key);
    } catch (e) {
      print('Failed to get string for key $key: $e');
      return null;
    }
  }

  /// Set a string value
  static Future<bool> setString(String key, String value) async {
    if (!await initialize()) return false;
    
    try {
      return await _prefs?.setString(key, value) ?? false;
    } catch (e) {
      print('Failed to set string for key $key: $e');
      return false;
    }
  }

  /// Get an integer value
  static Future<int?> getInt(String key) async {
    if (!await initialize()) return null;
    
    try {
      return _prefs?.getInt(key);
    } catch (e) {
      print('Failed to get int for key $key: $e');
      return null;
    }
  }

  /// Set an integer value
  static Future<bool> setInt(String key, int value) async {
    if (!await initialize()) return false;
    
    try {
      return await _prefs?.setInt(key, value) ?? false;
    } catch (e) {
      print('Failed to set int for key $key: $e');
      return false;
    }
  }

  /// Remove a value
  static Future<bool> remove(String key) async {
    if (!await initialize()) return false;
    
    try {
      return await _prefs?.remove(key) ?? false;
    } catch (e) {
      print('Failed to remove key $key: $e');
      return false;
    }
  }

  /// Clear all preferences
  static Future<bool> clear() async {
    if (!await initialize()) return false;
    
    try {
      return await _prefs?.clear() ?? false;
    } catch (e) {
      print('Failed to clear preferences: $e');
      return false;
    }
  }

  /// Check if a key exists
  static Future<bool> containsKey(String key) async {
    if (!await initialize()) return false;
    
    try {
      return _prefs?.containsKey(key) ?? false;
    } catch (e) {
      print('Failed to check key $key: $e');
      return false;
    }
  }
}
