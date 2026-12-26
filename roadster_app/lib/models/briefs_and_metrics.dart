import 'hotspot.dart';

class FastagCorridor {
  final String corridorId;
  final String nhNo;
  final String state;
  final String plazaA;
  final String plazaB;
  final List<double> plazaACoords;
  final List<double> plazaBCoords;
  final double estimatedRoadKm;
  final double minLegalTime80;
  final double minLegalTime100;

  const FastagCorridor({
    required this.corridorId,
    required this.nhNo,
    required this.state,
    required this.plazaA,
    required this.plazaB,
    required this.plazaACoords,
    required this.plazaBCoords,
    required this.estimatedRoadKm,
    required this.minLegalTime80,
    required this.minLegalTime100,
  });

  factory FastagCorridor.fromJson(Map<String, dynamic> json) {
    return FastagCorridor(
      corridorId: json['corridor_id']?.toString() ?? '',
      nhNo: json['nh_no']?.toString() ?? 'NH-544',
      state: json['state']?.toString() ?? '',
      plazaA: json['plaza_a']?.toString() ?? '',
      plazaB: json['plaza_b']?.toString() ?? '',
      plazaACoords: (json['plaza_a_coords'] as List<dynamic>? ?? [10.89, 76.94])
          .map((e) => (e as num).toDouble())
          .toList(),
      plazaBCoords: (json['plaza_b_coords'] as List<dynamic>? ?? [11.09, 77.15])
          .map((e) => (e as num).toDouble())
          .toList(),
      estimatedRoadKm: (json['estimated_road_km'] as num?)?.toDouble() ?? 30.0,
      minLegalTime80:
          (json['min_legal_time_min_at_80kmh'] as num?)?.toDouble() ?? 22.5,
      minLegalTime100:
          (json['min_legal_time_min_at_100kmh'] as num?)?.toDouble() ?? 18.0,
    );
  }
}

class SubRegionBelt {
  final String name;
  final int segmentsMonitored;
  final double corridorKm;
  final int criticalStretches;
  final int highStretches;
  final int ruralFeedersDetected;
  final double nightCrashSharePct;
  final String peakBlackspotId;
  final double peakRiskScore;
  final double top5ActionCostLakhs;
  final double top5ExpectedSeverePrevented3yr;
  final String nearestTollPlaza;
  final String helplinePatrol;
  final String briefText;

  const SubRegionBelt({
    required this.name,
    required this.segmentsMonitored,
    required this.corridorKm,
    required this.criticalStretches,
    required this.highStretches,
    required this.ruralFeedersDetected,
    required this.nightCrashSharePct,
    required this.peakBlackspotId,
    required this.peakRiskScore,
    required this.top5ActionCostLakhs,
    required this.top5ExpectedSeverePrevented3yr,
    required this.nearestTollPlaza,
    required this.helplinePatrol,
    required this.briefText,
  });

  factory SubRegionBelt.fromJson(Map<String, dynamic> json) {
    return SubRegionBelt(
      name: json['sub_region_name']?.toString() ?? '',
      segmentsMonitored: (json['segments_monitored'] as num?)?.toInt() ?? 0,
      corridorKm: (json['corridor_km'] as num?)?.toDouble() ?? 0.0,
      criticalStretches: (json['critical_stretches'] as num?)?.toInt() ?? 0,
      highStretches: (json['high_stretches'] as num?)?.toInt() ?? 0,
      ruralFeedersDetected:
          (json['rural_feeders_detected'] as num?)?.toInt() ?? 0,
      nightCrashSharePct:
          (json['night_crash_share_pct'] as num?)?.toDouble() ?? 0.0,
      peakBlackspotId: json['peak_blackspot_id']?.toString() ?? '',
      peakRiskScore: (json['peak_risk_score'] as num?)?.toDouble() ?? 0.0,
      top5ActionCostLakhs:
          (json['top5_action_cost_lakhs'] as num?)?.toDouble() ?? 0.0,
      top5ExpectedSeverePrevented3yr:
          (json['top5_expected_severe_prevented_3yr'] as num?)?.toDouble() ??
              0.0,
      nearestTollPlaza: json['nearest_toll_plaza']?.toString() ?? '',
      helplinePatrol: json['helpline_patrol']?.toString() ?? '1033',
      briefText: json['brief_text']?.toString() ?? '',
    );
  }
}

