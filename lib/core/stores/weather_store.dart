import 'dart:async';

import 'package:mobx/mobx.dart';

import '../api/weather_api_service.dart';
import '../models/city.dart';
import '../models/weather.dart';
import '../models/forecast_day.dart';
import '../models/hour_point.dart';

class WeatherStore {
  final WeatherApiService api;

  final query = Observable('');
  final suggestions = ObservableList<City>();

  final selectedCity = Observable<City?>(null);
  final current = Observable<Weather?>(null);
  final forecast = ObservableList<ForecastDay>();
  final hourly = ObservableList<HourPoint>();
  final selectedDay = Observable<DateTime?>(null);

  final isLoading = Observable(false);
  final error = Observable<String?>(null);

  late final Action setQuery;
  late final Action fetchSuggestions;
  late final Action selectCity;
  late final Action fetchWeather;
  late final Action refresh;
  late final Action setSelectedDay;

  Timer? _debounce;

  WeatherStore({required this.api}) {
    setQuery = Action(_setQuery);
    fetchSuggestions = Action(_fetchSuggestions);
    selectCity = Action(_selectCity);
    fetchWeather = Action(_fetchWeather);
    refresh = Action(_refresh);
    setSelectedDay = Action(_setSelectedDay);
  }

  // Typed wrappers for UI integration
  void setQuerySafe(String q) => _setQuery(q);
  Future<void> fetchSuggestionsSafe() => _fetchSuggestions();
  Future<void> selectCitySafe(City c) => _selectCity(c);
  Future<void> fetchWeatherSafe() => _fetchWeather();
  Future<void> refreshSafe() => _refresh();
  void setSelectedDaySafe(DateTime d) => _setSelectedDay(d);

  void _setQuery(String q) {
    runInAction(() => query.value = q);
    _debounce?.cancel();
    final trimmed = q.trim();
    if (trimmed.length >= 2) {
      _fetchSuggestions();
    } else {
      suggestions.clear();
    }
    _debounce = Timer(const Duration(milliseconds: 250), () {
      _fetchSuggestions();
    });
  }

  Future<void> _fetchSuggestions() async {
    if (query.value.trim().isEmpty) {
      suggestions.clear();
      return;
    }
    try {
      final res = await api.searchCities(query.value.trim());
      runInAction(() {
        suggestions
          ..clear()
          ..addAll(res);
        // Clear error when suggestions load successfully
        error.value = null;
      });
    } catch (e) {
      // Show error message for debugging
      runInAction(() {
        error.value = 'Failed to load suggestions: ${e.toString()}';
      });
      // Clear suggestions on error
      suggestions.clear();
    }
  }

  Future<void> _selectCity(City c) async {
    try {
      runInAction(() => selectedCity.value = c);
      await fetchWeather();
    } catch (e) {
      runInAction(() {
        error.value = 'Failed to select city: ${e.toString()}';
      });
    }
  }

  Future<void> _fetchWeather() async {
    final c = selectedCity.value;
    if (c == null) return;
    runInAction(() {
      isLoading.value = true;
      error.value = null;
    });
    try {
      final w = await api.getCurrent(c.lat, c.lon);
      final f = await api.getForecast(c.lat, c.lon);
      final h = await api.getForecast3h(c.lat, c.lon);
      runInAction(() {
        current.value = w;
        forecast
          ..clear()
          ..addAll(f);
        hourly
          ..clear()
          ..addAll(h);
        if (selectedDay.value == null && f.isNotEmpty) {
          selectedDay.value = f.first.date;
        }
      });
    } catch (e) {
      print('Error fetching weather: $e');
      runInAction(
        () => error.value = e.toString().replaceFirst('Exception: ', ''),
      );
    } finally {
      runInAction(() => isLoading.value = false);
    }
  }

  Future<void> _refresh() async {
    await fetchWeather();
  }

  void _setSelectedDay(DateTime d) {
    selectedDay.value = DateTime(d.year, d.month, d.day);
  }

  List<HourPoint> hourlyForSelectedDay() {
    final d = selectedDay.value;
    if (d == null) return const [];
    return hourly
        .where(
          (p) =>
              p.time.year == d.year &&
              p.time.month == d.month &&
              p.time.day == d.day,
        )
        .toList();
  }

  List<HourPoint> hourlyForToday() {
    final now = DateTime.now();
    return hourly
        .where(
          (p) =>
              p.time.year == now.year &&
              p.time.month == now.month &&
              p.time.day == now.day,
        )
        .toList();
  }
}
