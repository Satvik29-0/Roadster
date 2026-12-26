import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/briefs_and_metrics.dart';
import '../models/hotspot.dart';
import '../providers/roadster_state.dart';
import '../services/roadpulse_repository.dart';
import '../theme/roadster_theme.dart';
import '../widgets/roadster_widgets.dart';

class SafetySimulatorScreen extends StatefulWidget {
  const SafetySimulatorScreen({super.key});

  @override
  State<SafetySimulatorScreen> createState() => _SafetySimulatorScreenState();
}

class _SafetySimulatorScreenState extends State<SafetySimulatorScreen> {
  int _mode = 0; // 0=WSP+WhatIf, 1=Knapsack Budget, 2=FASTag+eDAR

  // WSP
  double _wspAlpha = 0.45;

  // What-If
  HotspotSegment? _selectedSeg;
  final Set<String> _chosenIds = {'IRC_SP84_FEEDER_PKG', 'IRC_99_RUMBLE'};
  WhatIfResult? _whatIfResult;

  // Budget
  double _budgetLakhs = 50.0;
  BudgetOptimizationResult? _budgetResult;

  // FASTag
  FastagCorridor? _selectedFastag;
  double _travelTimeMin = 14.0;
  String _vehicleClass = 'heavy_truck';
  FastagCheckResult? _fastagResult;

