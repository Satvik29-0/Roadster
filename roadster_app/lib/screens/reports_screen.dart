import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/roadster_state.dart';
import '../theme/roadster_theme.dart';
import '../widgets/roadster_widgets.dart';
import 'segment_detail_screen.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  bool _onlyPdDirect = true;
  final _roadCtrl = TextEditingController(text: 'NH-16 Bhubaneswar-Cuttack');
  final _csvCtrl = TextEditingController(
    text:
        'lat,lon,severity,hour,weather,vehicle_type\n20.312,85.862,fatal,23,rain,heavy_truck\n20.313,85.863,grievous,22,clear,motorbike\n20.341,85.890,fatal,1,clear,heavy_truck',
  );
  Map<String, dynamic>? _csvResult;

  @override
  void dispose() {
    _roadCtrl.dispose();
    _csvCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<RoadsterState>();
    final orders = state.hotspots.where((h) {
      if (_onlyPdDirect) {
        return h.nhaiPdSanction.withinDirectPdLimit &&
            (h.riskTier == 'CRITICAL' || h.riskTier == 'HIGH');
      }
      return h.riskTier == 'CRITICAL' || h.riskTier == 'HIGH';
    }).toList();

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 24),
        children: [
          Text('NHAI Work Orders & Reports',
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 4),
          Text(
            'Ready-to-sign IRC BOQ sheets · Circular 12.25/2022 & 12.33/2023',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 12),

          // Filter Toggle
          Row(
            children: [
              ChoiceChip(
                label: const Text('PD Direct ≤ ₹25L'),
                selected: _onlyPdDirect,
                selectedColor: RoadsterColors.charcoal,
                labelStyle: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: _onlyPdDirect ? Colors.white : RoadsterColors.charcoal,
                ),
                onSelected: (_) => setState(() => _onlyPdDirect = true),
              ),
              const SizedBox(width: 8),
              ChoiceChip(
                label: const Text('All Critical & High'),
                selected: !_onlyPdDirect,
                selectedColor: RoadsterColors.charcoal,
                labelStyle: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color:
                      !_onlyPdDirect ? Colors.white : RoadsterColors.charcoal,
                ),
                onSelected: (_) => setState(() => _onlyPdDirect = false),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Work Order Cards
          ...orders.take(15).map((h) => Container(
                margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(
                  color: RoadsterColors.card,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: RoadsterColors.cardBorder),
                ),
                child: ListTile(
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => SegmentDetailScreen(segment: h),
                    ),
                  ),
                  title: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'NHAI-PD-TN-${h.segmentId}',
                          style: const TextStyle(
                              fontSize: 13.5, fontWeight: FontWeight.w800),
                        ),
                      ),
                      RiskBadge(tier: h.riskTier, compact: true),
                    ],
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      'BOQ ₹${h.packageCostLakhs}L · ${h.recommendedInterventions.length} IRC Items · ${h.nhaiPdSanction.sanctionTier}',
                      style: const TextStyle(
                          fontSize: 11.5, color: RoadsterColors.mutedText),
                    ),
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                ),
              )),

          const SizedBox(height: 16),
          // Custom Corridor CSV Ingest
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: RoadsterColors.card,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: RoadsterColors.cardBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Scale to Any Indian Highway (e-DAR CSV)',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _roadCtrl,
                  decoration: InputDecoration(
                    labelText: 'Highway Name',
                    isDense: true,
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _csvCtrl,
                  maxLines: 4,
                  style: const TextStyle(fontSize: 11.5, fontFamily: 'monospace'),
                  decoration: InputDecoration(
                    labelText: 'e-DAR Crash CSV',
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () async {
                      final r = await state.repository.ingestCorridorCsv(
                        roadName: _roadCtrl.text,
                        budgetLakhs: 25.0,
                        csvText: _csvCtrl.text,
                      );
                      setState(() => _csvResult = r);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: RoadsterColors.charcoal,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text('Score Corridor & Generate Budget Plan'),
                  ),
                ),
                if (_csvResult != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    'Scored ${_csvResult!['blocks_500m_scored']} blocks from ${_csvResult!['crashes_ingested']} crashes in ${_csvResult!['processing_latency_ms']} ms (100% IRC Compliant).',
                    style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: RoadsterColors.mintAccent),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
