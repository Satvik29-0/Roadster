class TreeShapDriver {
  final String source;
  final String factor;
  final double impact;

  const TreeShapDriver({
    required this.source,
    required this.factor,
    required this.impact,
  });

  factory TreeShapDriver.fromJson(Map<String, dynamic> json) {
    return TreeShapDriver(
      source: json['source']?.toString() ?? 'ML_TreeSHAP',
      factor: json['factor']?.toString() ?? '',
      impact: (json['impact'] as num?)?.toDouble() ?? 0.0,
    );
  }

  String get readableLabel {
    const map = {
      'pct_eb_crashes': 'Empirical Bayes Crash Percentile',
      'eb_crashes_per_yr': 'EB Annualized Crash Rate',
      'eb_severe_per_yr': 'EB Severe Crash Rate',
      'decayed_sev_per_yr': 'Recency-Weighted Severity',
      'nbr1_eb_crashes': 'Adjacent 1 km Spillover',
      'nbr2_eb_crashes': 'Adjacent 2 km Spillover',
      'nbr2_eb_severe': 'Adjacent 2 km Severe Spillover',
      'night_rate': 'Night Crash Share (19:00–06:00)',
      'fatigue_rate': 'Late-Night Fatigue (00:00–05:00)',
      'heavy_veh_rate': 'Heavy Truck / Bus Share',
      'bad_weather_rate': 'Wet / Adverse Weather Share',
      'persistence_ratio': 'Multi-Year Persistence',
      'recent_vs_avg_ratio': 'Recent Spike vs Historical Avg',
    };
    return map[factor] ?? factor.replaceAll('_', ' ');
  }
}

class IrcIntervention {
  final String id;
  final String name;
  final String ircCode;
  final double costLakhs;
  final double cmf;
  final bool mainlineAllowed;
  final int deploymentDays;

  const IrcIntervention({
    required this.id,
    required this.name,
    required this.ircCode,
    required this.costLakhs,
    required this.cmf,
    required this.mainlineAllowed,
    required this.deploymentDays,
  });

  factory IrcIntervention.fromJson(Map<String, dynamic> json) {
    return IrcIntervention(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      ircCode: json['irc_code']?.toString() ?? '',
      costLakhs: (json['cost_lakhs'] as num?)?.toDouble() ?? 0.0,
      cmf: (json['cmf'] as num?)?.toDouble() ?? 1.0,
      mainlineAllowed: json['mainline_allowed'] as bool? ?? true,
      deploymentDays: (json['deployment_days'] as num?)?.toInt() ?? 14,
    );
  }
}

class GuardrailBlock {
  final String blockedId;
  final String reason;

  const GuardrailBlock({required this.blockedId, required this.reason});

  factory GuardrailBlock.fromJson(Map<String, dynamic> json) {
    return GuardrailBlock(
      blockedId: json['blocked_id']?.toString() ?? '',
      reason: json['reason']?.toString() ?? '',
    );
  }
}

class VillageTransitionPlan {
  final bool applicable;
  final int ruralFeedersDetected;
  final String zone300m;
  final String zone200m;
  final String zone100m;

  const VillageTransitionPlan({
    required this.applicable,
    required this.ruralFeedersDetected,
    required this.zone300m,
    required this.zone200m,
    required this.zone100m,
  });

  factory VillageTransitionPlan.fromJson(Map<String, dynamic> json) {
    return VillageTransitionPlan(
      applicable: json['applicable'] as bool? ?? false,
      ruralFeedersDetected: (json['rural_feeders_detected'] as num?)?.toInt() ?? 0,
      zone300m: json['zone_300m']?.toString() ?? '',
      zone200m: json['zone_200m']?.toString() ?? '',
      zone100m: json['zone_100m']?.toString() ?? '',
    );
  }
}

class HonestyCard {
  final String confidence;
  final List<String> caveats;

  const HonestyCard({required this.confidence, required this.caveats});

