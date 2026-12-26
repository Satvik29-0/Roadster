import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../models/hotspot.dart';
import '../providers/roadster_state.dart';
import '../theme/roadster_theme.dart';
import '../widgets/roadster_widgets.dart';
import 'segment_detail_screen.dart';

class CorridorMapScreen extends StatefulWidget {
  const CorridorMapScreen({super.key});

  @override
  State<CorridorMapScreen> createState() => _CorridorMapScreenState();
}

class _CorridorMapScreenState extends State<CorridorMapScreen> {
  final MapController _mapController = MapController();
  double _zoom = 10.4;
  String _filter = 'HIGH_FATAL';
  String _selectedIndiaState = 'All States';
  String _corridorJump = 'ALL_CORRIDORS';

  List<HotspotSegment> _filtered(List<HotspotSegment> all) {
    switch (_filter) {
      case 'HIGH_FATAL':
        return all
            .where((h) => h.riskTier == 'CRITICAL' && h.histFatal >= 2)
            .toList();
      case 'CRITICAL':
        return all.where((h) => h.riskTier == 'CRITICAL').toList();
      case 'HIGH':
        return all.where((h) => h.riskTier == 'HIGH').toList();
      case 'FEEDERS':
        return all.where((h) => h.ruralFeederCount > 0).toList();
      case 'NIGHT':
        return all.where((h) => h.nightRate >= 0.45).toList();
      default:
        return all;
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<RoadsterState>();
    final items = _filtered(state.hotspots);
    final byCorridor = <String, List<HotspotSegment>>{};
    for (final h in state.hotspots) {
      byCorridor.putIfAbsent(h.corridor, () => []).add(h);
    }
    for (final list in byCorridor.values) {
      list.sort((a, b) => a.kmBin500m.compareTo(b.kmBin500m));
    }

    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 10),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('All-India & NH-544 Map',
                          style: Theme.of(context).textTheme.titleLarge),
                      Text(
                        _filter == 'INDIA_HIGHWAYS'
                            ? '${state.indiaHighways.length} PM GatiShakti NH segments · $_selectedIndiaState'
                            : '${items.length} of ${state.hotspots.length} 500m blocks · OSM',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 38,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 18),
              children: [
                _chip(
                  'HIGH_FATAL',
                  'High-Fatal Critical (${state.hotspots.where((h) => h.riskTier == 'CRITICAL' && h.histFatal >= 2).length})',
                ),
                _chip(
                  'INDIA_HIGHWAYS',
                  'India Highways (${state.indiaHighways.length})',
                ),
                _chip('CRITICAL', 'All Critical (${state.criticalCount})'),
                _chip('HIGH', 'High (${state.highCount})'),
                _chip('ALL', 'All (${state.hotspots.length})'),
              ],
            ),
          ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 0),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _jumpChip('ALL_CORRIDORS', 'All 3 Corridors',
                        const LatLng(18.5, 79.5), 4.7),
                    _jumpChip('NH544', 'NH-544 (TN)',
                        const LatLng(10.98, 77.04), 10.2),
                    _jumpChip('NH65', 'NH-65 (Pune–Solapur)',
                        const LatLng(18.12, 74.85), 8.6),
                    _jumpChip('NH19', 'NH-19 (Barwa-Adda–Panagarh)',
                        const LatLng(23.68, 86.95), 9.2),
                  ],
                ),
              ),
            ),
          if (_filter == 'INDIA_HIGHWAYS' && state.indiaHighways.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 0),
              child: DropdownButtonFormField<String>(
                value: _selectedIndiaState,
                isDense: true,
                decoration: InputDecoration(
                  labelText: 'Filter by State / UT',
                  filled: true,
                  fillColor: RoadsterColors.card,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide:
                        const BorderSide(color: RoadsterColors.cardBorder),
                  ),
                ),
                items: [
                  'All States',
                  ...({
                    for (final hw in state.indiaHighways) hw.state
                  }.toList()
                    ..sort()),
                ]
                    .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                    .toList(),
                onChanged: (val) {
                  if (val == null) return;
                  setState(() => _selectedIndiaState = val);
                  if (val == 'All States') {
                    _mapController.move(const LatLng(21.5, 79.0), 4.6);
                  } else {
                    final match = state.indiaHighways
                        .where((h) => h.state == val && h.polylines.isNotEmpty)
                        .toList();
                    if (match.isNotEmpty) {
                      final pt = match.first.polylines.first.first;
                      _mapController.move(LatLng(pt[0], pt[1]), 6.8);
                    }
                  }
                },
              ),
            ),
          const SizedBox(height: 10),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 14),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(22),
                child: Stack(
                  children: [
                    FlutterMap(
                      mapController: _mapController,
                      options: MapOptions(
                        initialCenter: const LatLng(10.98, 77.04),
                        initialZoom: _zoom,
                        onPositionChanged: (pos, _) {
                          _zoom = pos.zoom;
                        },
                      ),
                      children: [
                        TileLayer(
                          urlTemplate:
                              'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                          userAgentPackageName: 'com.roadster.app',
                        ),
                        if (byCorridor.isNotEmpty)
                          PolylineLayer(
                            polylines: byCorridor.values
                                .map((pts) => Polyline(
                                      points: pts
                                          .map((h) => LatLng(h.lat, h.lon))
                                          .toList(),
                                      color: RoadsterColors.charcoal
                                          .withOpacity(0.55),
                                      strokeWidth: 3.5,
                                    ))
                                .toList(),
                          ),
                        if (_filter == 'INDIA_HIGHWAYS')
                          PolylineLayer(
                            polylines: state.indiaHighways
                                .where((hw) =>
                                    _selectedIndiaState == 'All States' ||
                                    hw.state == _selectedIndiaState)
                                .take(_selectedIndiaState == 'All States'
                                    ? 2200
                                    : 1500)
                                .expand((hw) => hw.polylines.map(
                                      (line) => Polyline(
                                        points: line
                                            .map((p) => LatLng(p[0], p[1]))
                                            .toList(),
                                        color: RoadsterColors.orange
                                            .withOpacity(0.72),
                                        strokeWidth:
                                            _selectedIndiaState == 'All States'
                                                ? 1.6
                                                : 2.6,
                                      ),
                                    ))
                                .toList(),
                          ),
                        if (_filter != 'INDIA_HIGHWAYS')
                          MarkerLayer(
                          markers: items.map((h) {
                            final c = RoadsterColors.forTier(h.riskTier);
                            final isCrit = h.riskTier == 'CRITICAL';
                            return Marker(
                              point: LatLng(h.lat, h.lon),
                              width: isCrit ? 22 : 12,
                              height: isCrit ? 22 : 12,
                              child: GestureDetector(
                                onTap: () => _showSegmentSheet(context, h),
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: c,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: Colors.white,
                                      width: isCrit ? 2.0 : 1.0,
                                    ),
                                  ),
                                  child: isCrit && h.histFatal >= 2
                                      ? Center(
                                          child: Text(
                                            '${h.histFatal}',
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 10,
                                              fontWeight: FontWeight.w900,
                                            ),
                                          ),
                                        )
                                      : null,
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                    // Zoom +/- controls
                    Positioned(
                      top: 12,
                      right: 12,
                      child: Column(
                        children: [
                          _zoomBtn(Icons.add, () {
                            final next = (_zoom + 1.0).clamp(5.0, 17.0);
                            _mapController.move(_mapController.camera.center, next);
                          }),
                          const SizedBox(height: 6),
                          _zoomBtn(Icons.remove, () {
                            final next = (_zoom - 1.0).clamp(5.0, 17.0);
                            _mapController.move(_mapController.camera.center, next);
                          }),
                        ],
                      ),
                    ),
                    // Legend pill
                    Positioned(
                      bottom: 12,
                      left: 12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: RoadsterColors.background.withOpacity(0.95),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: RoadsterColors.cardBorder),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _LegendDot(
                                color: RoadsterColors.critical, label: 'Crit'),
                            SizedBox(width: 8),
                            _LegendDot(
                                color: RoadsterColors.high, label: 'High'),
                            SizedBox(width: 8),
                            _LegendDot(
                                color: RoadsterColors.moderate, label: 'Mod'),
                            SizedBox(width: 8),
                            _LegendDot(color: RoadsterColors.low, label: 'Low'),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _jumpChip(String key, String label, LatLng target, double zoom) {
    final sel = _corridorJump == key;
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: ChoiceChip(
        label: Text(label),
        selected: sel,
        visualDensity: VisualDensity.compact,
        selectedColor: RoadsterColors.orange,
        backgroundColor: RoadsterColors.sandTint,
        labelStyle: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: sel ? Colors.white : RoadsterColors.charcoal,
        ),
        onSelected: (_) {
          setState(() => _corridorJump = key);
          _mapController.move(target, zoom);
        },
      ),
    );
  }

  Widget _zoomBtn(IconData icon, VoidCallback onTap) {
    return Material(
      color: RoadsterColors.background.withOpacity(0.95),
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: RoadsterColors.cardBorder),
          ),
          child: Icon(icon, size: 18, color: RoadsterColors.charcoal),
        ),
      ),
    );
  }

  Widget _chip(String key, String label) {
    final selected = _filter == key;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        selectedColor: RoadsterColors.charcoal,
        backgroundColor: RoadsterColors.sandTint,
        labelStyle: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: selected ? Colors.white : RoadsterColors.charcoal,
        ),
        onSelected: (_) {
          setState(() => _filter = key);
          if (key == 'INDIA_HIGHWAYS') {
            _mapController.move(const LatLng(21.5, 79.0), 4.6);
          } else {
            _mapController.move(const LatLng(10.98, 77.04), 10.4);
          }
        },
      ),
    );
  }

  void _showSegmentSheet(BuildContext context, HotspotSegment h) {
    showModalBottomSheet(
      context: context,
      backgroundColor: RoadsterColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    h.segmentId,
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.w800),
                  ),
                ),
                RiskBadge(tier: h.riskTier),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Deaths: ${h.histFatal} fatal (${h.histSevere} severe) · Risk: ${h.compositeRiskScore}/100 · Feeders: ${h.ruralFeederCount}',
              style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: RoadsterColors.critical),
            ),
            const SizedBox(height: 10),
            Text(
              'MoRTH Status: ${h.morthBlackspotMeter.status} · Package ₹${h.packageCostLakhs}L (CMF ${h.packageCombinedCmf})',
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => SegmentDetailScreen(segment: h),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: RoadsterColors.charcoal,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text('Open Intervention Studio & Work Order',
                    style: TextStyle(fontWeight: FontWeight.w700)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;
  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(label,
            style:
                const TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
      ],
    );
  }
}
