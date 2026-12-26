import 'package:flutter/material.dart';

import '../models/hotspot.dart';
import '../theme/roadster_theme.dart';
import '../widgets/roadster_widgets.dart';

class SegmentDetailScreen extends StatelessWidget {
  final HotspotSegment segment;

  const SegmentDetailScreen({super.key, required this.segment});

  @override
  Widget build(BuildContext context) {
    final vtp = segment.villageTransitionPlan;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          segment.segmentId,
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(child: RiskBadge(tier: segment.riskTier)),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
        children: [
          // Risk Summary Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: RoadsterColors.charcoal,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Composite Risk ${segment.compositeRiskScore}/100  ·  ML Prob ${(segment.mlRiskProb * 100).toStringAsFixed(1)}%',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 6),
                Text(
                  'Speed-Shock: ${segment.speedShockScore} · Curve Surprise: ${segment.curveSurpriseIndex} · Design Speed: ${segment.designSpeedKmh} km/h',
                  style: const TextStyle(
                      color: Color(0xFFD0CEC9), fontSize: 12),
                ),
                const SizedBox(height: 8),
                Text(
                  'History: ${segment.histCrashes} crashes (${segment.histFatal} fatal, ${segment.histSevere} severe) · Night ${(segment.nightRate * 100).toStringAsFixed(0)}%',
                  style: const TextStyle(
                      color: RoadsterColors.orange,
                      fontSize: 12,
                      fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // TreeSHAP Drivers
          if (segment.rootCauses.isNotEmpty) ...[
            Text('TreeSHAP Root Causes',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: RoadsterColors.card,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: RoadsterColors.cardBorder),
              ),
              child: Column(
                children: segment.rootCauses.map((d) {
                  final pct = (d.impact.abs() / 1.0).clamp(0.08, 1.0);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(d.readableLabel,
                                  style: const TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700)),
                            ),
                            Text('+${d.impact.toStringAsFixed(3)}',
                                style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                    color: RoadsterColors.orange)),
                          ],
                        ),
                        const SizedBox(height: 4),
                        LinearProgressIndicator(
                          value: pct,
                          minHeight: 6,
                          borderRadius: BorderRadius.circular(6),
                          backgroundColor: RoadsterColors.sandTint,
                          color: RoadsterColors.orange,
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 16),
          ],

          // Recommended IRC BOQ
          Text(
            'IRC Work Order BOQ (₹${segment.packageCostLakhs}L · CMF ${segment.packageCombinedCmf})',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          ...segment.recommendedInterventions.map((i) => Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: RoadsterColors.card,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: RoadsterColors.cardBorder),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.check_circle_outline_rounded,
                        color: RoadsterColors.mintAccent, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(i.name,
                              style: const TextStyle(
                                  fontSize: 13, fontWeight: FontWeight.w700)),
                          Text(
                            '${i.ircCode} · Deploy in ${i.deploymentDays} days · CMF ${i.cmf}',
                            style: const TextStyle(
                                fontSize: 11, color: RoadsterColors.mutedText),
                          ),
                        ],
                      ),
                    ),
                    Text('₹${i.costLakhs}L',
                        style: const TextStyle(
                            fontSize: 13, fontWeight: FontWeight.w800)),
                  ],
                ),
              )),

          // Guardrail Blocked Notice
          if (segment.guardrailsBlocked.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: RoadsterColors.softForTier('CRITICAL'),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  const Icon(Icons.gpp_good_rounded,
                      color: RoadsterColors.critical, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      segment.guardrailsBlocked.first.reason,
                      style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: RoadsterColors.critical),
                    ),
                  ),
                ],
              ),
            ),
          ],

          // Village Transition 300m-200m-100m
          if (vtp != null && vtp.applicable) ...[
            const SizedBox(height: 16),
            Text('300m–200m–100m Village Slowdown Plan',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: RoadsterColors.peachTint.withOpacity(0.6),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('300m: ${vtp.zone300m}',
                      style: const TextStyle(fontSize: 12)),
                  const SizedBox(height: 6),
                  Text('200m: ${vtp.zone200m}',
                      style: const TextStyle(fontSize: 12)),
                  const SizedBox(height: 6),
                  Text('100m: ${vtp.zone100m}',
                      style: const TextStyle(fontSize: 12)),
                ],
              ),
            ),
          ],

          // Honesty Card & Authority
          const SizedBox(height: 16),
          Text('Honesty Card & NHAI Sanction',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: RoadsterColors.card,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: RoadsterColors.cardBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Confidence: ${segment.honestyCard.confidence} · ${segment.nhaiPdSanction.sanctionAuthority}',
                  style: const TextStyle(
                      fontSize: 12.5, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 6),
                ...segment.honestyCard.caveats.map((c) => Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text('• $c',
                          style: const TextStyle(
                              fontSize: 11.5,
                              color: RoadsterColors.mutedText)),
                    )),
                const Divider(height: 16),
                Text(
                  'Nearest Toll: ${segment.emergencyAndAuthority.nearestTollPlaza} (${segment.emergencyAndAuthority.nearestTollDistKm} km)\nPatrol: ${segment.emergencyAndAuthority.helplinePatrol}',
                  style: const TextStyle(
                      fontSize: 12, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
