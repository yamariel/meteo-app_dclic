import 'package:material_ui/material_ui.dart';

import '../enums/weather_enum.dart';
import '../models/weather_model.dart';
import '../services/weather_preference_service.dart';
import '../services/weather_service.dart';

class WeatherController extends ChangeNotifier {
  WeatherController() {
    _historyLoad = _loadHistory();
  }

  final WeatherService _weatherService = WeatherService();
  WeatherStatus _status = WeatherStatus.initial;
  WeatherModel? _weather;
  String _errorMessage = '';
  final WeatherPreferenceService _searchHistoryPreferences =
      WeatherPreferenceService();
  final List<String> _searchHistory = [];
  late final Future<void> _historyLoad;

  //getters publique
  WeatherStatus get status => _status;
  WeatherModel? get weather => _weather;
  String get errorMessage => _errorMessage;
  List<String> get searchHistory => List.unmodifiable(_searchHistory);

  //getters de commodité pour simplifier la vue
  bool get isLoading => _status == WeatherStatus.loading;
  bool get hasData => _status == WeatherStatus.success && _weather != null;
  bool get hasError => _status == WeatherStatus.error;

  Future<void> _loadHistory() async {
    try {
      final history = await _searchHistoryPreferences.getSearchHistory();
      _searchHistory
        ..clear()
        ..addAll(history.take(5));
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _status = WeatherStatus.error;
    }
  }

  Future<void> fetchWeather(String cityName) async {
    if (cityName.trim().isEmpty) return;
    await _historyLoad;
    _status = WeatherStatus.loading;
    notifyListeners();

    try {
      final result = await _weatherService.fetchWeather(cityName);
      _weather = result;
      _status = WeatherStatus.success;
      await _updateSearchHistory(cityName);
    } catch (e) {
      _errorMessage = e.toString();
      _status = WeatherStatus.error;
    } finally {
      notifyListeners();
    }
  }

  Future<void> _updateSearchHistory(String cityName) async {
    final normalizedCity = cityName.trim();
    _searchHistory.removeWhere(
      (city) => city.toLowerCase() == normalizedCity.toLowerCase(),
    );

    _searchHistory.insert(0, normalizedCity);

    if (_searchHistory.length > 5) {
      _searchHistory.removeLast();
    }

    try {
      await _searchHistoryPreferences.saveSearchHistory(_searchHistory);
    } catch (e) {
      _errorMessage = e.toString();
      _status = WeatherStatus.error;
    }
  }
}
