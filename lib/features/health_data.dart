// health_data.dart
import 'package:flutter/material.dart';
import 'package:health/health.dart';

class HealthDataProvider extends ChangeNotifier {
  int steps = 0;
  double calories = 0.0;
  double sleepHours = 0.0;

  final Health _health = Health();

  /// HealthKit / Google Fit 데이터 가져오기
  Future<void> fetchHealthData() async {
    final types = [
      HealthDataType.STEPS,
      HealthDataType.ACTIVE_ENERGY_BURNED,
      HealthDataType.SLEEP_ASLEEP,
    ];

    // ------------------------
    // 권한 요청
    // ------------------------
    bool requested = await _health.requestAuthorization(types);
    if (!requested) {
      debugPrint("HealthKit/Google Fit 권한 요청 거부됨");
      return;
    }

    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);

    try {
      // ------------------------
      // 걸음 수 (오늘 기준)
      // ------------------------
      List<HealthDataPoint> stepData = await _health.getHealthDataFromTypes(
        startTime: startOfDay,
        endTime: now,
        types: [HealthDataType.STEPS],
      );
      debugPrint("걸음 데이터 포인트 개수: ${stepData.length}");

      steps = stepData.fold<int>(0, (sum, dp) {
        final v = dp.value;
        if (v is NumericHealthValue) {
          return sum + v.numericValue.toInt();
        }
        return sum;
      });

      // ------------------------
      // 활동 에너지 (오늘 기준)
      // ------------------------
      List<HealthDataPoint> calorieData = await _health.getHealthDataFromTypes(
        startTime: startOfDay,
        endTime: now,
        types: [HealthDataType.ACTIVE_ENERGY_BURNED],
      );
      debugPrint("활동 에너지 데이터 포인트 개수: ${calorieData.length}");

      calories = calorieData.fold<double>(0.0, (sum, dp) {
        final v = dp.value;
        if (v is NumericHealthValue) {
          return sum + v.numericValue;
        }
        return sum;
      });

      // ------------------------
      // 수면 (어제 밤 12시 ~ 오늘 낮 12시)
      // ------------------------
      final sleepStartTime = DateTime(now.year, now.month, now.day - 1, 0, 0);
      final sleepEndTime = DateTime(now.year, now.month, now.day, 12, 0);

      List<HealthDataPoint> sleepData = await _health.getHealthDataFromTypes(
        startTime: sleepStartTime,
        endTime: sleepEndTime,
        types: [HealthDataType.SLEEP_ASLEEP],
      );
      debugPrint("수면 데이터 포인트 개수: ${sleepData.length}");

      sleepHours = sleepData.fold<double>(0.0, (sum, dp) {
        final diff = dp.dateTo.difference(dp.dateFrom).inMinutes / 60.0;
        return sum + diff;
      });

      debugPrint(
          "총 걸음: $steps, 총 활동 에너지: ${calories.toStringAsFixed(1)}, 총 수면시간: ${sleepHours.toStringAsFixed(1)} 시간");

      notifyListeners();
    } catch (e) {
      debugPrint("HealthData fetch error: $e");
    }
  }
}
