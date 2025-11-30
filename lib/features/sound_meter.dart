import 'dart:async';
import 'package:flutter/material.dart';
import 'package:noise_meter/noise_meter.dart';

class SoundMeterProvider extends ChangeNotifier {
  bool _isRecording = false;
  double _db = 0.0;

  late NoiseMeter _noiseMeter;
  StreamSubscription<NoiseReading>? _noiseSubscription;

  SoundMeterProvider() {
    _noiseMeter = NoiseMeter();
  }

  double get db => _db;

  /// 소음 측정 시작
  Future<void> start() async {
    if (_isRecording) return;
    _isRecording = true;

    try {
      _noiseSubscription = _noiseMeter.noise.listen(
            (reading) {
          // 이벤트가 들어올 때마다 바로 값 업데이트
          _db = reading.meanDecibel;
          notifyListeners();
        },
        onError: (err) {
          debugPrint("NoiseMeter error: $err");
          stop();
        },
        cancelOnError: true,
      );
    } catch (e) {
      debugPrint("NoiseMeter start error: $e");
      stop();
    }
  }

  /// 소음 측정 종료
  void stop() {
    _noiseSubscription?.cancel();
    _isRecording = false;
    notifyListeners();
  }

  @override
  void dispose() {
    stop();
    super.dispose();
  }
}
