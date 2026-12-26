import 'dart:math';

import '../models/hotspot.dart';

enum FatalZoneProximity { clear, approaching, inside }

class DriverTelemetrySnapshot {
  final HotspotSegment? nearestSegment;
  final double nearestSegmentDistM;
  final HotspotSegment? nearestFatalZone;
  final double nearestFatalZoneDistM;
  final int activeSpeedLimitKmh;
  final double currentSpeedKmh;
  final bool isOverspeeding;
  final double excessSpeedKmh;
  final FatalZoneProximity fatalProximity;

  const DriverTelemetrySnapshot({
    required this.nearestSegment,
    required this.nearestSegmentDistM,
    required this.nearestFatalZone,
    required this.nearestFatalZoneDistM,
    required this.activeSpeedLimitKmh,
    required this.currentSpeedKmh,
    required this.isOverspeeding,
    required this.excessSpeedKmh,
    required this.fatalProximity,
  });
}

class DriverAlertEvent {
  final DateTime timestamp;
  final String title;
  final String message;
  final bool isCritical;

  const DriverAlertEvent({
    required this.timestamp,
    required this.title,
    required this.message,
    required this.isCritical,
  });
}

class DriverTelemetryService {
  static const double approachingThresholdM = 1500.0;
  static const double insideThresholdM = 500.0;

  static double haversineMeters(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    const r = 6371000.0;
    final p1 = lat1 * pi / 180.0;
    final p2 = lat2 * pi / 180.0;
    final dp = (lat2 - lat1) * pi / 180.0;
    final dl = (lon2 - lon1) * pi / 180.0;
    final a = sin(dp / 2) * sin(dp / 2) +
        cos(p1) * cos(p2) * sin(dl / 2) * sin(dl / 2);
    return 2.0 * r * asin(min(1.0, sqrt(a)));
  }

  static DriverTelemetrySnapshot evaluate({
    required double lat,
    required double lon,
    required double currentSpeedKmh,
    required List<HotspotSegment> segments,
  }) {
    if (segments.isEmpty) {
      return DriverTelemetrySnapshot(
        nearestSegment: null,
        nearestSegmentDistM: double.infinity,
        nearestFatalZone: null,
        nearestFatalZoneDistM: double.infinity,
        activeSpeedLimitKmh: 80,
        currentSpeedKmh: currentSpeedKmh,
        isOverspeeding: currentSpeedKmh > 80,
        excessSpeedKmh: max(0.0, currentSpeedKmh - 80),
        fatalProximity: FatalZoneProximity.clear,
      );
    }

    HotspotSegment? nearest;
    double nearestDist = double.infinity;

    HotspotSegment? nearestFatal;
    double nearestFatalDist = double.infinity;

    for (final seg in segments) {
      final d = haversineMeters(lat, lon, seg.lat, seg.lon);
      if (d < nearestDist) {
        nearestDist = d;
        nearest = seg;
      }
      if (seg.riskTier == 'CRITICAL' && seg.histFatal >= 2) {
        if (d < nearestFatalDist) {
          nearestFatalDist = d;
          nearestFatal = seg;
        }
      }
    }

    // Fallback to any CRITICAL segment if none have >=2 deaths
    if (nearestFatal == null) {
      for (final seg in segments) {
        if (seg.riskTier == 'CRITICAL') {
          final d = haversineMeters(lat, lon, seg.lat, seg.lon);
          if (d < nearestFatalDist) {
            nearestFatalDist = d;
            nearestFatal = seg;
          }
        }
      }
    }

    final limit = nearest?.designSpeedKmh ?? 80;
    final over = currentSpeedKmh > limit;
    final excess = over ? (currentSpeedKmh - limit) : 0.0;

    FatalZoneProximity prox = FatalZoneProximity.clear;
    if (nearestFatal != null) {
      if (nearestFatalDist <= insideThresholdM) {
        prox = FatalZoneProximity.inside;
      } else if (nearestFatalDist <= approachingThresholdM) {
        prox = FatalZoneProximity.approaching;
      }
    }

    return DriverTelemetrySnapshot(
      nearestSegment: nearest,
      nearestSegmentDistM: nearestDist,
      nearestFatalZone: nearestFatal,
      nearestFatalZoneDistM: nearestFatalDist,
      activeSpeedLimitKmh: limit,
      currentSpeedKmh: currentSpeedKmh,
      isOverspeeding: over,
      excessSpeedKmh: excess,
      fatalProximity: prox,
    );
  }
}
