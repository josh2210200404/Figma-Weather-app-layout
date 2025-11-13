class Weather {
  final double tempC;
  final int humidity;
  final double windKph;
  final String description;
  final String iconCode;

  Weather({
    required this.tempC,
    required this.humidity,
    required this.windKph,
    required this.description,
    required this.iconCode,
  });

  factory Weather.fromCurrentJson(Map<String, dynamic> json) {
    try {
      // Check if this is WeatherAPI.com format
      if (json.containsKey('current')) {
        // WeatherAPI.com format
        final current = json['current'] as Map<String, dynamic>;
        final condition = current['condition'] as Map<String, dynamic>;
        return Weather(
          tempC: (current['temp_c'] as num?)?.toDouble() ?? 0.0,
          humidity: (current['humidity'] as num?)?.toInt() ?? 0,
          windKph: (current['wind_kph'] as num?)?.toDouble() ?? 0.0,
          description: (condition['text'] ?? '').toString(),
          iconCode: (condition['icon'] ?? '').toString(),
        );
      } else {
        // OpenWeatherMap format (fallback)
        final weatherArr = (json['weather'] as List?) ?? const [];
        final weather0 = weatherArr.isNotEmpty
            ? weatherArr.first as Map<String, dynamic>
            : const {};
        return Weather(
          tempC: (json['main']?['temp'] as num?)?.toDouble() ?? 0.0,
          humidity: (json['main']?['humidity'] as num?)?.toInt() ?? 0,
          windKph: ((json['wind']?['speed'] as num?)?.toDouble() ?? 0.0) * 3.6,
          description: (weather0['description'] ?? '').toString(),
          iconCode: (weather0['icon'] ?? '01d').toString(),
        );
      }
    } catch (e) {
      print('Error parsing Weather from data: $e, data: $json');
      // Return a default weather object if parsing fails
      return Weather(
        tempC: 0.0,
        humidity: 0,
        windKph: 0.0,
        description: 'Unknown',
        iconCode: '',
      );
    }
  }
}