  // e-DAR
  int _edarSeverity = 1;
  final int _edarHour = 23;
  String _edarWeather = 'rain';
  Map<String, dynamic>? _edarResponse;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final state = context.read<RoadsterState>();
    if (_selectedSeg == null && state.hotspots.isNotEmpty) {
      _selectedSeg = state.hotspots.first;
      _runWhatIf(state);
    }
    if (_budgetResult == null && state.hotspots.isNotEmpty) {
      _runBudget(state);
    }
    if (_selectedFastag == null && state.fastagCorridors.isNotEmpty) {
      _selectedFastag = state.fastagCorridors.first;
    }
  }

  Future<void> _runWhatIf(RoadsterState state) async {
    if (_selectedSeg == null) return;
    final res = await state.repository
        .simulateWhatIf(_selectedSeg!, _chosenIds.toList());
    if (mounted) setState(() => _whatIfResult = res);
  }

  Future<void> _runBudget(RoadsterState state) async {
    final res =
        await state.repository.optimizeBudget(state.hotspots, _budgetLakhs);
    if (mounted) setState(() => _budgetResult = res);
  }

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
                Text('Safety Simulator',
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
                      _tabBtn(0, 'WSP & What-If'),
                      _tabBtn(1, '₹ Knapsack'),
                      _tabBtn(2, 'FASTag & e-DAR'),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _mode == 0
                ? _buildWspAndWhatIf(state)
                : (_mode == 1
                    ? _buildBudget(state)
                    : _buildFastagAndEdar(state)),
          ),
        ],
      ),
    );
  }

  Widget _tabBtn(int i, String title) {
    final active = _mode == i;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _mode = i),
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

  Widget _buildWspAndWhatIf(RoadsterState state) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 4, 18, 24),
      children: [
        // WSP Card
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
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Weight-Space Programming (WSP)',
                      style:
                          TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                    ),
                  ),
                  if (state.lastWspLatencyMs != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: RoadsterColors.mintTint,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '${state.lastWspLatencyMs!.toStringAsFixed(3)} ms',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: RoadsterColors.mintAccent,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 4),
              const Text(
                'Zero-retraining rank-1 neural weight edits with 1-click rollback.',
                style: TextStyle(fontSize: 12, color: RoadsterColors.mutedText),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Text('Alpha: ${_wspAlpha.toStringAsFixed(2)}',
                      style: const TextStyle(
                          fontSize: 12, fontWeight: FontWeight.w700)),
                  Expanded(
                    child: Slider(
                      value: _wspAlpha,
                      min: 0.1,
                      max: 1.2,
                      activeColor: RoadsterColors.orange,
                      onChanged: (v) => setState(() => _wspAlpha = v),
                    ),
                  ),
                ],
              ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _wspButton(state, 'monsoon_night', 'Monsoon Night'),
                  _wspButton(state, 'fatigue_truck', 'Fatigue Truck'),
                  _wspButton(state, 'rural_feeder_surge', 'Feeder Surge'),
                  if (state.activeWspPatches.isNotEmpty)
                    OutlinedButton.icon(
                      onPressed: state.rollbackWsp,
                      icon: const Icon(Icons.undo_rounded, size: 16),
                      label: const Text('Rollback'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: RoadsterColors.critical,
                        side: const BorderSide(color: RoadsterColors.critical),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // What-If + IRC Guardrails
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
                'What-If & IRC Guardrail Sandbox',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              if (state.hotspots.isNotEmpty)
                DropdownButtonFormField<String>(
                  value: _selectedSeg?.segmentId,
                  decoration: InputDecoration(
                    labelText: 'Target 500m Segment',
                    isDense: true,
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  items: state.hotspots
                      .take(25)
                      .map((h) => DropdownMenuItem(
                            value: h.segmentId,
                            child: Text(
                                '${h.segmentId} (Risk ${h.compositeRiskScore})'),
                          ))
                      .toList(),
                  onChanged: (id) {
                    if (id == null) return;
                    setState(() {
                      _selectedSeg =
                          state.hotspots.firstWhere((h) => h.segmentId == id);
                    });
                    _runWhatIf(state);
                  },
                ),
              const SizedBox(height: 10),
              ...kIrcCatalog.map((item) {
                final checked = _chosenIds.contains(item.id);
                return CheckboxListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  activeColor: RoadsterColors.orange,
                  value: checked,
                  title: Text(
                    item.name,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: item.mainlineAllowed
                          ? RoadsterColors.charcoal
                          : RoadsterColors.critical,
                    ),
                  ),
                  subtitle: Text(
                    '${item.ircCode} · ₹${item.costLakhs}L · CMF ${item.cmf}',
                    style: const TextStyle(fontSize: 11),
                  ),
                  onChanged: (v) {
                    setState(() {
                      if (v == true) {
                        _chosenIds.add(item.id);
                      } else {
                        _chosenIds.remove(item.id);
                      }
                    });
                    _runWhatIf(state);
                  },
                );
              }),
              if (_whatIfResult != null) ...[
                const Divider(height: 20),
                if (_whatIfResult!.guardrailsBlocked.isNotEmpty)
                  Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: RoadsterColors.softForTier('CRITICAL'),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.shield_rounded,
                            color: RoadsterColors.critical, size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _whatIfResult!.guardrailsBlocked.first.reason,
                            style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: RoadsterColors.critical),
                          ),
                        ),
                      ],
                    ),
                  ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _statBox('Combined CMF',
                        '${_whatIfResult!.combinedCmf}'),
                    _statBox('Risk Drop',
                        '${_whatIfResult!.riskBefore} → ${_whatIfResult!.riskAfter}'),
                    _statBox('Total Cost',
                        '₹${_whatIfResult!.totalCostLakhs}L'),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _wspButton(RoadsterState state, String preset, String label) {
    final active = state.activeWspPatches.contains(preset);
    return ElevatedButton(
      onPressed: () => state.applyWspPatch(preset, _wspAlpha),
      style: ElevatedButton.styleFrom(
        backgroundColor:
            active ? RoadsterColors.orange : RoadsterColors.sandTint,
        foregroundColor: active ? Colors.white : RoadsterColors.charcoal,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: Text(label,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
    );
  }

  Widget _statBox(String label, String val) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(
                fontSize: 11, color: RoadsterColors.mutedText)),
        Text(val,
            style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: RoadsterColors.charcoal)),
      ],
    );
  }

  Widget _buildBudget(RoadsterState state) {
    final res = _budgetResult;
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 4, 18, 24),
      children: [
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
              Text(
                'Smart ₹ Budget Planner (0/1 Knapsack): ₹${_budgetLakhs.toStringAsFixed(0)} Lakhs',
                style:
                    const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
              ),
              Slider(
                value: _budgetLakhs,
                min: 10,
                max: 200,
                divisions: 38,
                activeColor: RoadsterColors.orange,
                onChanged: (v) {
                  setState(() => _budgetLakhs = v);
                  _runBudget(state);
                },
              ),
              Row(
                children: [25.0, 50.0, 100.0].map((preset) {
                  final sel = _budgetLakhs == preset;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text('₹${preset.toInt()}L'),
                      selected: sel,
                      selectedColor: RoadsterColors.charcoal,
                      labelStyle: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: sel ? Colors.white : RoadsterColors.charcoal,
                      ),
                      onSelected: (_) {
                        setState(() => _budgetLakhs = preset);
                        _runBudget(state);
                      },
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
        if (res != null) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: RoadsterColors.mintTint,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '+${res.improvementPct}% More Severe Crashes Prevented vs Naive Spend',
                  style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w800,
                      color: RoadsterColors.mintAccent),
                ),
                const SizedBox(height: 8),
                Text(
                  'RoadPulse Knapsack: ${res.expectedSeverePrevented3yr} severe crashes prevented (${res.stretchesTreated} stretches, ₹${res.budgetSpentLakhs}L spent)',
                  style: const TextStyle(
                      fontSize: 12.5, fontWeight: FontWeight.w700),
                ),
                Text(
                  'Traditional Crash-Count Baseline: ${res.naivePrevented} prevented (${res.naiveStretches} stretches)',
                  style: const TextStyle(
                      fontSize: 12, color: RoadsterColors.mutedText),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Text('Optimal Selected Stretches (${res.selectedPlan.length})',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          ...res.selectedPlan.map((item) => Container(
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
                          Text(item.segmentId,
                              style: const TextStyle(
                                  fontSize: 13.5, fontWeight: FontWeight.w800)),
                          Text(
                            '₹${item.packageCostLakhs}L · Prevents ${item.expectedSeverePrevented3yr} severe crashes (3yr)',
                            style: const TextStyle(
                                fontSize: 11.5,
                                color: RoadsterColors.mutedText),
                          ),
                        ],
                      ),
                    ),
                    RiskBadge(tier: item.riskTier, compact: true),
                  ],
                ),
              )),
        ],
      ],
    );
  }

  Widget _buildFastagAndEdar(RoadsterState state) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 4, 18, 24),
      children: [
        // FASTag Zero-Hardware Speed Check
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
                'Zero-Hardware FASTag Speed Corridor Check',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              if (state.fastagCorridors.isNotEmpty)
                DropdownButtonFormField<String>(
                  value: _selectedFastag?.corridorId,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: 'Toll Plaza Pair',
                    isDense: true,
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  items: state.fastagCorridors
                      .map((c) => DropdownMenuItem(
                            value: c.corridorId,
                            child: Text(
                              '${c.plazaA} → ${c.plazaB} (${c.estimatedRoadKm} km)',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ))
                      .toList(),
                  onChanged: (id) => setState(() {
                    _selectedFastag = state.fastagCorridors
                        .firstWhere((c) => c.corridorId == id);
                  }),
                ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Text('Travel Time: ${_travelTimeMin.toStringAsFixed(0)} min',
                      style: const TextStyle(
                          fontSize: 12.5, fontWeight: FontWeight.w700)),
                  Expanded(
                    child: Slider(
                      value: _travelTimeMin,
                      min: 6,
                      max: 60,
                      activeColor: RoadsterColors.orange,
                      onChanged: (v) => setState(() => _travelTimeMin = v),
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  ChoiceChip(
                    label: const Text('Heavy Truck (80 km/h)'),
                    selected: _vehicleClass == 'heavy_truck',
                    onSelected: (_) =>
                        setState(() => _vehicleClass = 'heavy_truck'),
                  ),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: const Text('Car (100 km/h)'),
                    selected: _vehicleClass == 'car',
                    onSelected: (_) => setState(() => _vehicleClass = 'car'),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _selectedFastag == null
                      ? null
                      : () async {
                          final r = await state.repository.checkFastagSpeed(
                            corridor: _selectedFastag!,
                            travelTimeMin: _travelTimeMin,
                            vehicleClass: _vehicleClass,
                            vehicleReg: 'TN-38-CQ-4821',
                          );
                          setState(() => _fastagResult = r);
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: RoadsterColors.charcoal,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('Run Plaza-to-Plaza Speed Check'),
                ),
              ),
              if (_fastagResult != null) ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: _fastagResult!.isViolation
                        ? RoadsterColors.softForTier('CRITICAL')
                        : RoadsterColors.mintTint,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'Implied Avg Speed: ${_fastagResult!.impliedAvgSpeedKmh} km/h (Limit ${_fastagResult!.legalSpeedLimit} km/h)\n${_fastagResult!.action}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: _fastagResult!.isViolation
                          ? RoadsterColors.critical
                          : RoadsterColors.mintAccent,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Live e-DAR Incident Simulator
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
                'Live Police e-DAR Feed Simulator (<200 ms)',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  ChoiceChip(
                    label: const Text('Fatal (1)'),
                    selected: _edarSeverity == 1,
                    onSelected: (_) => setState(() => _edarSeverity = 1),
                  ),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: const Text('Grievous (2)'),
                    selected: _edarSeverity == 2,
                    onSelected: (_) => setState(() => _edarSeverity = 2),
                  ),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: const Text('Rain'),
                    selected: _edarWeather == 'rain',
                    onSelected: (v) => setState(
                        () => _edarWeather = v ? 'rain' : 'clear'),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () async {
                    final peak = state.peakHotspot;
                    final res = await state.ingestEdarIncident(
                      lat: peak?.lat ?? 10.96104,
                      lon: peak?.lon ?? 77.028002,
                      severityCode: _edarSeverity,
                      hour: _edarHour,
                      weather: _edarWeather,
                      vehicleClass: 'heavy_truck',
                    );
                    setState(() => _edarResponse = res);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: RoadsterColors.orange,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('Ingest e-DAR Incident & Re-Score'),
                ),
              ),
              if (_edarResponse != null) ...[
                const SizedBox(height: 10),
                Text(
                  'Status: ${_edarResponse!['status']} · Latency: ${_edarResponse!['latency_ms']} ms · Risk Δ: +${_edarResponse!['risk_delta']}',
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
    );
  }
}
