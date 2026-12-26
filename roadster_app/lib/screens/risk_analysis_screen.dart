import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/briefs_and_metrics.dart';
import '../providers/roadster_state.dart';
import '../theme/roadster_theme.dart';
import '../widgets/roadster_widgets.dart';
import 'segment_detail_screen.dart';

class RiskAnalysisScreen extends StatefulWidget {
  const RiskAnalysisScreen({super.key});

  @override
  State<RiskAnalysisScreen> createState() => _RiskAnalysisScreenState();
}

class _RiskAnalysisScreenState extends State<RiskAnalysisScreen> {
  int _subTab = 0; // 0=Ranker, 1=Model Audit, 2=MLOps v2.2, 3=Briefs
  String _search = '';
  String _tierFilter = 'HIGH_FATAL';
  Map<String, dynamic>? _adaptRunResult;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<RoadsterState>();

    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Risk Analysis & Audit',
                    style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: RoadsterColors.sandTint,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      _segBtn(0, 'Hotspots'),
                      _segBtn(1, 'Audit'),
                      _segBtn(2, 'MLOps v2.2'),
                      _segBtn(3, 'Briefs'),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _subTab == 0
                ? _buildRanker(context, state)
                : (_subTab == 1
                    ? _buildModelAudit(context, state)
                    : (_subTab == 2
                        ? _buildMlopsDriftGuard(context, state)
                        : _buildBriefs(context, state))),
          ),
        ],
      ),
    );
  }

  Widget _segBtn(int idx, String title) {
    final active = _subTab == idx;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _subTab = idx),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            color: active ? RoadsterColors.charcoal : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: active ? Colors.white : RoadsterColors.charcoal,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRanker(BuildContext context, RoadsterState state) {
    final list = state.hotspots.where((h) {
      final matchesTier = _tierFilter == 'ALL'
          ? true
          : (_tierFilter == 'HIGH_FATAL'
              ? (h.riskTier == 'CRITICAL' && h.histFatal >= 2)
              : h.riskTier.toUpperCase() == _tierFilter);
      final q = _search.trim().toLowerCase();
      final matchesSearch = q.isEmpty ||
          h.segmentId.toLowerCase().contains(q) ||
          h.emergencyAndAuthority.nearestTollPlaza.toLowerCase().contains(q);
      return matchesTier && matchesSearch;
    }).toList()
      ..sort((a, b) {
        final f = b.histFatal.compareTo(a.histFatal);
        if (f != 0) return f;
        return b.compositeRiskScore.compareTo(a.compositeRiskScore);
      });

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: TextField(
            onChanged: (v) => setState(() => _search = v),
            decoration: InputDecoration(
              hintText: 'Search segment (e.g. KM-024) or toll plaza...',
              prefixIcon: const Icon(Icons.search_rounded, size: 20),
              filled: true,
              fillColor: RoadsterColors.card,
              isDense: true,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide:
                    const BorderSide(color: RoadsterColors.cardBorder),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide:
                    const BorderSide(color: RoadsterColors.cardBorder),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 36,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 18),
            children: ['HIGH_FATAL', 'CRITICAL', 'HIGH', 'ALL']
                .map((t) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(
                            t == 'HIGH_FATAL' ? 'High-Fatal Critical' : t),
                        selected: _tierFilter == t,
                        selectedColor: RoadsterColors.charcoal,
                        labelStyle: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: _tierFilter == t
                              ? Colors.white
                              : RoadsterColors.charcoal,
                        ),
                        onSelected: (_) => setState(() => _tierFilter = t),
                      ),
                    ))
                .toList(),
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(18, 4, 18, 24),
            itemCount: list.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (_, idx) {
              final h = list[idx];
              return Material(
                color: RoadsterColors.card,
                borderRadius: BorderRadius.circular(18),
                child: InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => SegmentDetailScreen(segment: h),
                    ),
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: RoadsterColors.cardBorder),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                h.segmentId,
                                style: const TextStyle(
                                    fontSize: 15, fontWeight: FontWeight.w800),
                              ),
                            ),
                            if (h.severityFloorTriggered)
                              Container(
                                margin: const EdgeInsets.only(right: 6),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 7, vertical: 3),
                                decoration: BoxDecoration(
                                  color: RoadsterColors.sandTint,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Text(
                                  'FATAL FLOOR',
                                  style: TextStyle(
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.w800),
                                ),
                              ),
                            RiskBadge(tier: h.riskTier, compact: true),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            _metricPill('Deaths', '${h.histFatal}'),
                            const SizedBox(width: 8),
                            _metricPill(
                                'Risk', '${h.compositeRiskScore}/100'),
                            const SizedBox(width: 8),
                            _metricPill('Severe', '${h.histSevere}'),
                            const SizedBox(width: 8),
                            _metricPill('Pkg', '₹${h.packageCostLakhs}L'),
                          ],
                        ),
                        if (h.rootCauses.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text(
                            'Top Driver: ${h.rootCauses.first.readableLabel}',
                            style: const TextStyle(
                                fontSize: 11.5,
                                color: RoadsterColors.mutedText),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _metricPill(String k, String v) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: RoadsterColors.background,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        '$k: $v',
        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
      ),
    );
  }

  Widget _buildModelAudit(BuildContext context, RoadsterState state) {
    final g = state.guardrailAudit;
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 4, 18, 24),
      children: [
        // Guardrail Hero
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: RoadsterColors.mintTint,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(
            children: [
              const Icon(Icons.verified_user_rounded,
                  color: RoadsterColors.mintAccent, size: 28),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${g.compliancePct.toStringAsFixed(0)}% IRC Guardrail Compliance',
                      style: const TextStyle(
                          fontSize: 15, fontWeight: FontWeight.w800),
                    ),
                    Text(
                      '${g.unsafeIntercepted} unsafe mainline speed breakers blocked across ${g.segmentsAudited} segments (${g.violationsAfter} violations).',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Text('Unseen-Future Ensemble Benchmarks (N=279)',
            style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        ...state.modelComparison.map((row) {
          final isProd = row.model.toLowerCase().contains('hybrid') ||
              row.model.toLowerCase().contains('roadpulse');
          return Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isProd ? RoadsterColors.orangeSoft : RoadsterColors.card,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isProd
                    ? RoadsterColors.orange.withOpacity(0.4)
                    : RoadsterColors.cardBorder,
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(row.model,
                          style: const TextStyle(
                              fontSize: 13, fontWeight: FontWeight.w800)),
                      Text(
                        'ROC-AUC ${row.rocAuc.toStringAsFixed(4)} · PR-AUC ${row.prAuc.toStringAsFixed(4)}',
                        style: const TextStyle(
                            fontSize: 11.5, color: RoadsterColors.mutedText),
                      ),
                    ],
                  ),
                ),
                if (row.safetyRecallPct != null)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${row.safetyRecallPct!.toStringAsFixed(1)}% Recall',
                        style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                            color: RoadsterColors.mintAccent),
                      ),
                      if (row.liftAtTop20 != null)
                        Text('${row.liftAtTop20}× Lift',
                            style: const TextStyle(
                                fontSize: 11, color: RoadsterColors.mutedText)),
                    ],
                  ),
              ],
            ),
          );
        }),
        const SizedBox(height: 14),
        Text('Rule-02 Failure-Mode Slice Audit',
            style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        ...state.failureAudit.map((s) => Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: RoadsterColors.card,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: RoadsterColors.cardBorder),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(s.sliceName,
                            style: const TextStyle(
                                fontSize: 12.5, fontWeight: FontWeight.w700)),
                        Text(
                          'N=${s.n} · Acc ${s.accuracyPct.toStringAsFixed(1)}%',
                          style: const TextStyle(
                              fontSize: 11, color: RoadsterColors.mutedText),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text('AUC ${s.rocAuc.toStringAsFixed(4)}',
                          style: const TextStyle(
                              fontSize: 12, fontWeight: FontWeight.w700)),
                      Text(
                        'Safety Recall ${s.safetyRecallPct.toStringAsFixed(1)}%',
                        style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: RoadsterColors.orange),
                      ),
                    ],
                  ),
                ],
              ),
            )),
      ],
    );
  }

  Widget _buildMlopsDriftGuard(BuildContext context, RoadsterState state) {
    final d = state.driftGuardReport;
    if (d == null) {
      return const Center(child: Text('No drift report loaded.'));
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 4, 18, 24),
      children: [
        // Header banner
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: RoadsterColors.charcoal,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      '4-Tier Industry MLOps Drift Guard',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: RoadsterColors.mintTint,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      d.schemaPassed ? 'SCHEMA PASSED' : 'SCHEMA FAIL',
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: RoadsterColors.mintAccent,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                d.splitDescription,
                style: const TextStyle(color: Color(0xFFDAD7D0), fontSize: 12),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Tier 1: Zero-Label Detection
        Text('Tier 1 · Zero-Label Detection',
            style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _mlopsKpi(
                'SHAP PSI',
                d.shapWeightedPsi.toStringAsFixed(2),
                RoadsterColors.peachTint,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _mlopsKpi(
                'Adv AUC',
                d.adversarialAuc.toStringAsFixed(4),
                RoadsterColors.lavenderTint,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _mlopsKpi(
                'CBPE AUC',
                d.cbpeExpectedAuc.toStringAsFixed(4),
                RoadsterColors.sandTint,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ...d.topDriftedFeatures.take(4).map((f) => Container(
              margin: const EdgeInsets.only(bottom: 6),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              decoration: BoxDecoration(
                color: RoadsterColors.card,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: RoadsterColors.cardBorder),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      f.feature,
                      style: const TextStyle(
                          fontSize: 12.5, fontWeight: FontWeight.w700),
                    ),
                  ),
                  Text(
                    'PSI ${f.psi.toStringAsFixed(2)} · KS ${f.ksStat.toStringAsFixed(2)}',
                    style: const TextStyle(
                        fontSize: 11.5, color: RoadsterColors.mutedText),
                  ),
                ],
              ),
            )),
        const SizedBox(height: 14),

        // Tier 2: CURE Plot & Regime
        Text('Tier 2 · AASHTO HSM CURE Plot (±2σ)',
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Regime: ${d.driftRegime}',
                    style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: RoadsterColors.orange),
                  ),
                  Text(
                    '${d.curePctOutside2Sigma.toStringAsFixed(1)}% outside ±2σ',
                    style: const TextStyle(
                        fontSize: 11.5, fontWeight: FontWeight.w700),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 130,
                width: double.infinity,
                child: CustomPaint(
                  painter: _CurePlotPainter(d.cureSeries),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Tier 3 & 4: Fast Adaptation & Governance Gate
        Text('Tier 3 & 4 · Fast Adaptation & Safety Gate',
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'HSM Calibration Cx: ${d.hsmCx} (${d.hsmLatencyMs} ms) · Leaf Refit: ${d.challengerLatencyMs} ms',
                style: const TextStyle(
                    fontSize: 12.5, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 6),
              Text(
                'Holdout AUC: ${d.championAuc} → ${d.challengerAuc}  |  Brier: ${d.championBrier} → ${d.challengerBrier}',
                style: const TextStyle(
                    fontSize: 12, color: RoadsterColors.mintAccent, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 6),
              Text(
                'Hysteresis: ${d.consecutiveBreaches}/${d.requiredConsecutive} windows · Gate: ${d.gateDecision}',
                style: const TextStyle(fontSize: 11.5),
              ),
              Text(
                'Synthetic Stress Test Gate: ${d.stressTestDecision}',
                style: const TextStyle(
                    fontSize: 11.5, color: RoadsterColors.mutedText),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () async {
                    final r = await state.repository.runMlopsAdaptation();
                    if (mounted) setState(() => _adaptRunResult = r);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: RoadsterColors.charcoal,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('Run Tier-3/4 MLOps Adaptation'),
                ),
              ),
              if (_adaptRunResult != null) ...[
                const SizedBox(height: 8),
                Text(
                  'Gate: ${_adaptRunResult!['gate_decision']} · Cx ${_adaptRunResult!['hsm_calibration_factor_Cx']}',
                  style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: RoadsterColors.mintAccent),
                ),
              ],
            ],
          ),
        ),
        if (d.lineageLog.isNotEmpty) ...[
          const SizedBox(height: 14),
          Text('SHA-256 Lineage Audit (${d.lineageLog.length} entries)',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          ...d.lineageLog.reversed.map((e) => Container(
                margin: const EdgeInsets.only(bottom: 6),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: RoadsterColors.sandTint,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${e['event']} · ${e['gate_decision']} (SHA ${e['model_artifact_sha256']})',
                  style: const TextStyle(
                      fontSize: 11.5, fontWeight: FontWeight.w700),
                ),
              )),
        ],
      ],
    );
  }

  Widget _mlopsKpi(String label, String val, Color bg) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration:
          BoxDecoration(color: bg, borderRadius: BorderRadius.circular(14)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: const TextStyle(
                  fontSize: 10.5, color: RoadsterColors.mutedText)),
          const SizedBox(height: 2),
          Text(val,
              style: const TextStyle(
                  fontSize: 15, fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }

  Widget _buildBriefs(BuildContext context, RoadsterState state) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 4, 18, 24),
      children: state.regions.map((reg) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: RoadsterColors.charcoal,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(reg.regionName,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w800)),
                  const SizedBox(height: 6),
                  Text(
                    'MoRTH 2024: #${reg.stateAccidentsRank} NH Accidents (${reg.stateAccidents2024}) · #${reg.stateKilledRank} Fatalities (${reg.stateKilled2024})',
                    style: const TextStyle(
                        color: RoadsterColors.orange,
                        fontSize: 12,
                        fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  Text(reg.regionBriefText,
                      style: const TextStyle(
                          color: Color(0xFFDAD7D0),
                          fontSize: 12.5,
                          height: 1.4)),
                ],
              ),
            ),
            const SizedBox(height: 12),
            ...reg.roads.expand((road) => road.subRegions).map((belt) =>
                Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: RoadsterColors.card,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: RoadsterColors.cardBorder),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(belt.name,
                          style: const TextStyle(
                              fontSize: 14, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 4),
                      Text(
                        '${belt.corridorKm} km · ${belt.criticalStretches} CRITICAL · ${belt.ruralFeedersDetected} Feeders · Top 5 Cost ₹${belt.top5ActionCostLakhs}L',
                        style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: RoadsterColors.orange),
                      ),
                      const SizedBox(height: 6),
                      Text(belt.briefText,
                          style: const TextStyle(
                              fontSize: 12,
                              color: RoadsterColors.mutedText,
                              height: 1.35)),
                    ],
                  ),
                )),
          ],
        );
      }).toList(),
    );
  }
}

