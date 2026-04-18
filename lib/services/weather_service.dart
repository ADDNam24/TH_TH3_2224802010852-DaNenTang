import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/weather_model.dart';

class WeatherService {
  static const String _apiKey =
      'd9e883c1aabb535373d06847067fd428'; // ← Key của bạn
  static const String _baseUrl = 'https://api.openweathermap.org/data/2.5';

  String _buildUrl(String cityName) {
    final endpoint =
        '$_baseUrl/weather?q=$cityName&appid=$_apiKey&units=metric&lang=vi';
    // if (kIsWeb) {
    //   return 'https://corsproxy.io/?${Uri.encodeComponent(endpoint)}';
    // }
    return endpoint;
  }

  Future<WeatherModel?> getWeatherByCity(String cityName) async {
    try {
      final url = Uri.parse(_buildUrl(cityName));
      print('>>> Calling: $url');
      final response = await http.get(url);
      print('>>> Status: ${response.statusCode}');
      print('>>> Body: ${response.body}');
      if (response.statusCode == 200) {
        return WeatherModel.fromJson(json.decode(response.body));
      }
      return null;
    } catch (e) {
      print('>>> ERROR: $e');
      return null;
    }
  }

  Future<List<WeatherModel>> getFeaturedCities() async {
    final cities = [
      'Hanoi',
      'Ho Chi Minh City',
      'Da Nang',
      'Tokyo',
      'Paris',
      'New York',
    ];
    List<WeatherModel> results = [];
    for (final city in cities) {
      final w = await getWeatherByCity(city);
      if (w != null) results.add(w);
    }
    return results;
  }
}
