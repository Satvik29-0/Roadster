import 'package:flutter_test/flutter_test.dart';
import 'package:roadster_app/main.dart';
import 'package:roadster_app/providers/roadster_state.dart';
import 'package:roadster_app/services/driver_telemetry_service.dart';
import 'package:roadster_app/services/driver_voice_service.dart';
import 'package:roadster_app/services/roadpulse_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Offline repository loads 164 NH-544 segments & runs IRC guardrail + Knapsack',
      () async {
    final repo = RoadpulseRepository(baseUrl: 'http://127.0.0.1:59999');
    final data = await repo.loadInitialData();

    expect(data.hotspots.length, 443);
    expect(data.fastagCorridors.length, 101);
    expect(data.indiaHighways.length, 10317);
    expect(data.allIndiaNhAccidents2024, 150958);
    expect(data.regions.isNotEmpty, true);
    expect(data.guardrailAudit.compliancePct, 100.0);
    expect(data.driftGuardReport.schemaPassed, true);
    expect(data.driftGuardReport.hsmCx, 0.6868);

    // Test IRC:99-2018 Guardrail blocking mainline speed breaker
    final peak = data.hotspots.first;
    final whatIf = await repo.simulateWhatIf(
      peak,
      ['UNSAFE_MAINLINE_BREAKER', 'IRC_35_SOLAR_LIT'],
    );
    expect(whatIf.guardrailsBlocked.isNotEmpty, true);
    expect(
      whatIf.approvedInterventions.any((i) => i.id == 'IRC_SP84_FEEDER_PKG'),
      true,
    );
    expect(whatIf.combinedCmf >= 0.35, true);

    // Test 0/1 Knapsack Budget Optimizer
    final budget = await repo.optimizeBudget(data.hotspots, 50.0);
    expect(budget.stretchesTreated > 0, true);
    expect(budget.budgetSpentLakhs <= 50.0, true);
    expect(budget.improvementPct > 0, true);
  });

  testWidgets('RoadsterApp renders Home dashboard and 5 navigation tabs',
      (WidgetTester tester) async {
    final state = RoadsterState(
      repo: RoadpulseRepository(baseUrl: 'http://127.0.0.1:59999'),
    );
    await tester.runAsync(() => state.initialize());

    await tester.pumpWidget(RoadsterApp(initialState: state));
    await tester.pump();

    expect(find.text('ROADSTER'), findsOneWidget);
    expect(find.text('Rural Crash Intelligence'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Quick Actions'), 200);
    expect(find.text('Quick Actions'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Map'), findsOneWidget);
    expect(find.text('Analysis'), findsOneWidget);
    expect(find.text('Simulate'), findsOneWidget);
    expect(find.text('Reports'), findsOneWidget);

    // Tap Analysis tab and MLOps v2.2 sub-tab
    await tester.tap(find.text('Analysis'));
    await tester.pump();
    expect(find.text('Risk Analysis & Audit'), findsOneWidget);

    await tester.tap(find.text('MLOps v2.2'));
    await tester.pump();
    expect(find.text('4-Tier Industry MLOps Drift Guard'), findsOneWidget);

    // Tap Simulate tab
    await tester.tap(find.text('Simulate'));
    await tester.pump();
    expect(find.text('Safety Simulator'), findsOneWidget);

    // Tap Reports tab
    await tester.tap(find.text('Reports'));
    await tester.pump();
    expect(find.text('NHAI Work Orders & Reports'), findsOneWidget);
  });

  testWidgets('Driver Mode switches to Driver Co-Pilot HUD',
      (WidgetTester tester) async {
    final state = RoadsterState(
      repo: RoadpulseRepository(baseUrl: 'http://127.0.0.1:59999'),
    );
    await tester.runAsync(() => state.initialize());
    await tester.pumpWidget(RoadsterApp(initialState: state));
    await tester.pump();

    await tester.tap(find.text('Driver'));
    await tester.pump();
    expect(find.text('ROADSTER CO-PILOT'), findsOneWidget);
    expect(find.text('CURRENT SPEED'), findsOneWidget);
    expect(find.text('Driver Alert Notifications'), findsNothing);
    expect(find.text('Voice On'), findsOneWidget);
  });

  test('DriverVoiceService speaks overspeed and high-fatal zone alerts with cooldown',
      () async {
    final spoken = <String>[];
    final voice = DriverVoiceService(
      speakerOverride: (text) async => spoken.add(text),
    );
    final repo = RoadpulseRepository(baseUrl: 'http://127.0.0.1:59999');
    final data = await repo.loadInitialData();
    final fatalSeg = data.hotspots
        .firstWhere((h) => h.riskTier == 'CRITICAL' && h.histFatal >= 2);

    expect(await voice.speakOverspeed(95, 70), true);
    expect(await voice.speakOverspeed(96, 70), false); // cooldown active
    expect(await voice.speakFatalZone(fatalSeg, 300, true), true);
    expect(await voice.speakFatalZone(fatalSeg, 250, true), false); // deduped
    expect(spoken.length, 2);
  });

  test('DriverTelemetryService detects overspeeding and high-fatal zone proximity',
      () async {
    final repo = RoadpulseRepository(baseUrl: 'http://127.0.0.1:59999');
    final data = await repo.loadInitialData();
    final fatalSeg = data.hotspots
        .firstWhere((h) => h.riskTier == 'CRITICAL' && h.histFatal >= 2);

    // Inside fatal zone + overspeeding
    final snapInside = DriverTelemetryService.evaluate(
      lat: fatalSeg.lat,
      lon: fatalSeg.lon,
      currentSpeedKmh: fatalSeg.designSpeedKmh + 20.0,
      segments: data.hotspots,
    );
    expect(snapInside.isOverspeeding, true);
    expect(snapInside.excessSpeedKmh, 20.0);
    expect(snapInside.fatalProximity, FatalZoneProximity.inside);

    // ~1 km away -> approaching fatal zone
    final snapApproaching = DriverTelemetryService.evaluate(
      lat: fatalSeg.lat + 0.008,
      lon: fatalSeg.lon,
      currentSpeedKmh: 50.0,
      segments: data.hotspots,
    );
    expect(snapApproaching.isOverspeeding, false);
    expect(snapApproaching.fatalProximity, FatalZoneProximity.approaching);
  });
}
