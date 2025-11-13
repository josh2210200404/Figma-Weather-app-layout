import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';

import 'app/app_state.dart';
import 'ui/screens/favorites_screen.dart';
import 'ui/screens/home_screen.dart';
import 'ui/screens/login_screen.dart';
import 'ui/theme/app_theme.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    // Provided API key from WeatherAPI.com
    const apiKey = 'db2a281c991f416aa9c75039252510';
    return AppState(apiKey: apiKey, child: const _Root());
  }
}

class _Root extends StatefulWidget {
  const _Root();

  @override
  State<_Root> createState() => _RootState();
}

class _RootState extends State<_Root> {
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    final app = AppState.of(context);
    await Future.wait(<Future<void>>[
      app.auth.loadFromPrefsSafe(),
      app.favorites.loadSafe(),
      app.theme.loadSafe(),
    ]);
    if (mounted) setState(() => _initialized = true);
  }

  @override
  Widget build(BuildContext context) {
    if (!_initialized) {
      return const MaterialApp(
        home: Scaffold(body: Center(child: CircularProgressIndicator())),
      );
    }
    final app = AppState.of(context);
    return Observer(
      builder: (_) {
        final isDark = app.theme.isDark.value;
        final loggedIn = app.auth.isLoggedIn.value;
        return MaterialApp(
          title: 'Weather Forecast',
          theme: isDark ? darkTheme() : lightTheme(),
          initialRoute: loggedIn ? '/' : '/login',
          routes: {
            '/': (_) => const HomeScreen(),
            '/login': (_) => LoginScreen(auth: app.auth),
            '/favorites': (_) => const FavoritesScreen(),
          },
          debugShowCheckedModeBanner: false, // Remove debug banner
        );
      },
    );
  }
}