class RoadBrief {
  final String roadName;
  final String corridorTitle;
  final String headline;
  final String briefText;
  final int totalSegments;
  final double corridorKm;
  final int criticalCount;
  final int highCount;
  final int criticalPdDirect;
  final int proactiveWarnings;
  final double avgRiskScore;
  final String peakSegmentId;
  final double peakRiskScore;
  final int totalRuralFeeders;
  final List<SubRegionBelt> subRegions;

  const RoadBrief({
    required this.roadName,
    required this.corridorTitle,
    required this.headline,
    required this.briefText,
    required this.totalSegments,
    required this.corridorKm,
    required this.criticalCount,
    required this.highCount,
    required this.criticalPdDirect,
    required this.proactiveWarnings,
    required this.avgRiskScore,
    required this.peakSegmentId,
    required this.peakRiskScore,
    required this.totalRuralFeeders,
    required this.subRegions,
  });

  factory RoadBrief.fromJson(Map<String, dynamic> json) {
    final stats = json['stats'] as Map<String, dynamic>? ?? {};
    return RoadBrief(
      roadName: json['road_name']?.toString() ?? 'NH-544',
      corridorTitle: json['corridor_title']?.toString() ?? '',
      headline: json['headline']?.toString() ?? '',
      briefText: json['brief_text']?.toString() ?? '',
      totalSegments: (stats['total_segments_500m'] as num?)?.toInt() ?? 164,
      corridorKm: (stats['corridor_km'] as num?)?.toDouble() ?? 82.0,
      criticalCount: (stats['critical_count'] as num?)?.toInt() ?? 52,
      highCount: (stats['high_count'] as num?)?.toInt() ?? 43,
      criticalPdDirect:
          (stats['critical_pd_direct_sanction'] as num?)?.toInt() ?? 10,
      proactiveWarnings:
          (stats['proactive_pre_blackspot_warnings'] as num?)?.toInt() ?? 66,
      avgRiskScore: (stats['avg_risk_score'] as num?)?.toDouble() ?? 51.1,
      peakSegmentId: stats['peak_segment_id']?.toString() ?? 'NH544-KM-024.0',
      peakRiskScore: (stats['peak_risk_score'] as num?)?.toDouble() ?? 72.0,
      totalRuralFeeders: (stats['total_rural_feeders'] as num?)?.toInt() ?? 228,
      subRegions: (json['sub_regions'] as List<dynamic>? ?? [])
          .map((e) => SubRegionBelt.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class RegionBrief {
  final String regionId;
  final String regionName;
  final String state;
  final int stateAccidents2024;
  final int stateAccidentsRank;
  final int stateKilled2024;
  final int stateKilledRank;
  final String contextNote;
  final String regionBriefText;
  final List<RoadBrief> roads;

  const RegionBrief({
    required this.regionId,
    required this.regionName,
    required this.state,
    required this.stateAccidents2024,
    required this.stateAccidentsRank,
    required this.stateKilled2024,
    required this.stateKilledRank,
    required this.contextNote,
    required this.regionBriefText,
    required this.roads,
  });

  factory RegionBrief.fromJson(Map<String, dynamic> json) {
    final morth = json['morth_2024_context'] as Map<String, dynamic>? ?? {};
    return RegionBrief(
      regionId: json['region_id']?.toString() ?? '',
      regionName: json['region_name']?.toString() ?? '',
      state: json['state']?.toString() ?? 'Tamil Nadu',
      stateAccidents2024:
          (morth['state_nh_accidents_2024'] as num?)?.toInt() ?? 20672,
      stateAccidentsRank:
          (morth['state_nh_accidents_india_rank'] as num?)?.toInt() ?? 1,
      stateKilled2024:
          (morth['state_nh_killed_2024'] as num?)?.toInt() ?? 6376,
      stateKilledRank:
          (morth['state_nh_killed_india_rank'] as num?)?.toInt() ?? 2,
      contextNote: morth['context_note']?.toString() ?? '',
      regionBriefText: json['region_brief_text']?.toString() ?? '',
      roads: (json['roads'] as List<dynamic>? ?? [])
          .map((e) => RoadBrief.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class ModelComparisonRow {
  final String model;
  final double rocAuc;
  final double prAuc;
  final double? accuracyPct;
  final double? safetyRecallPct;
  final double? f1Pct;
  final double? liftAtTop20;

  const ModelComparisonRow({
    required this.model,
    required this.rocAuc,
    required this.prAuc,
    this.accuracyPct,
    this.safetyRecallPct,
    this.f1Pct,
    this.liftAtTop20,
  });

  factory ModelComparisonRow.fromJson(Map<String, dynamic> json) {
    return ModelComparisonRow(
      model: json['model']?.toString() ?? '',
      rocAuc: (json['roc_auc'] as num?)?.toDouble() ?? 0.0,
      prAuc: (json['pr_auc'] as num?)?.toDouble() ?? 0.0,
      accuracyPct: (json['accuracy_pct'] as num?)?.toDouble(),
      safetyRecallPct: (json['safety_recall_pct'] as num?)?.toDouble(),
      f1Pct: (json['f1_pct'] as num?)?.toDouble(),
      liftAtTop20: (json['lift_at_top20pct'] as num?)?.toDouble(),
    );
  }
}

class FailureAuditSlice {
  final String sliceName;
  final int n;
  final double rocAuc;
  final double accuracyPct;
  final double safetyRecallPct;

  const FailureAuditSlice({
    required this.sliceName,
    required this.n,
    required this.rocAuc,
    required this.accuracyPct,
    required this.safetyRecallPct,
  });

  factory FailureAuditSlice.fromJson(Map<String, dynamic> json) {
    return FailureAuditSlice(
      sliceName: json['slice']?.toString() ?? json['regime']?.toString() ?? '',
      n: (json['n'] as num?)?.toInt() ?? 0,
      rocAuc: (json['roc_auc'] as num?)?.toDouble() ?? 0.0,
      accuracyPct: (json['accuracy_pct'] as num?)?.toDouble() ?? 0.0,
      safetyRecallPct: (json['safety_recall_pct'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class GuardrailAudit {
  final int segmentsAudited;
  final int unsafeIntercepted;
  final int violationsAfter;
  final double compliancePct;

  const GuardrailAudit({
    required this.segmentsAudited,
    required this.unsafeIntercepted,
    required this.violationsAfter,
    required this.compliancePct,
  });

  factory GuardrailAudit.fromJson(Map<String, dynamic> json) {
    return GuardrailAudit(
      segmentsAudited: (json['segments_audited'] as num?)?.toInt() ?? 164,
      unsafeIntercepted:
          (json['unsafe_proposals_intercepted_and_redirected'] as num?)
                  ?.toInt() ??
              60,
      violationsAfter:
          (json['violations_after_guardrail'] as num?)?.toInt() ?? 0,
      compliancePct:
          (json['irc_guardrail_compliance_pct'] as num?)?.toDouble() ?? 100.0,
    );
  }
}

class WhatIfResult {
  final String segmentId;
  final List<IrcIntervention> approvedInterventions;
  final List<GuardrailBlock> guardrailsBlocked;
  final double combinedCmf;
  final double expectedCrashReductionPct;
  final double totalCostLakhs;
  final double riskBefore;
  final double riskAfter;
  final double expectedSeverePrevented3yr;

  const WhatIfResult({
    required this.segmentId,
    required this.approvedInterventions,
    required this.guardrailsBlocked,
    required this.combinedCmf,
    required this.expectedCrashReductionPct,
    required this.totalCostLakhs,
    required this.riskBefore,
    required this.riskAfter,
    required this.expectedSeverePrevented3yr,
  });

  factory WhatIfResult.fromJson(Map<String, dynamic> json) {
    return WhatIfResult(
      segmentId: json['segment_id']?.toString() ?? '',
      approvedInterventions:
          (json['approved_interventions'] as List<dynamic>? ?? [])
              .map((e) => IrcIntervention.fromJson(e as Map<String, dynamic>))
              .toList(),
      guardrailsBlocked: (json['guardrails_blocked'] as List<dynamic>? ?? [])
          .map((e) => GuardrailBlock.fromJson(e as Map<String, dynamic>))
          .toList(),
      combinedCmf: (json['combined_cmf'] as num?)?.toDouble() ?? 1.0,
      expectedCrashReductionPct:
          (json['expected_crash_reduction_pct'] as num?)?.toDouble() ?? 0.0,
      totalCostLakhs: (json['total_cost_lakhs'] as num?)?.toDouble() ?? 0.0,
      riskBefore:
          (json['projected_risk_score_before'] as num?)?.toDouble() ?? 0.0,
      riskAfter:
          (json['projected_risk_score_after'] as num?)?.toDouble() ?? 0.0,
      expectedSeverePrevented3yr:
          (json['expected_severe_prevented_3yr'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class KnapsackPlanItem {
  final String segmentId;
  final String riskTier;
  final double compositeRiskScore;
  final double packageCostLakhs;
  final double expectedSeverePrevented3yr;
  final String sanctionTier;
  final List<String> interventions;

  const KnapsackPlanItem({
    required this.segmentId,
    required this.riskTier,
    required this.compositeRiskScore,
    required this.packageCostLakhs,
    required this.expectedSeverePrevented3yr,
    required this.sanctionTier,
    required this.interventions,
  });

  factory KnapsackPlanItem.fromJson(Map<String, dynamic> json) {
    return KnapsackPlanItem(
      segmentId: json['segment_id']?.toString() ?? '',
      riskTier: json['risk_tier']?.toString() ?? 'HIGH',
      compositeRiskScore:
          (json['composite_risk_score'] as num?)?.toDouble() ?? 0.0,
      packageCostLakhs:
          (json['package_cost_lakhs'] as num?)?.toDouble() ?? 0.0,
      expectedSeverePrevented3yr:
          (json['expected_severe_prevented_3yr'] as num?)?.toDouble() ?? 0.0,
      sanctionTier: json['sanction_tier']?.toString() ?? 'PD_DIRECT_SANCTION',
      interventions: (json['interventions'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
    );
  }
}

class BudgetOptimizationResult {
  final double budgetLakhs;
  final int stretchesTreated;
  final double budgetSpentLakhs;
  final double expectedSeverePrevented3yr;
  final double costPerSeverePreventedLakhs;
  final int naiveStretches;
  final double naivePrevented;
  final double improvementPct;
  final List<KnapsackPlanItem> selectedPlan;

  const BudgetOptimizationResult({
    required this.budgetLakhs,
    required this.stretchesTreated,
    required this.budgetSpentLakhs,
    required this.expectedSeverePrevented3yr,
    required this.costPerSeverePreventedLakhs,
    required this.naiveStretches,
    required this.naivePrevented,
    required this.improvementPct,
    required this.selectedPlan,
  });

  factory BudgetOptimizationResult.fromJson(Map<String, dynamic> json) {
    final kp = json['roadpulse_knapsack'] as Map<String, dynamic>? ?? {};
    final naive =
        json['naive_crash_count_baseline'] as Map<String, dynamic>? ?? {};
    return BudgetOptimizationResult(
      budgetLakhs: (json['budget_lakhs'] as num?)?.toDouble() ?? 50.0,
      stretchesTreated: (kp['stretches_treated'] as num?)?.toInt() ?? 0,
      budgetSpentLakhs: (kp['budget_spent_lakhs'] as num?)?.toDouble() ?? 0.0,
      expectedSeverePrevented3yr:
          (kp['expected_severe_prevented_3yr'] as num?)?.toDouble() ?? 0.0,
      costPerSeverePreventedLakhs:
          (kp['cost_per_severe_prevented_lakhs'] as num?)?.toDouble() ?? 0.0,
      naiveStretches: (naive['stretches_treated'] as num?)?.toInt() ?? 0,
      naivePrevented:
          (naive['expected_severe_prevented_3yr'] as num?)?.toDouble() ?? 0.0,
      improvementPct:
          (json['improvement_over_naive_pct'] as num?)?.toDouble() ?? 0.0,
      selectedPlan: (kp['selected_plan'] as List<dynamic>? ?? [])
          .map((e) => KnapsackPlanItem.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class WeatherAlertResponse {
  final String source;
  final double temperatureC;
  final double rainMm;
  final bool isDay;
  final double multiplier;
  final List<Map<String, dynamic>> priorityAlerts;

  const WeatherAlertResponse({
    required this.source,
    required this.temperatureC,
    required this.rainMm,
    required this.isDay,
    required this.multiplier,
    required this.priorityAlerts,
  });

  factory WeatherAlertResponse.fromJson(Map<String, dynamic> json) {
    final wx = json['current_weather'] as Map<String, dynamic>? ?? {};
    return WeatherAlertResponse(
      source: json['source']?.toString() ?? 'offline_fallback',
      temperatureC: (wx['temperature_2m'] as num?)?.toDouble() ?? 25.0,
      rainMm: (wx['rain'] as num?)?.toDouble() ?? 0.0,
      isDay: (wx['is_day'] as num?)?.toInt() == 1,
      multiplier:
          (json['operational_risk_multiplier'] as num?)?.toDouble() ?? 1.15,
      priorityAlerts: (json['priority_patrol_alerts'] as List<dynamic>? ?? [])
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList(),
    );
  }
}

class FastagCheckResult {
  final String corridorId;
  final String plazaA;
  final String plazaB;
  final double roadKm;
  final String vehicleReg;
  final double legalSpeedLimit;
  final double minLegalTimeMin;
  final double observedTimeMin;
  final double impliedAvgSpeedKmh;
  final bool isViolation;
  final double excessKmh;
  final String action;

  const FastagCheckResult({
    required this.corridorId,
    required this.plazaA,
    required this.plazaB,
    required this.roadKm,
    required this.vehicleReg,
    required this.legalSpeedLimit,
    required this.minLegalTimeMin,
    required this.observedTimeMin,
    required this.impliedAvgSpeedKmh,
    required this.isViolation,
    required this.excessKmh,
    required this.action,
  });

  factory FastagCheckResult.fromJson(Map<String, dynamic> json) {
    return FastagCheckResult(
      corridorId: json['corridor_id']?.toString() ?? '',
      plazaA: json['plaza_a']?.toString() ?? '',
      plazaB: json['plaza_b']?.toString() ?? '',
      roadKm: (json['estimated_road_km'] as num?)?.toDouble() ?? 0.0,
      vehicleReg: json['vehicle_reg']?.toString() ?? '',
      legalSpeedLimit:
          (json['legal_speed_limit_kmh'] as num?)?.toDouble() ?? 80.0,
      minLegalTimeMin:
          (json['min_legal_travel_time_min'] as num?)?.toDouble() ?? 0.0,
      observedTimeMin:
          (json['observed_travel_time_min'] as num?)?.toDouble() ?? 0.0,
      impliedAvgSpeedKmh:
          (json['implied_avg_speed_kmh'] as num?)?.toDouble() ?? 0.0,
      isViolation: json['is_overspeed_violation'] as bool? ?? false,
      excessKmh: (json['excess_kmh'] as num?)?.toDouble() ?? 0.0,
      action: json['action']?.toString() ?? '',
    );
  }
}

class CurePoint {
  final double xPredProb;
  final double cumResidual;
  final double upper2Sigma;
  final double lower2Sigma;

  const CurePoint({
    required this.xPredProb,
    required this.cumResidual,
    required this.upper2Sigma,
    required this.lower2Sigma,
  });

  factory CurePoint.fromJson(Map<String, dynamic> json) {
    return CurePoint(
      xPredProb: (json['x_pred_prob'] as num?)?.toDouble() ?? 0.0,
      cumResidual: (json['cum_residual'] as num?)?.toDouble() ?? 0.0,
      upper2Sigma: (json['upper_2sigma'] as num?)?.toDouble() ?? 0.0,
      lower2Sigma: (json['lower_2sigma'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class DriftFeatureStat {
  final String feature;
  final double psi;
  final double ksStat;
  final double weightedPsi;
  final String status;

  const DriftFeatureStat({
    required this.feature,
    required this.psi,
    required this.ksStat,
    required this.weightedPsi,
    required this.status,
  });

  factory DriftFeatureStat.fromJson(Map<String, dynamic> json) {
    return DriftFeatureStat(
      feature: json['feature']?.toString() ?? '',
      psi: (json['psi'] as num?)?.toDouble() ?? 0.0,
      ksStat: (json['ks_stat'] as num?)?.toDouble() ?? 0.0,
      weightedPsi: (json['weighted_psi'] as num?)?.toDouble() ?? 0.0,
      status: json['status']?.toString() ?? 'OK',
    );
  }
}

class DriftGuardReport {
  final String version;
  final String splitDescription;
  final bool schemaPassed;
  final double shapWeightedPsi;
  final double adversarialAuc;
  final double cbpeExpectedAuc;
  final double cbpeExpectedSafetyRecall;
  final List<DriftFeatureStat> topDriftedFeatures;
  final double curePctOutside2Sigma;
  final String driftRegime;
  final List<CurePoint> cureSeries;
  final double hsmCx;
  final double hsmLatencyMs;
  final double challengerLatencyMs;
  final double championAuc;
  final double challengerAuc;
  final double championBrier;
  final double challengerBrier;
  final String gateDecision;
  final int consecutiveBreaches;
  final int requiredConsecutive;
  final String stressTestDecision;
  final List<Map<String, dynamic>> lineageLog;

  const DriftGuardReport({
    required this.version,
    required this.splitDescription,
    required this.schemaPassed,
    required this.shapWeightedPsi,
    required this.adversarialAuc,
    required this.cbpeExpectedAuc,
    required this.cbpeExpectedSafetyRecall,
    required this.topDriftedFeatures,
    required this.curePctOutside2Sigma,
    required this.driftRegime,
    required this.cureSeries,
    required this.hsmCx,
    required this.hsmLatencyMs,
    required this.challengerLatencyMs,
    required this.championAuc,
    required this.challengerAuc,
    required this.championBrier,
    required this.challengerBrier,
    required this.gateDecision,
    required this.consecutiveBreaches,
    required this.requiredConsecutive,
    required this.stressTestDecision,
    required this.lineageLog,
  });

  factory DriftGuardReport.fromJson(
    Map<String, dynamic> json, {
    List<Map<String, dynamic>> lineage = const [],
  }) {
    final t1 = json['tier1_detection'] as Map<String, dynamic>? ?? {};
    final schema = t1['schema_quality_gate'] as Map<String, dynamic>? ?? {};
    final drift =
        t1['univariate_and_weighted_drift'] as Map<String, dynamic>? ?? {};
    final adv = t1['adversarial_validation'] as Map<String, dynamic>? ?? {};
    final cbpe = t1['cbpe_label_free_estimation'] as Map<String, dynamic>? ?? {};

    final t2 = json['tier2_diagnostics'] as Map<String, dynamic>? ?? {};
    final cure = t2['cure_plot'] as Map<String, dynamic>? ?? {};
    final regime = t2['drift_regime_routing'] as Map<String, dynamic>? ?? {};

    final t3 = json['tier3_fast_adaptation'] as Map<String, dynamic>? ?? {};
    final champ = t3['champion_holdout'] as Map<String, dynamic>? ?? {};
    final chal = t3['challenger_holdout'] as Map<String, dynamic>? ?? {};

    final t4 = json['tier4_governance'] as Map<String, dynamic>? ?? {};
    final hyst = t4['hysteresis'] as Map<String, dynamic>? ?? {};
    final stress =
        json['unseen_corridor_stress_test'] as Map<String, dynamic>? ?? {};
    final stressAdapt = stress['adaptation'] as Map<String, dynamic>? ?? {};

    return DriftGuardReport(
      version: json['version']?.toString() ?? 'v2.2-drift-guard',
      splitDescription: json['split_description']?.toString() ?? '',
      schemaPassed: schema['passed'] as bool? ?? true,
      shapWeightedPsi:
          (drift['shap_weighted_psi'] as num?)?.toDouble() ?? 1.9208,
      adversarialAuc:
          (adv['adversarial_auc'] as num?)?.toDouble() ?? 0.9973,
      cbpeExpectedAuc:
          (cbpe['cbpe_expected_roc_auc'] as num?)?.toDouble() ?? 0.7642,
      cbpeExpectedSafetyRecall:
          (cbpe['cbpe_expected_safety_recall'] as num?)?.toDouble() ?? 0.8693,
      topDriftedFeatures:
          (drift['top_drifted_features'] as List<dynamic>? ?? [])
              .map((e) => DriftFeatureStat.fromJson(e as Map<String, dynamic>))
              .toList(),
      curePctOutside2Sigma:
          (cure['pct_outside_2sigma'] as num?)?.toDouble() ?? 98.32,
      driftRegime:
          regime['regime']?.toString() ?? 'STRUCTURAL_CORRIDOR_SHIFT',
      cureSeries: (cure['series'] as List<dynamic>? ?? [])
          .map((e) => CurePoint.fromJson(e as Map<String, dynamic>))
          .toList(),
      hsmCx: (t3['hsm_calibration_factor_Cx'] as num?)?.toDouble() ?? 0.6868,
      hsmLatencyMs: (t3['hsm_latency_ms'] as num?)?.toDouble() ?? 0.06,
      challengerLatencyMs:
          (t3['challenger_adapt_latency_ms'] as num?)?.toDouble() ?? 22.64,
      championAuc: (champ['roc_auc'] as num?)?.toDouble() ?? 0.9076,
      challengerAuc: (chal['roc_auc'] as num?)?.toDouble() ?? 0.916,
      championBrier: (champ['brier_score'] as num?)?.toDouble() ?? 0.1263,
      challengerBrier: (chal['brier_score'] as num?)?.toDouble() ?? 0.117,
      gateDecision: t3['gate_decision']?.toString() ??
          'PROMOTE_CHALLENGER_LEAF_REFIT',
      consecutiveBreaches:
          (hyst['consecutive_breaches'] as num?)?.toInt() ?? 2,
      requiredConsecutive:
          (hyst['required_consecutive'] as num?)?.toInt() ?? 2,
      stressTestDecision:
          stressAdapt['gate_decision']?.toString() ?? 'KEEP_FROZEN_CHAMPION',
      lineageLog: lineage,
    );
  }
}

class IndiaHighwaySegment {
  final String state;
  final String roadName;
  final String agency;
  final String laneStatus;
  final double lengthKm;
  final List<List<List<double>>> polylines;

  const IndiaHighwaySegment({
    required this.state,
    required this.roadName,
    required this.agency,
    required this.laneStatus,
    required this.lengthKm,
    required this.polylines,
  });

  factory IndiaHighwaySegment.fromJson(Map<String, dynamic> json) {
    final rawLines = json['p'] as List<dynamic>? ?? [];
    final parsed = rawLines
        .map((line) => (line as List<dynamic>)
            .map((pt) =>
                (pt as List<dynamic>).map((v) => (v as num).toDouble()).toList())
            .toList())
        .toList();
    return IndiaHighwaySegment(
      state: json['s']?.toString() ?? 'Other',
      roadName: json['r']?.toString() ?? 'NH',
      agency: json['a']?.toString() ?? 'NHAI',
      laneStatus: json['l']?.toString() ?? '',
      lengthKm: (json['km'] as num?)?.toDouble() ?? 0.0,
      polylines: parsed,
    );
  }
}
