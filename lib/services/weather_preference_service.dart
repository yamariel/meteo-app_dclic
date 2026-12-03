import 'package:shared_preferences/shared_preferences.dart';

class WeatherPreferenceService {
  static const String _searchHistory = "search_history";

  Future<void> saveSearchHistory(List<String> cityNames) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_searchHistory, cityNames);
  }

  Future<List<String>> getSearchHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final allCities = prefs.getStringList(_searchHistory) ?? [];
    return allCities;
  }
}
