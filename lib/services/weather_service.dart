import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/weather.dart';

class WeatherService {
  Future<Weather> fetchWeather(String cityName) async {
    final query = cityName.trim();
    if (query.isEmpty) {
      throw Exception('Please enter a city name.');
    }

    final geoUrl = Uri.https('geocoding-api.open-meteo.com', '/v1/search', {
      'name': query,
      'count': '1',
    });

    final geoResponse = await http.get(geoUrl);
    if (geoResponse.statusCode != 200) {
      throw Exception('Failed to look up city.');
    }

    final geoData = jsonDecode(geoResponse.body) as Map<String, dynamic>;
    final results = geoData['results'] as List<dynamic>?;
    if (results == null || results.isEmpty) {
      throw Exception('City "$query" not found.');
    }

    final place = results.first as Map<String, dynamic>;
    final lat = (place['latitude'] as num).toDouble();
    final lon = (place['longitude'] as num).toDouble();
    final resolvedName = place['name'] as String? ?? query;

    final forecastUrl = Uri.https('api.open-meteo.com', '/v1/forecast', {
      'latitude': lat.toString(),
      'longitude': lon.toString(),
      'current':
          'temperature_2m,relative_humidity_2m,wind_speed_10m,weather_code',
    });

    final weatherResponse = await http.get(forecastUrl);
    if (weatherResponse.statusCode != 200) {
      throw Exception('Failed to fetch weather data.');
    }

    final weatherData =
        jsonDecode(weatherResponse.body) as Map<String, dynamic>;
    final current = weatherData['current'] as Map<String, dynamic>;

    return Weather(
      city: resolvedName,
      temperature: (current['temperature_2m'] as num).toDouble(),
      humidity: (current['relative_humidity_2m'] as num).toInt(),
      windSpeed: (current['wind_speed_10m'] as num).toDouble(),
      weatherCode: (current['weather_code'] as num).toInt(),
    );
  }
}