class _CurePlotPainter extends CustomPainter {
  final List<CurePoint> series;
  _CurePlotPainter(this.series);

  @override
  void paint(Canvas canvas, Size size) {
    if (series.isEmpty) return;

    double minY = 0;
    double maxY = 0;
    for (final p in series) {
      if (p.cumResidual < minY) minY = p.cumResidual;
      if (p.lower2Sigma < minY) minY = p.lower2Sigma;
      if (p.cumResidual > maxY) maxY = p.cumResidual;
      if (p.upper2Sigma > maxY) maxY = p.upper2Sigma;
    }
    final rangeY = (maxY - minY).abs() < 1 ? 1.0 : (maxY - minY);
    double toY(double v) => size.height - ((v - minY) / rangeY) * size.height;

    // Zero line
    final zeroPaint = Paint()
      ..color = RoadsterColors.cardBorder
      ..strokeWidth = 1;
    canvas.drawLine(
        Offset(0, toY(0)), Offset(size.width, toY(0)), zeroPaint);

    // ±2σ bands
    final bandPaint = Paint()
      ..color = RoadsterColors.mintAccent.withOpacity(0.6)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;
    final upperPath = Path();
    final lowerPath = Path();
    final cumPath = Path();

    for (int i = 0; i < series.length; i++) {
      final x = (i / (series.length - 1).clamp(1, 999)) * size.width;
      final p = series[i];
      if (i == 0) {
        upperPath.moveTo(x, toY(p.upper2Sigma));
        lowerPath.moveTo(x, toY(p.lower2Sigma));
        cumPath.moveTo(x, toY(p.cumResidual));
      } else {
        upperPath.lineTo(x, toY(p.upper2Sigma));
        lowerPath.lineTo(x, toY(p.lower2Sigma));
        cumPath.lineTo(x, toY(p.cumResidual));
      }
    }
    canvas.drawPath(upperPath, bandPaint);
    canvas.drawPath(lowerPath, bandPaint);

    final cumPaint = Paint()
      ..color = RoadsterColors.critical
      ..strokeWidth = 2.2
      ..style = PaintingStyle.stroke;
    canvas.drawPath(cumPath, cumPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
