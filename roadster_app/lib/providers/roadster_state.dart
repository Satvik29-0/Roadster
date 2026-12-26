import 'package:flutter/foundation.dart';

import '../models/briefs_and_metrics.dart';
import '../models/hotspot.dart';
import '../services/roadpulse_repository.dart';

class RoadsterState extends ChangeNotifier {
  final RoadpulseRepository repository;

  RoadsterState({RoadpulseRepository? repo})
      : repository = repo ?? RoadpulseRepository();

  bool isLoading = true;
  bool liveConnected = false;
  String modelVersion = 'v2.1-wsp-calibrated';
  String corridorName = 'NH-544 Chengapally-Coimbatore-Walayar (Tamil Nadu)';
  String selectedRoad = 'NH-544';
  String selectedState = 'Tamil Nadu';
  int allIndiaNhAccidents2024 = 150958;
  int allIndiaNhKilled2024 = 64772;

  List<HotspotSegment> hotspots = [];
  List<FastagCorridor> fastagCorridors = [];
  List<RegionBrief> regions = [];
  List<ModelComparisonRow> modelComparison = [];
  List<FailureAuditSlice> failureAudit = [];
  GuardrailAudit guardrailAudit = const GuardrailAudit(
    segmentsAudited: 164,
    unsafeIntercepted: 60,
    violationsAfter: 0,
    compliancePct: 100.0,
  );
  DriftGuardReport? driftGuardReport;
  List<IndiaHighwaySegment> indiaHighways = [];

  WeatherAlertResponse? weatherAlerts;
  final List<String> activeWspPatches = [];
  double? lastWspLatencyMs;

  int currentTabIndex = 0;
  bool isDriverMode = false;

  Future<void> initialize() async {
    isLoading = true;
    notifyListeners();
    final data = await repository.loadInitialData();
    corridorName = data.corridorName;
    hotspots = data.hotspots;
    fastagCorridors = data.fastagCorridors;
    regions = data.regions;
    modelComparison = data.modelComparison;
    failureAudit = data.failureAudit;
    guardrailAudit = data.guardrailAudit;
    driftGuardReport = data.driftGuardReport;
    indiaHighways = data.indiaHighways;
    allIndiaNhAccidents2024 = data.allIndiaNhAccidents2024;
    allIndiaNhKilled2024 = data.allIndiaNhKilled2024;
    liveConnected = data.liveConnected;
    modelVersion = data.modelVersion;
    weatherAlerts = await repository.fetchWeatherAlerts(hotspots);
    isLoading = false;
    notifyListeners();
  }

  void setTab(int index) {
    currentTabIndex = index;
    notifyListeners();
  }

  void setScope(String road, String regionState) {
    selectedRoad = road;
    selectedState = regionState;
    notifyListeners();
  }

  void toggleDriverMode(bool enabled) {
    isDriverMode = enabled;
    notifyListeners();
  }

  Future<void> updateServerUrl(String newUrl) async {
    repository.baseUrl = newUrl.trim();
    await initialize();
  }

  int get criticalCount =>
      hotspots.where((h) => h.riskTier.toUpperCase() == 'CRITICAL').length;

  int get highCount =>
      hotspots.where((h) => h.riskTier.toUpperCase() == 'HIGH').length;

  int get totalRuralFeeders =>
      hotspots.fold<int>(0, (sum, h) => sum + h.ruralFeederCount);

  int get darkStretchesCount =>
      hotspots.where((h) => h.nightRate >= 0.45).length;

  HotspotSegment? get peakHotspot => hotspots.isEmpty ? null : hotspots.first;

