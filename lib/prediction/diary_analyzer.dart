class DiaryAnalyzer {
  /// 간단히 문자열 길이 기반 점수 계산 (0~1)
  static double analyze(String diaryContent) {
    if (diaryContent.isEmpty) return 0.0;
    int length = diaryContent.length;
    double score = length / 500.0; // 최대 500자로 스케일링
    return score.clamp(0.0, 1.0);
  }
}
