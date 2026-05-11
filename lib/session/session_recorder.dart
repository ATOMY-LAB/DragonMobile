import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:sensors_plus/sensors_plus.dart';

import '../metrics/paddle_metrics.dart';

const int _maxGpsFixes = 12000;
const int _maxImuSamples = 50000;

/// Local-only GPS + IMU capture with boatconnect-style live metrics (no server).
class SessionRecorder extends ChangeNotifier {
  bool _recording = false;
  String? _lastError;

  StreamSubscription<Position>? _posSub;
  StreamSubscription<AccelerometerEvent>? _accSub;
  Timer? _imuTicker;
  Timer? _metricsTicker;

  final List<GpsFix> _gpsFixes = [];
  final List<ImuSample> _imuSamples = [];

  AccelerometerEvent? _lastAcc;

  int? _sessionStartMs;

  double? _speedMps;
  double? _spm;
  double? _dpsM;
  double _distanceM = 0;

  bool get isRecording => _recording;
  String? get lastError => _lastError;

  double? get speedMps => _speedMps;
  double? get spm => _spm;
  double? get dpsM => _dpsM;
  double get distanceM => _distanceM;

  Duration get elapsed {
    final start = _sessionStartMs;
    if (start == null) return Duration.zero;
    return Duration(
      milliseconds: DateTime.now().millisecondsSinceEpoch - start,
    );
  }

  final int _imuHz = 10;
  Duration get _imuInterval =>
      Duration(milliseconds: (1000 / _imuHz.clamp(1, 50)).round());

  Future<bool> start() async {
    _lastError = null;
    if (_recording) return true;

    final serviceOn = await Geolocator.isLocationServiceEnabled();
    if (!serviceOn) {
      _lastError = 'Location services are disabled.';
      notifyListeners();
      return false;
    }

    LocationPermission perm = await Geolocator.checkPermission();
    if (perm == LocationPermission.denied) {
      perm = await Geolocator.requestPermission();
    }
    if (perm == LocationPermission.denied ||
        perm == LocationPermission.deniedForever) {
      _lastError = 'Location permission denied.';
      notifyListeners();
      return false;
    }

    _gpsFixes.clear();
    _imuSamples.clear();
    _sessionStartMs = DateTime.now().millisecondsSinceEpoch;
    _speedMps = null;
    _spm = null;
    _dpsM = null;
    _distanceM = 0;
    _recording = true;
    notifyListeners();

    const settings = LocationSettings(
      accuracy: LocationAccuracy.best,
      distanceFilter: 3,
    );

    _posSub = Geolocator.getPositionStream(locationSettings: settings).listen(
      (pos) {
        if (!_recording) return;
        final ts = pos.timestamp.millisecondsSinceEpoch;
        _gpsFixes.add(GpsFix(
          tsMs: ts,
          lat: pos.latitude,
          lon: pos.longitude,
          accuracy: pos.accuracy,
          speed: pos.speed,
        ));
        while (_gpsFixes.length > _maxGpsFixes) {
          _gpsFixes.removeAt(0);
        }
      },
      onError: (e) {
        _lastError = 'GPS stream error: $e';
        notifyListeners();
      },
    );

    _accSub = accelerometerEventStream().listen((e) => _lastAcc = e);

    _imuTicker = Timer.periodic(_imuInterval, (_) {
      if (!_recording) return;
      final a = _lastAcc;
      if (a == null) return;
      final ts = DateTime.now().millisecondsSinceEpoch;
      _imuSamples.add(ImuSample(tsMs: ts, ax: a.x, ay: a.y, az: a.z));
      while (_imuSamples.length > _maxImuSamples) {
        _imuSamples.removeAt(0);
      }
    });

    _metricsTicker = Timer.periodic(const Duration(milliseconds: 250), (_) {
      if (!_recording) return;
      _recomputeMetrics();
      notifyListeners();
    });

    return true;
  }

  void _recomputeMetrics() {
    _speedMps = rollingSpeedMps(_gpsFixes);
    _spm = estimateSpm(_imuSamples);
    final sp = _spm;
    final spd = _speedMps;
    if (spd != null && sp != null && sp > 0) {
      _dpsM = dpsFromSpeedAndSpm(spd, sp);
    } else {
      _dpsM = null;
    }
    _distanceM = totalDistanceM(_gpsFixes);
  }

  Future<void> stop() async {
    if (!_recording) return;
    _recording = false;

    await _posSub?.cancel();
    await _accSub?.cancel();
    _imuTicker?.cancel();
    _metricsTicker?.cancel();
    _posSub = null;
    _accSub = null;
    _imuTicker = null;
    _metricsTicker = null;

    _sessionStartMs = null;
    _gpsFixes.clear();
    _imuSamples.clear();
    _speedMps = null;
    _spm = null;
    _dpsM = null;
    _distanceM = 0;

    notifyListeners();
  }
}
