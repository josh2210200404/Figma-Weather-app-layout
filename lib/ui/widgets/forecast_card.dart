import 'package:flutter/material.dart';

import '../../core/models/forecast_day.dart';

class ForecastCard extends StatelessWidget {
  final ForecastDay day;
  const ForecastCard({super.key, required this.day});

  @override
  Widget build(BuildContext context) {
    // Check if the icon code is already a full URL (WeatherAPI.com) or needs to be formatted (OpenWeatherMap)
    final iconUrl = day.iconCode.startsWith('http')
        ? day.iconCode
        : 'https://openweathermap.org/img/wn/${day.iconCode}.png';

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: const BorderRadius.all(Radius.circular(12)),
        border: Border.all(
          color: Theme.of(context).dividerColor.withOpacity(0.1),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              _formatDate(day.date),
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          Image.network(
            iconUrl,
            width: 36,
            height: 36,
            errorBuilder: (context, error, stackTrace) {
              // Show empty container instead of default icon when image fails to load
              return const SizedBox(width: 36, height: 36);
            },
          ),
          const SizedBox(width: 8),
          Text(
            '${day.minC.toStringAsFixed(0)}° / ${day.maxC.toStringAsFixed(0)}°',
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime d) {
    final wds = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final wd = wds[d.weekday - 1];
    return '$wd ${d.month}/${d.day}';
  }
}
