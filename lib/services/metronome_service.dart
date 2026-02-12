import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_soloud/flutter_soloud.dart';

class MetronomeService {
  final SoLoud _soLoud = SoLoud.instance;
  AudioSource? _strongBeatSfx;
  AudioSource? _weakBeatSfx;
  bool _isInitialized = false;
  Timer? _timer;

  int _beatCounter = 0;

  Future<void> init() async {
    if (_isInitialized) {
      return;
    }
    await _soLoud.init();
    await _loadSounds();
    _isInitialized = true;
  }

  Future<void> _loadSounds() async {
    try {
      _strongBeatSfx = await _soLoud.loadAsset('assets/click.mp3');
      _weakBeatSfx = await _soLoud.loadAsset('assets/clack.mp3');
    } catch (e) {
      // In a real app, handle this error more gracefully
      debugPrint('Error loading sounds: $e');
    }
  }

  void start({required int tempo, required int timeSignatureTop}) {
    if (!_isInitialized) {
      return;
    }
    if (_timer?.isActive == true) {
      return;
    }
    
    stop(); // Ensure any existing timer is stopped before starting a new one
    _beatCounter = 0;
    final double interval = 60.0 / tempo;

    _timer = Timer.periodic(Duration(milliseconds: (interval * 1000).round()), (timer) {
      if (_strongBeatSfx == null || _weakBeatSfx == null) {
        return;
      }

      if (_beatCounter % timeSignatureTop == 0) {
        _soLoud.play(_strongBeatSfx!);
      } else {
        _soLoud.play(_weakBeatSfx!);
      }
      _beatCounter++;
    });
  }

  void stop() {
    if (_timer?.isActive ?? false) {
      _timer?.cancel();
    }
    _beatCounter = 0;
  }

  bool get isPlaying => _timer?.isActive ?? false;

  void dispose() {
    stop();
    _soLoud.deinit();
  }
}