  Future<void> applyWspPatch(String preset, double alpha) async {
    final res = await repository.applyWspPatch(preset, alpha);
    if (!activeWspPatches.contains(preset)) {
      activeWspPatches.add(preset);
    }
    final report = res['patch_report'] as Map<String, dynamic>?;
    lastWspLatencyMs = (report?['latency_ms'] as num?)?.toDouble() ?? 0.048;

    if (liveConnected) {
      final refreshed = await repository.loadInitialData();
      hotspots = refreshed.hotspots;
    } else {
      // Simulate offline weight-space nudge for night/wet/feeder risk
      hotspots = hotspots.map((h) {
        double boost = 0.0;
        if (preset == 'monsoon_night' && h.nightRate >= 0.4) {
          boost = 3.5 * alpha;
        } else if (preset == 'fatigue_truck' && h.histSevere >= 3) {
          boost = 2.8 * alpha;
        } else if (preset == 'rural_feeder_surge' && h.ruralFeederCount >= 1) {
          boost = 3.0 * alpha;
        }
        if (boost == 0.0) return h;
        final nextScore = (h.compositeRiskScore + boost).clamp(0.0, 100.0);
        return HotspotSegment(
          segmentId: h.segmentId,
          nhNo: h.nhNo,
          corridor: h.corridor,
          kmBin500m: h.kmBin500m,
          lat: h.lat,
          lon: h.lon,
          designSpeedKmh: h.designSpeedKmh,
          lanes: h.lanes,
          riskTier: nextScore >= 70
              ? 'CRITICAL'
              : (nextScore >= 48
                  ? 'HIGH'
                  : (nextScore >= 30 ? 'MODERATE' : 'LOW')),
          compositeRiskScore: double.parse(nextScore.toStringAsFixed(1)),
          mlRiskProb: h.mlRiskProb,
          speedShockScore: h.speedShockScore,
          curveSurpriseIndex: h.curveSurpriseIndex,
          ruralFeederCount: h.ruralFeederCount,
          histCrashes: h.histCrashes,
          histFatal: h.histFatal,
          histSevere: h.histSevere,
          nightRate: h.nightRate,
          severityFloorTriggered: h.severityFloorTriggered,
          emergingSpike: h.emergingSpike,
          liveIncidentsCount: h.liveIncidentsCount,
          rootCauses: h.rootCauses,
          recommendedInterventions: h.recommendedInterventions,
          recommendedIds: h.recommendedIds,
          guardrailsBlocked: h.guardrailsBlocked,
          villageTransitionPlan: h.villageTransitionPlan,
          packageCostLakhs: h.packageCostLakhs,
          packageCombinedCmf: h.packageCombinedCmf,
          expectedCrashReductionPct: h.expectedCrashReductionPct,
          baselineSevere3yr: h.baselineSevere3yr,
          expectedSeverePrevented3yr: h.expectedSeverePrevented3yr,
          roiPreventedPer10L: h.roiPreventedPer10L,
          honestyCard: h.honestyCard,
          emergencyAndAuthority: h.emergencyAndAuthority,
          morthBlackspotMeter: h.morthBlackspotMeter,
          nhaiPdSanction: h.nhaiPdSanction,
        );
      }).toList()
        ..sort((a, b) =>
            b.compositeRiskScore.compareTo(a.compositeRiskScore));
    }
    notifyListeners();
  }

  Future<void> rollbackWsp() async {
    await repository.rollbackWsp();
    activeWspPatches.clear();
    lastWspLatencyMs = null;
    final data = await repository.loadInitialData();
    hotspots = data.hotspots;
    notifyListeners();
  }

  Future<Map<String, dynamic>> ingestEdarIncident({
    required double lat,
    required double lon,
    required int severityCode,
    required int hour,
    required String weather,
    required String vehicleClass,
  }) async {
    final res = await repository.submitEdarIncident(
      lat: lat,
      lon: lon,
      severityCode: severityCode,
      hour: hour,
      weather: weather,
      vehicleClass: vehicleClass,
    );
    if (liveConnected) {
      final data = await repository.loadInitialData();
      hotspots = data.hotspots;
      notifyListeners();
    }
    return res;
  }
}
