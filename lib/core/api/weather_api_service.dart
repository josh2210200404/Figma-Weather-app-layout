import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';

import '../models/city.dart';
import '../models/weather.dart';
import '../models/forecast_day.dart';
import '../models/hour_point.dart';

class WeatherApiService {
  final Dio _dio;
  final String apiKey;

  WeatherApiService({Dio? dio, required String rawApiKey})
    : apiKey = rawApiKey.replaceAll('|', '').trim(),
      _dio =
          dio ??
          Dio(
            BaseOptions(
              connectTimeout: const Duration(seconds: 10),
              receiveTimeout: const Duration(seconds: 10),
            ),
          );

  // Geocoding: search city by name
  Future<List<City>> searchCities(String query) async {
    if (query.trim().isEmpty) return [];
    try {
      final res = await _dio.get(
        'http://api.weatherapi.com/v1/search.json',
        queryParameters: {'q': query, 'key': apiKey},
      );
      final data = res.data is String ? jsonDecode(res.data) : res.data;

      // Ensure data is a list
      if (data is! List) {
        print('Unexpected data format from search API: $data');
        return [];
      }

      final list = data.cast<dynamic>();
      return list
          .map((e) => City.fromWeatherApiJson((e as Map<String, dynamic>)))
          .toList();
    } on DioException catch (e) {
      print(
        'API Error: ${e.response?.statusCode} - ${e.response?.statusMessage}',
      );
      print('Request URL: ${e.requestOptions.uri}');

      // Retry once for 502/503 errors
      if (e.response?.statusCode == 502 || e.response?.statusCode == 503) {
        try {
          print('Retrying request due to server error...');
          await Future.delayed(const Duration(seconds: 1));
          final res = await _dio.get(
            'http://api.weatherapi.com/v1/search.json',
            queryParameters: {'q': query, 'key': apiKey},
          );
          final data = res.data is String ? jsonDecode(res.data) : res.data;

          if (data is! List) {
            print('Unexpected data format from search API: $data');
            return [];
          }

          final list = data.cast<dynamic>();
          return list
              .map((e) => City.fromWeatherApiJson((e as Map<String, dynamic>)))
              .toList();
        } on DioException catch (retryError) {
          print('Retry failed: $retryError');
          throw Exception(_friendlyError(retryError));
        }
      }

      throw Exception(_friendlyError(e));
    } catch (e) {
      print('Unexpected error in searchCities: $e');
      throw Exception('Failed to search cities: $e');
    }
  }

  // Raw 3-hourly forecast points (temp over time)
  Future<List<HourPoint>> getForecast3h(double lat, double lon) async {
    try {
      final res = await _dio.get(
        'http://api.weatherapi.com/v1/forecast.json',
        queryParameters: {
          'q': '$lat,$lon',
          'key': apiKey,
          'days': 5,
          'aqi': 'no',
          'alerts': 'no',
        },
      );
      final data = res.data is String ? jsonDecode(res.data) : res.data;

      // Safely access forecast data
      if (data is! Map<String, dynamic> || !data.containsKey('forecast')) {
        print('Unexpected data format from forecast API: $data');
        return [];
      }

      final forecastData = data['forecast'] as Map<String, dynamic>;
      if (!forecastData.containsKey('forecastday')) {
        print('Missing forecastday in forecast data: $forecastData');
        return [];
      }

      final list =
          (forecastData['forecastday'] as List?)?.cast<dynamic>() ?? [];

      final hourlyPoints = <HourPoint>[];
      for (final day in list) {
        if (day is! Map<String, dynamic> || !day.containsKey('hour')) continue;

        final hours = (day['hour'] as List?)?.cast<dynamic>() ?? [];
        for (final hour in hours) {
          if (hour is! Map<String, dynamic>) continue;

          final timeStr = (hour['time'] as String?) ?? '';
          if (timeStr.isEmpty) continue;

          final dt = DateTime.parse(timeStr);
          final temp = (hour['temp_c'] as num?)?.toDouble() ?? 0.0;
          hourlyPoints.add(HourPoint(time: dt, tempC: temp));
        }
      }
      return hourlyPoints;
    } on DioException catch (e) {
      throw Exception(_friendlyError(e));
    } catch (e) {
      print('Unexpected error in getForecast3h: $e');
      throw Exception('Failed to get hourly forecast: $e');
    }
  }

