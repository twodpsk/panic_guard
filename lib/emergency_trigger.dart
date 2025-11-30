import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';

// Features
import 'features/weather.dart';
import 'features/health_data.dart';
import 'features/sound_meter.dart';

class EmergencyTrigger {
  /// 공황(긴급) 버튼 눌렀을 때 호출
  /// home_screen.dart에서 collectAndSave(context, mood: "행복", caffeine: "1잔") 같이 호출
  static Future<void> collectAndSave(
      BuildContext context, {
        required String mood,
        required String caffeine,
        String? currentAddress, required String latestDiary, required String latestDiaryTime, // 홈화면에서 가져온 도로명주소 전달
      }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      _showSnack(context, "로그인 상태가 아닙니다.");
      return;
    }
    final uid = user.uid;

    // 시간 (포맷: 2025-11-30(일) 오후 4:36)
    final now = DateTime.now();
    final formattedNow = DateFormat('yyyy-MM-dd(E) a h:mm', 'ko').format(now);

    // -----------------------
    // 1) Providers에서 가능한 정보 가져오기
    // -----------------------
    String? weatherDesc;
    double? temperature;
    int? humidity;

    try {
      final weatherProv = Provider.of<WeatherProvider>(context, listen: false);
      final w = weatherProv.weatherData;
      if (w != null) {
        temperature = w.temperature;
        weatherDesc = w.description;
        humidity = w.humidity;
      }
    } catch (_) {}

    int steps = 0;
    double calories = 0.0;
    double sleepHours = 0.0;
    try {
      final healthProv = Provider.of<HealthDataProvider>(context, listen: false);
      steps = healthProv.steps;
      calories = healthProv.calories;
      sleepHours = healthProv.sleepHours;
    } catch (_) {}

    double soundDb = 0.0;
    try {
      final soundProv = Provider.of<SoundMeterProvider>(context, listen: false);
      soundDb = soundProv.db;
    } catch (_) {}

    // -----------------------
    // 2) 위치
    // -----------------------
    final locationText = currentAddress ?? "위치 정보를 가져올 수 없음";

    // -----------------------
    // 3) 최근 일기 1개 가져오기
    // -----------------------
    String latestDiary = "작성된 일기 없음";
    try {
      final snap = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('diaries')
          .orderBy('timestamp', descending: true)
          .limit(1)
          .get();
      if (snap.docs.isNotEmpty) {
        final d = snap.docs.first.data();
        latestDiary = (d['content'] ?? d['title'] ?? '').toString();
        if (latestDiary.isEmpty) latestDiary = "작성된 일기 없음";
      }
    } catch (_) {}

    // -----------------------
    // 4) 저장
    // -----------------------
    final payload = <String, dynamic>{
      'timestamp': FieldValue.serverTimestamp(),
      'collectedAt': formattedNow,
      'temperature': temperature,
      'weather': weatherDesc,
      'humidity': humidity,
      'steps': steps,
      'calories': calories,
      'sleepHours': sleepHours,
      'soundDb': soundDb,
      'location': locationText,
      'mood': mood,
      'caffeine': caffeine,
      'latestDiary': latestDiary,
    };

    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('panic_logs')
          .add(payload);

      _showSnack(context, "긴급 로그가 저장되었습니다.");
    } catch (e) {
      _showSnack(context, "저장 실패: $e");
    }
  }

  static void _showSnack(BuildContext context, String text) {
    try {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(text), duration: const Duration(seconds: 2)),
      );
    } catch (_) {}
  }
}
