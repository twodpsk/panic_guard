// weather.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;


class WeatherData {
  final double temperature;
  final String description;
  final int humidity;          // 실제 습도(%)
  final String humidityLabel;  // 건조 / 보통 / 습함

  WeatherData({
    required this.temperature,
    required this.description,
    required this.humidity,
    required this.humidityLabel,
  });
}

class WeatherProvider extends ChangeNotifier {
  WeatherData? weatherData;
  bool isLoading = false;

  // 🔥 습도 구간 => 레이블 변환 함수
  String _convertHumidityLabel(int humidity) {
    if (humidity < 40) {
      return "건조";
    } else if (humidity < 70) {
      return "보통";
    } else {
      return "습함";
    }
  }

  Future<void> loadWeather() async {
    isLoading = true;
    notifyListeners();

    try {
      // OpenWeatherMap API Key (환경 변수 없이 직접 사용)
      const apiKey = 'e3c134c3f8358dcd357dc3eb2789566d';

      // 📍 면목동 좌표
      const lat = 37.5842;
      const lon = 127.0875;

      final url =
          "https://api.openweathermap.org/data/2.5/weather?lat=$lat&lon=$lon&units=metric&lang=kr&appid=$apiKey";

      final response = await http.get(Uri.parse(url));

      if (response.statusCode != 200) {
        weatherData = null;
        isLoading = false;
        notifyListeners();
        return;
      }

      final json = jsonDecode(response.body);

      final int humidityValue = json["main"]["humidity"]?.toInt() ?? 0;
      final String humidityLabel = _convertHumidityLabel(humidityValue);

      weatherData = WeatherData(
        temperature: json["main"]["temp"]?.toDouble() ?? 0.0,
        description: json["weather"]?[0]?["description"] ?? "정보 없음",
        humidity: humidityValue,
        humidityLabel: humidityLabel,
      );
    } catch (e) {
      weatherData = null;
    }

    isLoading = false;
    notifyListeners();
  }
}