  factory HonestyCard.fromJson(Map<String, dynamic> json) {
    return HonestyCard(
      confidence: json['confidence']?.toString() ?? 'MEDIUM',
      caveats: (json['caveats'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
    );
  }
}

class EmergencyAuthority {
  final String nearestTollPlaza;
  final double nearestTollDistKm;
  final String contractorName;
  final String helplinePatrol;
  final String helplineAmbulance;

  const EmergencyAuthority({
    required this.nearestTollPlaza,
    required this.nearestTollDistKm,
    required this.contractorName,
    required this.helplinePatrol,
    required this.helplineAmbulance,
  });

  factory EmergencyAuthority.fromJson(Map<String, dynamic> json) {
    return EmergencyAuthority(
      nearestTollPlaza: json['nearest_toll_plaza']?.toString() ?? 'Unknown',
      nearestTollDistKm: (json['nearest_toll_dist_km'] as num?)?.toDouble() ?? 0.0,
      contractorName: json['contractor_name']?.toString() ?? 'NHAI PIU',
      helplinePatrol: json['helpline_patrol']?.toString() ?? '1033',
      helplineAmbulance: json['helpline_ambulance']?.toString() ?? '108',
    );
  }
}

class MorthBlackspotMeter {
  final String status;
  final int severeCrashesToThreshold;
  final String actionNote;

  const MorthBlackspotMeter({
    required this.status,
    required this.severeCrashesToThreshold,
    required this.actionNote,
  });

  factory MorthBlackspotMeter.fromJson(Map<String, dynamic> json) {
    return MorthBlackspotMeter(
      status: json['status']?.toString() ?? 'LOW_PRIORITY',
      severeCrashesToThreshold:
          (json['severe_crashes_to_morth_threshold'] as num?)?.toInt() ?? 0,
      actionNote: json['action_note']?.toString() ?? '',
    );
  }
}

class NhaiPdSanction {
  final bool withinDirectPdLimit;
  final String applicableCircular;
  final double pdCeilingLakhs;
  final String sanctionTier;
  final String sanctionAuthority;

  const NhaiPdSanction({
    required this.withinDirectPdLimit,
    required this.applicableCircular,
    required this.pdCeilingLakhs,
    required this.sanctionTier,
    required this.sanctionAuthority,
  });

  factory NhaiPdSanction.fromJson(Map<String, dynamic> json) {
    return NhaiPdSanction(
      withinDirectPdLimit: json['within_direct_pd_limit'] as bool? ?? false,
      applicableCircular: json['applicable_circular']?.toString() ?? '',
      pdCeilingLakhs: (json['pd_ceiling_lakhs'] as num?)?.toDouble() ?? 25.0,
      sanctionTier: json['sanction_tier']?.toString() ?? '',
      sanctionAuthority: json['sanction_authority']?.toString() ?? '',
    );
  }
}

class HotspotSegment {
  final String segmentId;
  final String nhNo;
  final String corridor;
  final double kmBin500m;
  final double lat;
  final double lon;
  final int designSpeedKmh;
  final int lanes;
  final String riskTier;
  final double compositeRiskScore;
  final double mlRiskProb;
  final double speedShockScore;
  final double curveSurpriseIndex;
  final int ruralFeederCount;
  final int histCrashes;
  final int histFatal;
  final int histSevere;
  final double nightRate;
  final bool severityFloorTriggered;
  final bool emergingSpike;
  final int liveIncidentsCount;
  final List<TreeShapDriver> rootCauses;
  final List<IrcIntervention> recommendedInterventions;
  final List<String> recommendedIds;
  final List<GuardrailBlock> guardrailsBlocked;
  final VillageTransitionPlan? villageTransitionPlan;
  final double packageCostLakhs;
  final double packageCombinedCmf;
  final double expectedCrashReductionPct;
  final double baselineSevere3yr;
  final double expectedSeverePrevented3yr;
  final double roiPreventedPer10L;
  final HonestyCard honestyCard;
  final EmergencyAuthority emergencyAndAuthority;
  final MorthBlackspotMeter morthBlackspotMeter;
  final NhaiPdSanction nhaiPdSanction;

  const HotspotSegment({
    required this.segmentId,
    required this.nhNo,
    required this.corridor,
    required this.kmBin500m,
    required this.lat,
    required this.lon,
    required this.designSpeedKmh,
    required this.lanes,
    required this.riskTier,
    required this.compositeRiskScore,
    required this.mlRiskProb,
    required this.speedShockScore,
    required this.curveSurpriseIndex,
    required this.ruralFeederCount,
    required this.histCrashes,
    required this.histFatal,
    required this.histSevere,
    required this.nightRate,
    required this.severityFloorTriggered,
    required this.emergingSpike,
    required this.liveIncidentsCount,
    required this.rootCauses,
    required this.recommendedInterventions,
    required this.recommendedIds,
    required this.guardrailsBlocked,
    required this.villageTransitionPlan,
    required this.packageCostLakhs,
    required this.packageCombinedCmf,
    required this.expectedCrashReductionPct,
    required this.baselineSevere3yr,
    required this.expectedSeverePrevented3yr,
    required this.roiPreventedPer10L,
    required this.honestyCard,
    required this.emergencyAndAuthority,
    required this.morthBlackspotMeter,
    required this.nhaiPdSanction,
  });

  factory HotspotSegment.fromJson(Map<String, dynamic> json) {
    return HotspotSegment(
      segmentId: json['segment_id']?.toString() ?? '',
      nhNo: json['nh_no']?.toString() ?? 'NH-544',
      corridor: json['corridor']?.toString() ?? '',
      kmBin500m: (json['km_bin_500m'] as num?)?.toDouble() ?? 0.0,
      lat: (json['lat'] as num?)?.toDouble() ?? 10.96,
      lon: (json['lon'] as num?)?.toDouble() ?? 77.02,
      designSpeedKmh: (json['design_speed_kmh'] as num?)?.toInt() ?? 70,
      lanes: (json['lanes'] as num?)?.toInt() ?? 2,
      riskTier: json['risk_tier']?.toString() ?? 'LOW',
      compositeRiskScore:
          (json['composite_risk_score'] as num?)?.toDouble() ?? 0.0,
      mlRiskProb: (json['ml_risk_prob'] as num?)?.toDouble() ?? 0.0,
      speedShockScore: (json['speed_shock_score'] as num?)?.toDouble() ?? 0.0,
      curveSurpriseIndex:
          (json['curve_surprise_index'] as num?)?.toDouble() ?? 0.0,
      ruralFeederCount: (json['rural_feeder_count'] as num?)?.toInt() ?? 0,
      histCrashes: (json['hist_crashes'] as num?)?.toInt() ?? 0,
      histFatal: (json['hist_fatal'] as num?)?.toInt() ?? 0,
      histSevere: (json['hist_severe'] as num?)?.toInt() ?? 0,
      nightRate: (json['night_rate'] as num?)?.toDouble() ?? 0.0,
      severityFloorTriggered:
          json['severity_floor_triggered'] as bool? ?? false,
      emergingSpike: json['emerging_spike'] as bool? ?? false,
      liveIncidentsCount: (json['live_incidents_count'] as num?)?.toInt() ?? 0,
      rootCauses: (json['root_causes'] as List<dynamic>? ?? [])
          .map((e) => TreeShapDriver.fromJson(e as Map<String, dynamic>))
          .toList(),
      recommendedInterventions:
          (json['recommended_interventions'] as List<dynamic>? ?? [])
              .map((e) => IrcIntervention.fromJson(e as Map<String, dynamic>))
              .toList(),
      recommendedIds: (json['recommended_ids'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      guardrailsBlocked: (json['guardrails_blocked'] as List<dynamic>? ?? [])
          .map((e) => GuardrailBlock.fromJson(e as Map<String, dynamic>))
          .toList(),
      villageTransitionPlan: json['village_transition_plan'] != null
          ? VillageTransitionPlan.fromJson(
              json['village_transition_plan'] as Map<String, dynamic>)
          : null,
      packageCostLakhs: (json['package_cost_lakhs'] as num?)?.toDouble() ?? 0.0,
      packageCombinedCmf:
          (json['package_combined_cmf'] as num?)?.toDouble() ?? 1.0,
      expectedCrashReductionPct:
          (json['expected_crash_reduction_pct'] as num?)?.toDouble() ?? 0.0,
      baselineSevere3yr:
          (json['baseline_severe_3yr'] as num?)?.toDouble() ?? 0.0,
      expectedSeverePrevented3yr:
          (json['expected_severe_prevented_3yr'] as num?)?.toDouble() ?? 0.0,
      roiPreventedPer10L:
          (json['roi_prevented_per_10l'] as num?)?.toDouble() ?? 0.0,
      honestyCard: HonestyCard.fromJson(
          (json['honesty_card'] as Map<String, dynamic>?) ?? {}),
      emergencyAndAuthority: EmergencyAuthority.fromJson(
          (json['emergency_and_authority'] as Map<String, dynamic>?) ?? {}),
      morthBlackspotMeter: MorthBlackspotMeter.fromJson(
          (json['morth_blackspot_meter'] as Map<String, dynamic>?) ?? {}),
      nhaiPdSanction: NhaiPdSanction.fromJson(
          (json['nhai_pd_sanction'] as Map<String, dynamic>?) ?? {}),
    );
  }
}
