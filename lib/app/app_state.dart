import 'package:flutter/material.dart';

import '../core/api/weather_api_service.dart';
import '../core/stores/auth_store.dart';
import '../core/stores/favorites_store.dart';
import '../core/stores/theme_store.dart';
import '../core/stores/weather_store.dart';

class AppState extends InheritedWidget {
  final AuthStore auth;
  final FavoritesStore favorites;
  final ThemeStore theme;
  final WeatherStore weather;

  AppState({super.key, required super.child, required String apiKey})
      : auth = AuthStore(),
        favorites = FavoritesStore(),
        theme = ThemeStore(),
        weather = WeatherStore(api: WeatherApiService(rawApiKey: apiKey));

  static AppState of(BuildContext context) {
    final res = context.dependOnInheritedWidgetOfExactType<AppState>();
    assert(res != null, 'AppState not found in context');
    return res!;
  }

  @override
  bool updateShouldNotify(covariant InheritedWidget oldWidget) => false;
}
