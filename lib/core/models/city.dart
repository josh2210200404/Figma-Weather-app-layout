class City {
  final String name;
  final String country;
  final double lat;
  final double lon;

  City({
    required this.name,
    required this.country,
    required this.lat,
    required this.lon,
  });

  factory City.fromGeoJson(Map<String, dynamic> json) {
    return City(
      name: (json['name'] ?? '').toString(),
      country: (json['country'] ?? '').toString(),
      lat: (json['lat'] as num?)?.toDouble() ?? 0.0,
      lon: (json['lon'] as num?)?.toDouble() ?? 0.0,
    );
  }

  factory City.fromWeatherApiJson(Map<String, dynamic> json) {
    try {
      final region = (json['region'] ?? '').toString();
      final country = (json['country'] ?? '').toString();
      // Use region if available, otherwise use name
      final displayName = region.isNotEmpty ? '$region, $country' : country;

      return City(
        name: (json['name'] ?? '').toString(),
        country: displayName,
        lat: (json['lat'] as num?)?.toDouble() ?? 0.0,
        lon: (json['lon'] as num?)?.toDouble() ?? 0.0,
      );
    } catch (e) {
      print('Error parsing City from WeatherAPI data: $e, data: $json');
      // Return a default city if parsing fails
      return City(name: 'Unknown', country: 'Unknown', lat: 0.0, lon: 0.0);
    }
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    'country': country,
    'lat': lat,
    'lon': lon,
  };

  @override
  String toString() => '$name, $country';
}
