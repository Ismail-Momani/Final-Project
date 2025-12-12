import 'package:flutter/material.dart';
import 'package:flutter_application_7/card.dart';
import 'package:flutter_application_7/weather.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  final TextEditingController _cityController = TextEditingController();
  bool _isLoading = false;
  String? _errorMessage;
  Map<String, dynamic>? _weatherData;
  String? _cityName;

  Future<void> _searchWeather() async {
    final cityName = _cityController.text.trim();
    if (cityName.isEmpty) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _weatherData = null;
    });

    try {
      final geocodeUrl = Uri.parse(
          'https://geocoding-api.open-meteo.com/v1/search?name=$cityName&count=1&format=json');
      final geocodeResponse = await http.get(geocodeUrl);

      if (geocodeResponse.statusCode != 200) {
        throw Exception('Failed to fetch location');
      }

      final geocodeData = json.decode(geocodeResponse.body);
      if (geocodeData['results'] == null || geocodeData['results'].isEmpty) {
        throw Exception('City not found');
      }

      final lat = geocodeData['results'][0]['latitude'];
      final lon = geocodeData['results'][0]['longitude'];
      final name = geocodeData['results'][0]['name'];

      final weatherUrl = Uri.parse(
          'https://api.open-meteo.com/v1/forecast?latitude=$lat&longitude=$lon&current_weather=true');
      final weatherResponse = await http.get(weatherUrl);

      if (weatherResponse.statusCode != 200) {
        throw Exception('Failed to fetch weather');
      }

      final weatherData = json.decode(weatherResponse.body);

      setState(() {
        _weatherData = weatherData['current_weather'];
        _cityName = name;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString().replaceAll('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  IconData _getWeatherIcon(int weatherCode) {
    if (weatherCode == 0) {
      return Icons.wb_sunny;
    } else if (weatherCode >= 1 && weatherCode <= 3) {
      return Icons.wb_cloudy;
    } else if (weatherCode >= 45 && weatherCode <= 48) {
      return Icons.foggy;
    } else if (weatherCode >= 51 && weatherCode <= 67) {
      return Icons.grain;
    } else if (weatherCode >= 71 && weatherCode <= 77) {
      return Icons.ac_unit;
    } else if (weatherCode >= 80 && weatherCode <= 99) {
      return Icons.thunderstorm;
    } else {
      return Icons.cloud;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Weather App'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            SearchBarr(
              controller: _cityController,
              onSearch: _searchWeather,
            ),
            const SizedBox(height: 24),
            if (_isLoading)
              const Expanded(
                child: Center(
                  child: CircularProgressIndicator(),
                ),
              )
            else if (_errorMessage != null)
              Expanded(
                child: Center(
                  child: Text(
                    _errorMessage!,
                    style: const TextStyle(
                      color: Colors.red,
                      fontSize: 16,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              )
            else if (_weatherData != null && _cityName != null)
              Expanded(
                child: WeatherCard(
                  cityName: _cityName!,
                  temperature: _weatherData!['temperature'],
                  weatherIcon: _getWeatherIcon(_weatherData!['weathercode']),
                  windSpeed: _weatherData!['windspeed'],
                ),
              )
            else
              const Expanded(
                child: Center(
                  child: Text(
                    'Enter city name to see weather',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _cityController.dispose();
    super.dispose();
  }
}