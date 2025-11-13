import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weatherforecastappp/core/api/weather_api_service.dart';

void main() {
  group('WeatherApiService', () {
    late Dio dio;
    late WeatherApiService api;

    setUp(() {
      dio = Dio();
      dio.interceptors.add(InterceptorsWrapper(
        onRequest: (options, handler) {
          final url = options.path;
          if (url.contains('/geo/1.0/direct')) {
            return handler.resolve(Response(
              requestOptions: options,
              statusCode: 200,
              data: [
                {"name": "London", "country": "GB", "lat": 51.5072, "lon": -0.1276}
              ],
            ));
          }
          if (url.contains('/data/2.5/weather')) {
            return handler.resolve(Response(
              requestOptions: options,
              statusCode: 200,
              data: {
                "weather": [
                  {"description": "clear sky", "icon": "01d"}
                ],
                "main": {"temp": 21.0, "humidity": 55},
                "wind": {"speed": 3.0}
              },
            ));
          }
          if (url.contains('/data/2.5/forecast')) {
            // 3 hourly list, two entries same day
            final now = DateTime.now().toUtc();
            return handler.resolve(Response(
              requestOptions: options,
              statusCode: 200,
              data: {
                "list": [
                  {
                    "dt": (now.millisecondsSinceEpoch / 1000).round(),
                    "main": {"temp": 20.0},
                    "weather": [
                      {"description": "clear sky", "icon": "01d"}
                    ]
                  },
                  {
                    "dt": ((now.add(const Duration(hours: 3)).millisecondsSinceEpoch) / 1000).round(),
                    "main": {"temp": 25.0},
                    "weather": [
                      {"description": "clear sky", "icon": "01d"}
                    ]
                  }
                ]
              },
            ));
          }
          return handler.next(options);
        },
      ));
      api = WeatherApiService(dio: dio, rawApiKey: 'test');
    });

    test('searchCities returns parsed city list', () async {
      final res = await api.searchCities('London');
      expect(res, isNotEmpty);
      expect(res.first.name, 'London');
      expect(res.first.country, 'GB');
    });

    test('getCurrent returns Weather parsed object', () async {
      final w = await api.getCurrent(0, 0);
      expect(w.tempC, 21.0);
      expect(w.humidity, 55);
      // wind converted to kph
      expect(w.windKph, closeTo(10.8, 0.1));
    });

    test('getForecast aggregates to daily min/max', () async {
      final list = await api.getForecast(0, 0);
      expect(list, isNotEmpty);
      expect(list.first.minC, 20.0);
      expect(list.first.maxC, 25.0);
    });
  });
}
