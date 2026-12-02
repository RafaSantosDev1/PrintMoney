import 'package:shared_preferences/shared_preferences.dart';

/// Persistence contract for lightweight local settings (theme & language)
/// so user choices survive app restarts even before backend sync finishes.
abstract interface class LocalPreferencesStorage {
  Future<String?> readString(String key);
  Future<void> writeString(String key, String value);
}

class SharedPreferencesStorage implements LocalPreferencesStorage {
  const SharedPreferencesStorage();

  @override
  Future<String?> readString(String key) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(key);
  }

  @override
  Future<void> writeString(String key, String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, value);
  }
}

class MemoryPreferencesStorage implements LocalPreferencesStorage {
  final Map<String, String> _store = <String, String>{};

  @override
  Future<String?> readString(String key) async => _store[key];

  @override
  Future<void> writeString(String key, String value) async {
    _store[key] = value;
  }
}
