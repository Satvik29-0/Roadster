import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/roadster_state.dart';
import '../theme/roadster_theme.dart';
import '../widgets/roadster_widgets.dart';
import 'segment_detail_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning, Officer';
    if (hour < 17) return 'Good afternoon, Officer';
    return 'Good evening, Officer';
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<RoadsterState>();
    final wx = state.weatherAlerts;
    final alertCount = wx?.priorityAlerts.length ?? 3;
    final rainMm = wx?.rainMm ?? 0.0;

    return SafeArea(
      child: RefreshIndicator(
        color: RoadsterColors.orange,
        onRefresh: state.initialize,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 24),
          children: [
            // Top Bar: Logo + ROADSTER + Bell + Profile
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.asset(
                    'assets/images/roadster_logo.jpg',
                    width: 40,
                    height: 40,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'ROADSTER',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.4,
                          color: RoadsterColors.charcoal,
                        ),
                      ),
                      Text(
                        'Rural Crash Intelligence',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: RoadsterColors.mutedText,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                ActionChip(
                  avatar: const Icon(Icons.directions_car_rounded,
                      size: 14, color: Colors.white),
                  label: const Text('Driver'),
                  visualDensity: VisualDensity.compact,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  backgroundColor: RoadsterColors.charcoal,
                  labelStyle: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                  side: BorderSide.none,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20)),
                  onPressed: () => state.toggleDriverMode(true),
                ),
                const SizedBox(width: 8),
                _CircleIconButton(
                  icon: Icons.notifications_none_rounded,
                  hasDot: true,
                  onTap: () => _showAlertsModal(context, state),
                ),
                const SizedBox(width: 8),
                _CircleIconButton(
                  icon: Icons.person_outline_rounded,
                  onTap: () {
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      backgroundColor: RoadsterColors.background,
                      shape: const RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.vertical(top: Radius.circular(24)),
                      ),
                      builder: (_) => ServerStatusSheet(state: state),
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 18),

            // Greeting
            Text(
              _greeting(),
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 4),
            const Text(
              'Monitor, analyze and make rural highways safer.',
              style: TextStyle(
                fontSize: 13.5,
                color: RoadsterColors.mutedText,
              ),
            ),
            const SizedBox(height: 14),

            // Corridor Selector Pill (black pill)
            GestureDetector(
              onTap: () => _showScopePicker(context, state),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: RoadsterColors.charcoal,
                  borderRadius: BorderRadius.circular(28),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.add_road_rounded,
                        color: Colors.white, size: 18),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        '${state.selectedRoad}  ⌄  |  ${state.selectedState}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () => state.setTab(1),
                      child: Container(
                        width: 34,
                        height: 34,
                        decoration: const BoxDecoration(
                          color: RoadsterColors.orange,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.near_me_rounded,
                          color: Colors.white,
                          size: 17,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // 4-Column KPI Stat Grid
            Row(
              children: [
                Expanded(
                  child: KpiStatCard(
                    icon: Icons.warning_amber_rounded,
                    value: '${state.criticalCount}',
                    label: 'Critical\nLocations',
                    bgColor: RoadsterColors.peachTint,
                    accentColor: RoadsterColors.peachAccent,
                    onTap: () => state.setTab(2),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: KpiStatCard(
                    icon: Icons.fork_right_rounded,
                    value: '${state.totalRuralFeeders}',
                    label: 'Village\nMerges',
                    bgColor: RoadsterColors.sandTint,
                    accentColor: RoadsterColors.sandAccent,
                    onTap: () => state.setTab(1),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: KpiStatCard(
                    icon: Icons.nights_stay_outlined,
                    value: '${state.darkStretchesCount}',
                    label: 'Dark\nStretches',
                    bgColor: RoadsterColors.lavenderTint,
                    accentColor: RoadsterColors.lavenderAccent,
                    onTap: () => state.setTab(2),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: KpiStatCard(
                    icon: Icons.cloud_outlined,
                    value: '$alertCount',
                    label: 'Weather\nAlerts',
                    bgColor: RoadsterColors.mintTint,
                    accentColor: RoadsterColors.mintAccent,
                    onTap: () => _showAlertsModal(context, state),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Corridor Intelligence Hero Card
            CorridorHeroCard(
              peakHotspot: state.peakHotspot,
              onOpenMap: () => state.setTab(1),
            ),
            const SizedBox(height: 18),

            // Quick Actions Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Quick Actions',
                    style: Theme.of(context).textTheme.titleMedium),
                GestureDetector(
                  onTap: () => state.setTab(2),
                  child: const Text(
                    'View All >',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: RoadsterColors.orange,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // 2x2 Quick Actions Grid
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 2.05,
              children: [
                QuickActionTile(
                  icon: Icons.layers_outlined,
                  title: 'Risk Analysis',
                  subtitle: 'Prioritize 164 500m blocks',
                  onTap: () => state.setTab(2),
                ),
                QuickActionTile(
                  icon: Icons.handyman_outlined,
                  title: 'Intervention Studio',
                  subtitle: 'IRC fixes & cost estimates',
                  onTap: () {
                    final peak = state.peakHotspot;
                    if (peak != null) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => SegmentDetailScreen(segment: peak),
                        ),
                      );
                    }
                  },
                ),
                QuickActionTile(
                  icon: Icons.play_arrow_outlined,
                  title: 'Safety Simulator',
                  subtitle: 'WSP & ₹ Knapsack budget',
                  onTap: () => state.setTab(3),
                ),
                QuickActionTile(
                  icon: Icons.description_outlined,
                  title: 'Work Orders',
                  subtitle: 'NHAI PD ≤ ₹25L sanction',
                  onTap: () => state.setTab(4),
                ),
              ],
            ),
            const SizedBox(height: 18),

            // Active Alerts Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Active Alerts',
                    style: Theme.of(context).textTheme.titleMedium),
                GestureDetector(
                  onTap: () => _showAlertsModal(context, state),
                  child: const Text(
                    'View All >',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: RoadsterColors.orange,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Weather / Monsoon Alert Card
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: RoadsterColors.card,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: RoadsterColors.cardBorder),
              ),
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: RoadsterColors.lavenderTint,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.thunderstorm_outlined,
                      color: RoadsterColors.lavenderAccent,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          rainMm > 0.2
                              ? 'Rain along NH-544 (${rainMm.toStringAsFixed(1)} mm)'
                              : 'Night & Wet Multiplier (${wx?.multiplier ?? 1.15}×)',
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: RoadsterColors.charcoal,
                          ),
                        ),
                        const SizedBox(height: 2),
                        const Text(
                          'Rule-02 audit: activate WSP Monsoon patch for 99.0% recall.',
                          style: TextStyle(
                            fontSize: 11.5,
                            color: RoadsterColors.mutedText,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: () => state.setTab(3),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: RoadsterColors.lavenderTint,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                        'Monsoon',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: RoadsterColors.lavenderAccent,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showScopePicker(BuildContext context, RoadsterState state) {
    final options = [
      ('NH-544', 'Tamil Nadu (500m Blackspot Audit)'),
      ('All-India FASTag', '38 NHs · ${state.fastagCorridors.length} Corridors'),
      ('NH-66 & State NHs', 'Maharashtra'),
      ('NH-544 & NH-66', 'Kerala'),
    ];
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
            const Text(
              'Select Highway Scope',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 4),
            Text(
              'MoRTH 2024 All-India NHs: ${state.allIndiaNhAccidents2024} accidents · ${state.allIndiaNhKilled2024} deaths',
              style: const TextStyle(
                  fontSize: 12, color: RoadsterColors.mutedText),
            ),
            const SizedBox(height: 12),
            ...options.map((opt) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const CircleAvatar(
                    backgroundColor: RoadsterColors.orangeSoft,
                    child: Icon(Icons.add_road_rounded,
                        color: RoadsterColors.orange, size: 18),
                  ),
                  title: Text(opt.$1,
                      style: const TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 14)),
                  subtitle:
                      Text(opt.$2, style: const TextStyle(fontSize: 12)),
                  onTap: () {
                    state.setScope(opt.$1, opt.$2);
                    Navigator.pop(context);
                  },
                )),
          ],
        ),
      ),
    );
  }

  void _showAlertsModal(BuildContext context, RoadsterState state) {
    final alerts = state.weatherAlerts?.priorityAlerts ?? [];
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
            Text(
              'Priority Patrol & Weather Alerts (${state.weatherAlerts?.multiplier ?? 1.15}×)',
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            ...alerts.take(5).map(
                  (a) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const CircleAvatar(
                      backgroundColor: RoadsterColors.peachTint,
                      child: Icon(Icons.local_police_outlined,
                          color: RoadsterColors.peachAccent, size: 18),
                    ),
                    title: Text(
                      '${a['segment_id']} · Live Risk ${a['tonight_live_risk']}',
                      style: const TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 13.5),
                    ),
                    subtitle: Text(
                      'Toll: ${a['nearest_toll_plaza']} · Patrol: ${a['helpline_patrol']}',
                      style: const TextStyle(fontSize: 11.5),
                    ),
                  ),
                ),
          ],
        ),
      ),
    );
  }
}

class _CircleIconButton extends StatelessWidget {
  final IconData icon;
  final bool hasDot;
  final VoidCallback onTap;

  const _CircleIconButton({
    required this.icon,
    this.hasDot = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: RoadsterColors.card,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: RoadsterColors.cardBorder),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(icon, size: 20, color: RoadsterColors.charcoal),
              if (hasDot)
                Positioned(
                  top: 9,
                  right: 10,
                  child: Container(
                    width: 7,
                    height: 7,
                    decoration: const BoxDecoration(
                      color: RoadsterColors.orange,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
