import 'package:shared_preferences/shared_preferences.dart';

/// Persists the user's saved city list using [SharedPreferences].
///
/// The list is stored as a JSON string list under [_key] and
/// survives app restarts.
class CityRepository {
  static const _key = 'saved_cities';
  final SharedPreferences _prefs;

  CityRepository(this._prefs);

  /// Returns the saved city list, or an empty list if none exist yet.
  List<String> getCities() => _prefs.getStringList(_key) ?? [];

  /// Persists [cities] to shared preferences, replacing the previous list.
  Future<void> saveCities(List<String> cities) =>
      _prefs.setStringList(_key, cities);
}
