class PanicDataHelper {
  /// 데이터 기반 간단 예측: 모든 수치 평균값을 0~1로 정규화 후 평균
  static Future<double> predict(Map<String, dynamic> data) async {
    double stepsScore = (data['steps'] ?? 0) / 20000.0;
    double caloriesScore = (data['calories'] ?? 0) / 3000.0;
    double sleepScore = (data['sleepHours'] ?? 0) / 12.0;
    num soundScore = 1 - ((data['soundDb'] ?? 0) / 100.0);
    num tempScore = 1 - ((data['temperature'] ?? 0) / 40.0);
    double diaryScore = data['diaryScore'] ?? 0.0;

    double result = (stepsScore + caloriesScore + sleepScore + soundScore + tempScore + diaryScore) / 6.0;
    return result.clamp(0.0, 1.0);
  }
}
