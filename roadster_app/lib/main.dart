import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/roadster_state.dart';
import 'screens/corridor_map_screen.dart';
import 'screens/driver_mode_screen.dart';
import 'screens/home_screen.dart';
import 'screens/reports_screen.dart';
import 'screens/risk_analysis_screen.dart';
import 'screens/safety_simulator_screen.dart';
import 'theme/roadster_theme.dart';

void main() {
  runApp(const RoadsterApp());
}

class RoadsterApp extends StatelessWidget {
  final RoadsterState? initialState;

  const RoadsterApp({super.key, this.initialState});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => initialState ?? (RoadsterState()..initialize()),
      child: MaterialApp(
        title: 'Roadster — Rural Crash Intelligence',
        debugShowCheckedModeBanner: false,
        theme: RoadsterTheme.build(),
        home: const RoadsterShell(),
      ),
    );
  }
}

class RoadsterShell extends StatelessWidget {
  const RoadsterShell({super.key});

  static const _screens = [
    HomeScreen(),
    CorridorMapScreen(),
    RiskAnalysisScreen(),
    SafetySimulatorScreen(),
    ReportsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final state = context.watch<RoadsterState>();

    if (state.isLoading) {
      return Scaffold(
        backgroundColor: RoadsterColors.background,
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(22),
                child: Image.asset(
                  'assets/images/roadster_logo.jpg',
                  width: 76,
                  height: 76,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'ROADSTER',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.0,
                ),
              ),
              const SizedBox(height: 8),
              const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: RoadsterColors.orange,
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (state.isDriverMode) {
      return const DriverModeScreen();
    }

    return Scaffold(
      body: IndexedStack(
        index: state.currentTabIndex,
        children: _screens,
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: RoadsterColors.card,
          border: Border(
            top: BorderSide(color: RoadsterColors.cardBorder, width: 1),
          ),
        ),
        child: BottomNavigationBar(
          currentIndex: state.currentTabIndex,
          onTap: state.setTab,
          type: BottomNavigationBarType.fixed,
          backgroundColor: RoadsterColors.card,
          elevation: 0,
          selectedItemColor: RoadsterColors.orange,
          unselectedItemColor: RoadsterColors.mutedText,
          selectedLabelStyle:
              const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
          unselectedLabelStyle:
              const TextStyle(fontSize: 11, fontWeight: FontWeight.w500),
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home_rounded),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.map_outlined),
              activeIcon: Icon(Icons.map_rounded),
              label: 'Map',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.bar_chart_outlined),
              activeIcon: Icon(Icons.bar_chart_rounded),
              label: 'Analysis',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.layers_outlined),
              activeIcon: Icon(Icons.layers_rounded),
              label: 'Simulate',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.description_outlined),
              activeIcon: Icon(Icons.description_rounded),
              label: 'Reports',
            ),
          ],
        ),
      ),
    );
  }
}
