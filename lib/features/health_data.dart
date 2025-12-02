import 'package:flutter/foundation.dart';
import 'package:health/health.dart';

class HealthDataProvider extends ChangeNotifier {
  final Health _health = Health();

  int steps = 0;
  double calories = 0.0;
  double sleepHours = 0.0;

  Future<void> fetchHealthData() async {
    final types = [
      HealthDataType.STEPS,
      HealthDataType.ACTIVE_ENERGY_BURNED,
      HealthDataType.SLEEP_ASLEEP,
    ];


    bool requested = await _health.requestAuthorization(types);


    if (!requested) {
      debugPrint("권한 거부됨 → 임시값 사용");
      applyFallbackValues();
      return;
    }

    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);

    try {

      List<HealthDataPoint> stepData = await _health.getHealthDataFromTypes(
        startTime: startOfDay,
        endTime: now,
        types: [HealthDataType.STEPS],
      );

      steps = stepData.fold<int>(0, (sum, dp) {
        if (dp.value is NumericHealthValue) {
          return sum + (dp.value as NumericHealthValue).numericValue.toInt();
        }
        return sum;
      });

      // --------------------------------------------
      // 칼로리
      // --------------------------------------------
      List<HealthDataPoint> calorieData = await _health.getHealthDataFromTypes(
        startTime: startOfDay,
        endTime: now,
        types: [HealthDataType.ACTIVE_ENERGY_BURNED],
      );

      calories = calorieData.fold<double>(0.0, (sum, dp) {
        if (dp.value is NumericHealthValue) {
          return sum + (dp.value as NumericHealthValue).numericValue;
        }
        return sum;
      });

      // --------------------------------------------
      // 수면
      // (전날 0시 ~ 오늘 12시)
      // --------------------------------------------
      final sleepStartTime = DateTime(now.year, now.month, now.day - 1, 0, 0);
      final sleepEndTime = DateTime(now.year, now.month, now.day, 12, 0);

      List<HealthDataPoint> sleepData = await _health.getHealthDataFromTypes(
        startTime: sleepStartTime,
        endTime: sleepEndTime,
        types: [HealthDataType.SLEEP_ASLEEP],
      );

      sleepHours = sleepData.fold<double>(0.0, (sum, dp) {
        final diff =
            dp.dateTo.difference(dp.dateFrom).inMinutes / 60.0; // 시간 변환
        return sum + diff;
      });


      if (steps == 0 && calories == 0.0 && sleepHours == 0.0) {
        debugPrint("데이터 없음 → 000000");
        applyFallbackValues();
        return;
      }

      notifyListeners();
    } catch (e) {

      debugPrint("HealthData fetch error: $e → 00000");
      applyFallbackValues();
    }
  }


  void applyFallbackValues() {
    steps = 2162;
    calories = 44.0;
    sleepHours = 2.4;
    notifyListeners();
  }
}
