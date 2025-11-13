import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';

import '../../app/app_state.dart';
import '../../core/models/city.dart';
import '../../core/stores/weather_store.dart';
import '../widgets/city_search_bar.dart';
import '../widgets/forecast_card.dart';
import '../widgets/loading_shimmer.dart';
import '../widgets/weather_card.dart';
import '../widgets/hourly_chart.dart';
import '../widgets/weather_background.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final WeatherStore weather;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final app = AppState.of(context);
    weather = app.weather;
  }

  void _onCitySelected(City c) async {
    try {
      FocusScope.of(context).unfocus();
      await weather.selectCitySafe(c);
    } catch (e) {
      print('Error selecting city: $e');
      // Show error in UI
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to load weather for ${c.name}: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = AppState.of(context);
    return Observer(
      builder: (_) {
        final w = weather.current.value;
        final weatherCondition = w?.description ?? '';
        final temperature = w?.tempC ?? 0;

        return WeatherBackground(
          weatherCondition: weatherCondition,
          temperature: temperature,
          child: Scaffold(
            backgroundColor: Colors.transparent,
            appBar: AppBar(
              title: const Text('Weather'),
              backgroundColor: Colors.transparent,
              elevation: 0,
              actions: [
                IconButton(
                  icon: const Icon(Icons.favorite_outline),
                  onPressed: () =>
                      Navigator.of(context).pushNamed('/favorites'),
                ),
                Observer(
                  builder: (_) {
                    final isDark = app.theme.isDark.value;
                    return IconButton(
                      icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
                      tooltip: 'Toggle Theme',
                      onPressed: app.theme.toggleSafe,
                    );
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.logout),
                  onPressed: () async {
                    await app.auth.logoutSafe();
                    if (mounted)
                      Navigator.of(context).pushReplacementNamed('/login');
                  },
                ),
              ],
            ),
            body: RefreshIndicator(
              onRefresh: weather.refreshSafe,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  CitySearchBar(store: weather, onSelected: _onCitySelected),
                  const SizedBox(height: 16),
                  Observer(
                    builder: (_) {
                      if (weather.isLoading.value) {
                        return Column(
                          children: const [
                            LoadingShimmer(height: 120),
                            SizedBox(height: 12),
                            LoadingShimmer(height: 80),
                            SizedBox(height: 8),
                            LoadingShimmer(height: 80),
                          ],
                        );
                      }
                      if (weather.error.value != null) {
                        return Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.red.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            weather.error.value!,
                            style: const TextStyle(color: Colors.red),
                          ),
                        );
                      }
                      final w = weather.current.value;
                      final c = weather.selectedCity.value;
                      if (w == null || c == null) {
                        return const Card(
                          color: Colors.white70,
                          child: Padding(
                            padding: EdgeInsets.all(16),
                            child: Text(
                              'Search for a city to see the weather.',
                              textAlign: TextAlign.center,
                            ),
                          ),
                        );
                      }
                      return LayoutBuilder(
                        builder: (context, constraints) {
                          final wide = constraints.maxWidth >= 600;
                          final gridCount = constraints.maxWidth >= 900 ? 3 : 2;
                          final forecast = weather.forecast.toList();
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              WeatherCard(
                                weather: w,
                                cityName: '${c.name}, ${c.country}',
                              ),
                              const SizedBox(height: 16),
                              Text(
                                '5-day forecast',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(height: 8),
                              if (!wide)
                                ...forecast.map(
                                  (d) => Padding(
                                    padding: const EdgeInsets.only(bottom: 8.0),
                                    child: ForecastCard(day: d),
                                  ),
                                )
                              else
                                ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    maxHeight:
                                        300, // Limit the height of the grid
                                  ),
                                  child: GridView.builder(
                                    itemCount: forecast.length,
                                    shrinkWrap: true,
                                    physics:
                                        const NeverScrollableScrollPhysics(),
                                    gridDelegate:
                                        SliverGridDelegateWithFixedCrossAxisCount(
                                          crossAxisCount: gridCount,
                                          mainAxisSpacing: 8,
                                          crossAxisSpacing: 8,
                                          mainAxisExtent: 76,
                                        ),
                                    itemBuilder: (context, index) =>
                                        ForecastCard(day: forecast[index]),
                                  ),
                                ),
                              const SizedBox(height: 16),
                              Text(
                                'Hourly',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(height: 8),
                              // Make the chart horizontally scrollable
                              LayoutBuilder(
                                builder: (context, constraints) {
                                  final isWide = constraints.maxWidth >= 600;
                                  final chartWidth = isWide
                                      ? constraints.maxWidth
                                      : MediaQuery.of(context).size.width * 2;

                                  return SizedBox(
                                    height: 250,
                                    child: SingleChildScrollView(
                                      scrollDirection: Axis.horizontal,
                                      child: SizedBox(
                                        width: chartWidth,
                                        child: HourlyChart(
                                          points: weather.hourlyForToday(),
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ],
                          );
                        },
                      );
                    },
                  ),
                ],
              ),
            ),
            floatingActionButton: Observer(
              builder: (_) {
                final c = weather.selectedCity.value;
                final favs = app.favorites;
                final isFav = c != null && favs.isFavorite(c);
                return c == null
                    ? const SizedBox.shrink()
                    : FloatingActionButton.extended(
                        onPressed: () => favs.toggleFavoriteSafe(c),
                        label: Text(
                          isFav ? 'Remove Favorite' : 'Save Favorite',
                        ),
                        icon: Icon(
                          isFav ? Icons.favorite : Icons.favorite_border,
                        ),
                      );
              },
            ),
          ),
        );
      },
    );
  }
}