  // Current weather
  Future<Weather> getCurrent(double lat, double lon) async {
    try {
      final res = await _dio.get(
        'http://api.weatherapi.com/v1/current.json',
        queryParameters: {'q': '$lat,$lon', 'key': apiKey},
      );
      final data = res.data is String ? jsonDecode(res.data) : res.data;

      if (data is! Map<String, dynamic>) {
        throw Exception('Invalid data format from current weather API');
      }

      return Weather.fromCurrentJson(data);
    } on DioException catch (e) {
      throw Exception(_friendlyError(e));
    } catch (e) {
      print('Unexpected error in getCurrent: $e');
      throw Exception('Failed to get current weather: $e');
    }
  }

  // 5-day forecast
  Future<List<ForecastDay>> getForecast(double lat, double lon) async {
    try {
      final res = await _dio.get(
        'http://api.weatherapi.com/v1/forecast.json',
        queryParameters: {
          'q': '$lat,$lon',
          'key': apiKey,
          'days': 5,
          'aqi': 'no',
          'alerts': 'no',
        },
      );
      final data = res.data is String ? jsonDecode(res.data) : res.data;

      // Safely access forecast data
      if (data is! Map<String, dynamic> || !data.containsKey('forecast')) {
        print('Unexpected data format from forecast API: $data');
        return [];
      }

      final forecastData = data['forecast'] as Map<String, dynamic>;
      if (!forecastData.containsKey('forecastday')) {
        print('Missing forecastday in forecast data: $forecastData');
        return [];
      }

      final list =
          (forecastData['forecastday'] as List?)?.cast<dynamic>() ?? [];

      final result = <ForecastDay>[];
      for (final day in list) {
        if (day is! Map<String, dynamic>) continue;

        final dateStr = (day['date'] as String?) ?? '';
        if (dateStr.isEmpty) continue;

        final dt = DateTime.parse(dateStr);
        final dayData = (day['day'] as Map<String, dynamic>?) ?? {};
        final minTemp = (dayData['mintemp_c'] as num?)?.toDouble() ?? 0.0;
        final maxTemp = (dayData['maxtemp_c'] as num?)?.toDouble() ?? 0.0;
        final condition = (dayData['condition'] as Map<String, dynamic>?) ?? {};
        final description = (condition['text'] ?? '').toString();
        final icon = (condition['icon'] ?? '').toString();

        result.add(
          ForecastDay(
            date: dt,
            minC: minTemp,
            maxC: maxTemp,
            iconCode: icon,
            description: description,
          ),
        );
      }
      return result;
    } on DioException catch (e) {
      throw Exception(_friendlyError(e));
    } catch (e) {
      print('Unexpected error in getForecast: $e');
      throw Exception('Failed to get forecast: $e');
    }
  }

  String _friendlyError(DioException e) {
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout) {
      return 'Request timed out. Please try again.';
    }
    if (e.response?.statusCode == 401) {
      return 'Invalid API key. Please check your WeatherAPI.com API key.';
    }
    if (e.response?.statusCode == 404) {
      return 'City not found.';
    }
    if (e.response?.statusCode == 502) {
      return 'Weather service is temporarily unavailable. Please try again in a few minutes.';
    }
    if (e.response?.statusCode == 503) {
      return 'Weather service is temporarily overloaded. Please try again later.';
    }
    if (e.response?.statusCode != null) {
      return 'Weather service error (${e.response?.statusCode}). Please try again later.';
    }
    return 'Network error: ${e.message}';
  }
}
