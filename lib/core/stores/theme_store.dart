import 'package:mobx/mobx.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeStore {
  final isDark = Observable(false);
  late final Action toggle;
  late final Action load;

  ThemeStore() {
    toggle = Action(_toggle);
    load = Action(_load);
  }

  // Typed wrappers for UI integration
  Future<void> loadSafe() => _load();
  Future<void> toggleSafe() => _toggle();

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    runInAction(() {
      isDark.value = prefs.getBool('theme_dark') ?? false;
    });
  }

  Future<void> _toggle() async {
    runInAction(() {
      isDark.value = !isDark.value;
    });
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('theme_dark', isDark.value);
  }
}
