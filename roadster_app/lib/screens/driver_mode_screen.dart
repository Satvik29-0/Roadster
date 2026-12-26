import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../models/hotspot.dart';
import '../providers/roadster_state.dart';
import '../services/driver_telemetry_service.dart';
import '../services/driver_voice_service.dart';
import '../theme/roadster_theme.dart';

class DriverModeScreen extends StatefulWidget {
  const DriverModeScreen({super.key});

  @override
  State<DriverModeScreen> createState() => _DriverModeScreenState();
}

class _DriverModeScreenState extends State<DriverModeScreen> {
  final MapController _mapController = MapController();
  final DriverVoiceService _voice = DriverVoiceService();
  Timer? _simTimer;
  bool _isSimDriving = false;
  int _routeIndex = 0;
  double _currentSpeedKmh = 62.0;
  double _zoom = 13.0;
  List<HotspotSegment> _orderedRoute = [];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final state = context.read<RoadsterState>();
    if (_orderedRoute.isEmpty && state.hotspots.isNotEmpty) {
      _orderedRoute = [...state.hotspots]
        ..sort((a, b) => a.kmBin500m.compareTo(b.kmBin500m));
      final peakIdx = _orderedRoute
          .indexWhere((h) => h.riskTier == 'CRITICAL' && h.histFatal >= 2);
      _routeIndex = peakIdx > 4 ? peakIdx - 4 : 0;
    }
  }

  @override
  void dispose() {
    _simTimer?.cancel();
    _voice.stop();
    super.dispose();
  }

  void _toggleSimDrive() {
    if (_isSimDriving) {
      _simTimer?.cancel();
      setState(() => _isSimDriving = false);
      return;
    }
    setState(() => _isSimDriving = true);
    _simTimer = Timer.periodic(const Duration(milliseconds: 900), (_) {
      if (!mounted || _orderedRoute.isEmpty) return;
      setState(() {
        _routeIndex = (_routeIndex + 1) % _orderedRoute.length;
      });
      final pos = _orderedRoute[_routeIndex];
      try {
        _mapController.move(LatLng(pos.lat, pos.lon), _zoom);
      } catch (_) {}
      _checkAndSpeakAlerts();
    });
  }

  void _jumpToFatalZone() {
    if (_orderedRoute.isEmpty) return;
    final idx = _orderedRoute
        .indexWhere((h) => h.riskTier == 'CRITICAL' && h.histFatal >= 2);
    if (idx >= 0) {
      setState(() => _routeIndex = idx);
      final pos = _orderedRoute[idx];
      try {
        _mapController.move(LatLng(pos.lat, pos.lon), 13.5);
      } catch (_) {}
      _checkAndSpeakAlerts();
    }
  }

  Future<void> _checkAndSpeakAlerts() async {
    if (_orderedRoute.isEmpty) return;
    final state = context.read<RoadsterState>();
    final cur = _orderedRoute[_routeIndex];
    final snap = DriverTelemetryService.evaluate(
      lat: cur.lat,
      lon: cur.lon,
      currentSpeedKmh: _currentSpeedKmh,
      segments: state.hotspots,
    );

    if (snap.isOverspeeding) {
      await _voice.speakOverspeed(
          snap.currentSpeedKmh, snap.activeSpeedLimitKmh);
    } else {
      _voice.resetOverspeedCooldown();
    }

    if (snap.fatalProximity != FatalZoneProximity.clear &&
        snap.nearestFatalZone != null) {
      await _voice.speakFatalZone(
        snap.nearestFatalZone!,
        snap.nearestFatalZoneDistM,
        snap.fatalProximity == FatalZoneProximity.inside,
      );
    } else {
      _voice.resetFatalZoneKey();
    }
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<RoadsterState>();
    final cur = _orderedRoute.isNotEmpty
        ? _orderedRoute[_routeIndex]
        : state.peakHotspot;

    final lat = cur?.lat ?? 10.96104;
    final lon = cur?.lon ?? 77.028002;
    final snap = DriverTelemetryService.evaluate(
      lat: lat,
      lon: lon,
      currentSpeedKmh: _currentSpeedKmh,
      segments: state.hotspots,
    );

    final fatalPins = state.hotspots
        .where((h) => h.riskTier == 'CRITICAL' && h.histFatal >= 2)
        .toList();

    return Scaffold(
      backgroundColor: const Color(0xFF0E1013),
      body: SafeArea(
        child: Column(
          children: [
            // Top HUD Header
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.asset(
                      'assets/images/roadster_logo.jpg',
                      width: 34,
                      height: 34,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'ROADSTER CO-PILOT',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14.5,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.5,
                          ),
                        ),
                        Text(
                          'Live Driver Map & Voice Alerts',
                          style: TextStyle(
                            color: Color(0xFF9C9890),
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                  ActionChip(
                    avatar: Icon(
                      _voice.isMuted
                          ? Icons.volume_off_rounded
                          : Icons.volume_up_rounded,
                      size: 15,
                      color: Colors.white,
                    ),
                    label: Text(_voice.isMuted ? 'Muted' : 'Voice On'),
                    visualDensity: VisualDensity.compact,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    backgroundColor: _voice.isMuted
                        ? const Color(0xFF2B2E35)
                        : RoadsterColors.orange,
                    labelStyle: const TextStyle(
                      color: Colors.white,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                    ),
                    side: BorderSide.none,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20)),
                    onPressed: () {
                      setState(() => _voice.isMuted = !_voice.isMuted);
                      if (_voice.isMuted) _voice.stop();
                    },
                  ),
                  const SizedBox(width: 6),
                  OutlinedButton(
                    onPressed: () {
                      _voice.stop();
                      state.toggleDriverMode(false);
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: BorderSide(color: Colors.white.withOpacity(0.25)),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
                      minimumSize: const Size(0, 32),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20)),
                    ),
                    child: const Text('Officer',
                        style: TextStyle(fontSize: 11.5)),
                  ),
                ],
              ),
            ),

            // Full-Bleed Live Map with Overlaid Alerts & Speedometer
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(22),
                  child: Stack(
                    children: [
                      FlutterMap(
                        mapController: _mapController,
                        options: MapOptions(
                          initialCenter: LatLng(lat, lon),
                          initialZoom: _zoom,
                          onPositionChanged: (pos, _) => _zoom = pos.zoom,
                        ),
                        children: [
                          TileLayer(
                            urlTemplate:
                                'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                            userAgentPackageName: 'com.roadster.app',
                          ),
                          if (_orderedRoute.isNotEmpty)
                            PolylineLayer(
                              polylines: [
                                Polyline(
                                  points: _orderedRoute
                                      .map((h) => LatLng(h.lat, h.lon))
                                      .toList(),
                                  color:
                                      RoadsterColors.charcoal.withOpacity(0.7),
                                  strokeWidth: 4.5,
                                ),
                              ],
                            ),
                          // Geofence Halo around High-Fatal Zones
                          CircleLayer(
                            circles: fatalPins.map((h) {
                              final isActive =
                                  snap.nearestFatalZone?.segmentId ==
                                      h.segmentId;
                              return CircleMarker(
                                point: LatLng(h.lat, h.lon),
                                radius: 500,
                                useRadiusInMeter: true,
                                color: RoadsterColors.critical
                                    .withOpacity(isActive ? 0.25 : 0.12),
                                borderColor: RoadsterColors.critical
                                    .withOpacity(isActive ? 0.85 : 0.4),
                                borderStrokeWidth: isActive ? 2.5 : 1.0,
                              );
                            }).toList(),
                          ),
                          MarkerLayer(
                            markers: [
                              ...fatalPins.map(
                                (h) => Marker(
                                  point: LatLng(h.lat, h.lon),
                                  width: 24,
                                  height: 24,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: RoadsterColors.critical,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                          color: Colors.white, width: 2),
                                    ),
                                    child: Center(
                                      child: Text(
                                        '${h.histFatal}',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w900,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              // Live Driver Vehicle Marker + Speed Tag
                              Marker(
                                point: LatLng(lat, lon),
                                width: 90,
                                height: 64,
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 7, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: snap.isOverspeeding
                                            ? RoadsterColors.critical
                                            : RoadsterColors.charcoal,
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(
                                            color: Colors.white, width: 1.5),
                                      ),
                                      child: Text(
                                        '${_currentSpeedKmh.round()} km/h',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 10,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Container(
                                      width: 24,
                                      height: 24,
                                      decoration: BoxDecoration(
                                        color: snap.isOverspeeding
                                            ? RoadsterColors.critical
                                            : const Color(0xFF1D7AFC),
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                            color: Colors.white, width: 2.5),
                                      ),
                                      child: const Icon(
                                          Icons.navigation_rounded,
                                          color: Colors.white,
                                          size: 13),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),

                      // Live Overlaid Alert Banners at Top of Map
                      Positioned(
                        top: 10,
                        left: 10,
                        right: 54,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (snap.isOverspeeding)
                              Container(
                                margin: const EdgeInsets.only(bottom: 6),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 10),
                                decoration: BoxDecoration(
                                  color:
                                      RoadsterColors.critical.withOpacity(0.95),
                                  borderRadius: BorderRadius.circular(14),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.3),
                                      blurRadius: 10,
                                    ),
                                  ],
                                ),
                                child: Row(
                                  children: [
                                    const Icon(Icons.speed_rounded,
                                        color: Colors.white, size: 22),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        'OVERSPEEDING +${snap.excessSpeedKmh.round()} km/h · Limit ${snap.activeSpeedLimitKmh}',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w900,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            if (snap.fatalProximity !=
                                    FatalZoneProximity.clear &&
                                snap.nearestFatalZone != null)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 10),
                                decoration: BoxDecoration(
                                  color: (snap.fatalProximity ==
                                              FatalZoneProximity.inside
                                          ? const Color(0xFF9E1C0C)
                                          : RoadsterColors.orange)
                                      .withOpacity(0.95),
                                  borderRadius: BorderRadius.circular(14),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.3),
                                      blurRadius: 10,
                                    ),
                                  ],
                                ),
                                child: Row(
                                  children: [
                                    const Icon(Icons.warning_amber_rounded,
                                        color: Colors.white, size: 22),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        snap.fatalProximity ==
                                                FatalZoneProximity.inside
                                            ? 'HIGH-FATAL ZONE · ${snap.nearestFatalZone!.histFatal} Deaths · ${snap.nearestFatalZone!.ruralFeederCount} Merges'
                                            : 'FATAL ZONE IN ${snap.nearestFatalZoneDistM.round()} m · ${snap.nearestFatalZone!.histFatal} Deaths',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w900,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),

                      // Map Zoom & Re-Center Controls
                      Positioned(
                        top: 10,
                        right: 10,
                        child: Column(
                          children: [
                            _mapBtn(Icons.add, () {
                              final next = (_zoom + 1.0).clamp(5.0, 17.0);
                              _mapController.move(
                                  _mapController.camera.center, next);
                            }),
                            const SizedBox(height: 6),
                            _mapBtn(Icons.remove, () {
                              final next = (_zoom - 1.0).clamp(5.0, 17.0);
                              _mapController.move(
                                  _mapController.camera.center, next);
                            }),
                            const SizedBox(height: 6),
                            _mapBtn(Icons.my_location_rounded, () {
                              _mapController.move(LatLng(lat, lon), 13.5);
                            }),
                          ],
                        ),
                      ),

                      // Floating Speedometer + Speed Limit Sign (Bottom-Left)
                      Positioned(
                        bottom: 12,
                        left: 12,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: const Color(0xFF141619).withOpacity(0.92),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: snap.isOverspeeding
                                  ? RoadsterColors.critical
                                  : Colors.white.withOpacity(0.15),
                              width: snap.isOverspeeding ? 2 : 1,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Text(
                                    'CURRENT SPEED',
                                    style: TextStyle(
                                      color: Color(0xFF9C9890),
                                      fontSize: 9,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.baseline,
                                    textBaseline: TextBaseline.alphabetic,
                                    children: [
                                      Text(
                                        '${_currentSpeedKmh.round()}',
                                        style: TextStyle(
                                          color: snap.isOverspeeding
                                              ? RoadsterColors.critical
                                              : Colors.white,
                                          fontSize: 28,
                                          fontWeight: FontWeight.w900,
                                          height: 1.0,
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      const Text(
                                        'km/h',
                                        style: TextStyle(
                                          color: Color(0xFF9C9890),
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              const SizedBox(width: 12),
                              Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                      color: RoadsterColors.critical, width: 4),
                                ),
                                child: Center(
                                  child: Text(
                                    '${snap.activeSpeedLimitKmh}',
                                    style: const TextStyle(
                                      color: RoadsterColors.charcoal,
                                      fontSize: 15,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Compact Bottom Drive & Voice Control Dock
            Container(
              margin: const EdgeInsets.fromLTRB(12, 10, 12, 10),
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
              decoration: BoxDecoration(
                color: const Color(0xFF1A1D22),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: Colors.white.withOpacity(0.08)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      const Text('Speed',
                          style: TextStyle(
                              color: Color(0xFFD0CEC9),
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700)),
                      Expanded(
                        child: Slider(
                          value: _currentSpeedKmh,
                          min: 30,
                          max: 130,
                          activeColor: snap.isOverspeeding
                              ? RoadsterColors.critical
                              : RoadsterColors.orange,
                          onChanged: (v) {
                            setState(() => _currentSpeedKmh = v);
                            _checkAndSpeakAlerts();
                          },
                        ),
                      ),
                      Text(
                        snap.nearestSegment?.segmentId ?? 'NH-544',
                        style: const TextStyle(
                          color: Color(0xFF9C9890),
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: _toggleSimDrive,
                          icon: Icon(
                            _isSimDriving
                                ? Icons.pause_rounded
                                : Icons.play_arrow_rounded,
                            size: 18,
                          ),
                          label: Text(
                            _isSimDriving ? 'Pause Drive' : 'Simulate Drive',
                            style: const TextStyle(fontSize: 12),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: RoadsterColors.orange,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: _jumpToFatalZone,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: BorderSide(
                                color: Colors.white.withOpacity(0.25)),
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                          child: const Text(
                            'Jump to Fatal Zone',
                            style: TextStyle(fontSize: 12),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _mapBtn(IconData icon, VoidCallback onTap) {
    return Material(
      color: const Color(0xFF141619).withOpacity(0.9),
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.white.withOpacity(0.18)),
          ),
          child: Icon(icon, size: 18, color: Colors.white),
        ),
      ),
    );
  }
}
