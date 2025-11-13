import 'package:flutter/material.dart';

import '../../core/models/weather.dart';

class WeatherCard extends StatelessWidget {
  final Weather weather;
  final String cityName;
  const WeatherCard({super.key, required this.weather, required this.cityName});

  @override
  Widget build(BuildContext context) {
    // Check if the icon code is already a full URL (WeatherAPI.com) or needs to be formatted (OpenWeatherMap)
    final iconUrl = weather.iconCode.startsWith('http')
        ? weather.iconCode
        : 'https://openweathermap.org/img/wn/${weather.iconCode}@2x.png';

    return LayoutBuilder(
      builder: (context, constraints) {
        final isNarrow = constraints.maxWidth < 420;

        if (isNarrow) {
          // Vertical layout for narrow screens
          return Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.blue.shade400, Colors.blue.shade700],
              ),
              borderRadius: const BorderRadius.all(Radius.circular(16)),
            ),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Image.network(
                      iconUrl,
                      width: 72,
                      height: 72,
                      errorBuilder: (context, error, stackTrace) {
                        // Show empty container instead of default icon when image fails to load
                        return const SizedBox(width: 72, height: 72);
                      },
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            cityName,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            weather.description,
                            style: const TextStyle(color: Colors.white70),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  children: [
                    _chip(context, '${weather.tempC.toStringAsFixed(1)}°C'),
                    _chip(context, 'Humidity ${weather.humidity}%'),
                    _chip(
                      context,
                      'Wind ${weather.windKph.toStringAsFixed(1)} km/h',
                    ),
                  ],
                ),
              ],
            ),
          );
        } else {
          // Horizontal layout for wider screens
          return Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.blue.shade400, Colors.blue.shade700],
              ),
              borderRadius: const BorderRadius.all(Radius.circular(16)),
            ),
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Image.network(
                  iconUrl,
                  width: 72,
                  height: 72,
                  errorBuilder: (context, error, stackTrace) {
                    // Show empty container instead of default icon when image fails to load
                    return const SizedBox(width: 72, height: 72);
                  },
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        cityName,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        weather.description,
                        style: const TextStyle(color: Colors.white70),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 12,
                        runSpacing: 8,
                        children: [
                          _chip(
                            context,
                            '${weather.tempC.toStringAsFixed(1)}°C',
                          ),
                          _chip(context, 'Humidity ${weather.humidity}%'),
                          _chip(
                            context,
                            'Wind ${weather.windKph.toStringAsFixed(1)} km/h',
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }
      },
    );
  }

  Widget _chip(BuildContext context, String text) => Chip(
    label: Text(text),
    labelStyle: const TextStyle(color: Colors.white),
    backgroundColor: Colors.black26,
    side: BorderSide.none,
  );
}
