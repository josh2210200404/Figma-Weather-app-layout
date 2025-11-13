import 'dart:convert';

import 'package:mobx/mobx.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/city.dart';

class FavoritesStore {
  final favorites = ObservableList<City>();

  late final Action addFavorite;
  late final Action removeFavorite;
  late final Action toggleFavorite;
  late final Action load;

  FavoritesStore() {
    addFavorite = Action(_add);
    removeFavorite = Action(_remove);
    toggleFavorite = Action(_toggle);
    load = Action(_load);
  }

  // Typed wrappers for UI integration
  Future<void> loadSafe() => _load();
  Future<void> addFavoriteSafe(City c) => _add(c);
  Future<void> removeFavoriteSafe(City c) => _remove(c);
  Future<void> toggleFavoriteSafe(City c) => _toggle(c);

  bool isFavorite(City c) => favorites.any((e) => e.name == c.name && e.country == c.country);

  Future<void> _add(City c) async {
    if (isFavorite(c)) return;
    favorites.add(c);
    await _persist();
  }

  Future<void> _remove(City c) async {
    favorites.removeWhere((e) => e.name == c.name && e.country == c.country);
    await _persist();
  }

  Future<void> _toggle(City c) async {
    if (isFavorite(c)) {
      await _remove(c);
    } else {
      await _add(c);
    }
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final s = prefs.getString('favorites') ?? '[]';
    final list = (jsonDecode(s) as List).cast<dynamic>();
    favorites
      ..clear()
      ..addAll(list.map((e) => City.fromGeoJson((e as Map<String, dynamic>))));
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    final s = jsonEncode(favorites.map((e) => e.toJson()).toList());
    await prefs.setString('favorites', s);
  }
}
