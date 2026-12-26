import 'package:flutter_tts/flutter_tts.dart';

import '../models/hotspot.dart';

class DriverVoiceService {
  final FlutterTts _tts = FlutterTts();
  final Future<void> Function(String text)? speakerOverride;

  bool isMuted = false;
  String? lastSpokenMessage;

  DateTime? _lastOverspeedSpokenAt;
  String? _lastFatalKey;
  bool _initialized = false;

  DriverVoiceService({this.speakerOverride});

  Future<void> _ensureInit() async {
    if (_initialized || speakerOverride != null) return;
    _initialized = true;
    try {
      await _tts.setLanguage('en-IN');
      await _tts.setSpeechRate(0.52);
      await _tts.setVolume(1.0);
      await _tts.setPitch(1.0);
    } catch (_) {
      // Ignore on unsupported/headless test platforms
    }
  }

  Future<void> _speak(String text) async {
    lastSpokenMessage = text;
    if (isMuted) return;
    if (speakerOverride != null) {
      await speakerOverride!(text);
      return;
    }
    await _ensureInit();
    try {
      await _tts.stop();
      await _tts.speak(text);
    } catch (_) {}
  }

  Future<bool> speakOverspeed(double speedKmh, int limitKmh) async {
    final now = DateTime.now();
    if (_lastOverspeedSpokenAt != null &&
        now.difference(_lastOverspeedSpokenAt!).inSeconds < 15) {
      return false;
    }
    _lastOverspeedSpokenAt = now;
    final msg =
        'Warning: Overspeeding at ${speedKmh.round()} kilometers per hour. Speed limit is $limitKmh.';
    await _speak(msg);
    return true;
  }

  void resetOverspeedCooldown() {
    _lastOverspeedSpokenAt = null;
  }

  Future<bool> speakFatalZone(
    HotspotSegment segment,
    double distanceMeters,
    bool isInside,
  ) async {
    final key = '${segment.segmentId}_${isInside ? "in" : "near"}';
    if (_lastFatalKey == key) return false;
    _lastFatalKey = key;

    final msg = isInside
        ? 'Alert: You are inside a high fatal zone. ${segment.histFatal} fatal crashes and ${segment.ruralFeederCount} village merges reported. Slow down.'
        : 'Caution: High fatal zone ahead in ${distanceMeters.round()} meters. ${segment.histFatal} fatal crashes reported.';
    await _speak(msg);
    return true;
  }

  void resetFatalZoneKey() {
    _lastFatalKey = null;
  }

  Future<void> stop() async {
    if (speakerOverride != null) return;
    try {
      await _tts.stop();
    } catch (_) {}
  }
}
