import 'dart:math' as math;

/// Boatconnect-aligned metric helpers (ported from `server/app/metrics.py`).
/// DPS = speed_mps / (spm / 60)
const double earthRadiusM = 6371000.0;

double haversineM(double lat1, double lon1, double lat2, double lon2) {
  final p1 = lat1 * math.pi / 180.0;
  final p2 = lat2 * math.pi / 180.0;
  final dphi = (lat2 - lat1) * math.pi / 180.0;
  final dlmb = (lon2 - lon1) * math.pi / 180.0;
  final a = math.sin(dphi / 2) * math.sin(dphi / 2) +
      math.cos(p1) * math.cos(p2) * math.sin(dlmb / 2) * math.sin(dlmb / 2);
  final c = 2 * math.atan2(math.sqrt(a), math.sqrt(math.max(0.0, 1.0 - a)));
  return earthRadiusM * c;
}

double? dpsFromSpeedAndSpm(double speedMps, double? spm) {
  if (spm == null || spm <= 0) return null;
  return speedMps / (spm / 60.0);
}

class GpsFix {
  const GpsFix({
    required this.tsMs,
    required this.lat,
    required this.lon,
    this.speed,
    this.accuracy,
  });

  final int tsMs;
  final double lat;
  final double lon;
  final double? speed;
  final double? accuracy;
}

class ImuSample {
  const ImuSample({
    required this.tsMs,
    this.ax,
    this.ay,
    this.az,
  });

  final int tsMs;
  final double? ax;
  final double? ay;
  final double? az;
}

double? rollingSpeedMps(List<GpsFix> fixes, {int windowMs = 6000}) {
  if (fixes.isEmpty) return null;
  final lastTs = fixes.last.tsMs;
  final cutoff = lastTs - windowMs;
  final window = fixes.where((f) => f.tsMs >= cutoff).toList();
  if (window.length < 2) {
    final s = fixes.last.speed;
    return s != null && s >= 0 ? s : null;
  }

  final deviceSpeeds = <double>[];
  for (final f in window) {
    final s = f.speed;
    if (s != null && s >= 0) deviceSpeeds.add(s);
  }
  if (deviceSpeeds.length == window.length) {
    return deviceSpeeds.reduce((a, b) => a + b) / deviceSpeeds.length;
  }

  var totalM = 0.0;
  for (var i = 1; i < window.length; i++) {
    totalM += haversineM(
      window[i - 1].lat,
      window[i - 1].lon,
      window[i].lat,
      window[i].lon,
    );
  }
  final dtS = math.max(1e-3, (window.last.tsMs - window.first.tsMs) / 1000.0);
  return totalM / dtS;
}

double? _magnitudeMinusG(ImuSample s) {
  final ax = s.ax;
  final ay = s.ay;
  final az = s.az;
  if (ax == null || ay == null || az == null) return null;
  return math.sqrt(ax * ax + ay * ay + az * az) - 9.81;
}

double? estimateSpm(
  List<ImuSample> samples, {
  int windowMs = 30000,
  int minPeakGapMs = 380,
  double thresholdMps2 = 1.5,
}) {
  if (samples.isEmpty) return null;
  final lastTs = samples.last.tsMs;
  final cutoff = lastTs - windowMs;
  final win = samples.where((s) => s.tsMs >= cutoff).toList();
  if (win.length < 6) return null;

  var peaks = 0;
  int? lastPeakTs;
  var prevAbove = false;
  for (final s in win) {
    final m = _magnitudeMinusG(s);
    if (m == null) continue;
    final above = m > thresholdMps2;
    if (above && !prevAbove) {
      if (lastPeakTs == null || (s.tsMs - lastPeakTs) >= minPeakGapMs) {
        peaks++;
        lastPeakTs = s.tsMs;
      }
    }
    prevAbove = above;
  }

  final spanMin = math.max(1e-3, (win.last.tsMs - win.first.tsMs) / 60000.0);
  if (peaks > 0) return peaks / spanMin;
  return 0.0;
}

double totalDistanceM(Iterable<GpsFix> fixes) {
  final fs = fixes.toList();
  if (fs.length < 2) return 0.0;
  var total = 0.0;
  for (var i = 1; i < fs.length; i++) {
    total += haversineM(fs[i - 1].lat, fs[i - 1].lon, fs[i].lat, fs[i].lon);
  }
  return total;
}
