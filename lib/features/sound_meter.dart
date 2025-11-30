import 'dart:async';
import 'package:flutter/material.dart';
import 'package:noise_meter/noise_meter.dart';

class SoundMeterProvider extends ChangeNotifier {
  bool _isRecording = false;
  double _db = 0;

  late NoiseMeter _noiseMeter;
  StreamSubscription<NoiseReading>? _noiseSubscription;

  SoundMeterProvider() {
    _noiseMeter = NoiseMeter();
  }

  double get db => _db;

  Future<void> start() async {
    if (_isRecording) return;
    _isRecording = true;

    try {
      _noiseSubscription = _noiseMeter.noise.listen(
            (reading) {
          // UI 스레드에서 업데이트
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _db = reading.meanDecibel;
            notifyListeners();
          });
        },
        onError: (err) {
          stop();
        },
        cancelOnError: true,
      );
    } catch (e) {
      debugPrint("NoiseMeter start error: $e");
      stop();
    }
  }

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
