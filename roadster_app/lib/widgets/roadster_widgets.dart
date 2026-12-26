import 'package:flutter/material.dart';

import '../models/hotspot.dart';
import '../providers/roadster_state.dart';
import '../theme/roadster_theme.dart';

class RiskBadge extends StatelessWidget {
  final String tier;
  final bool compact;

  const RiskBadge({super.key, required this.tier, this.compact = false});

  @override
  Widget build(BuildContext context) {
    final color = RoadsterColors.forTier(tier);
    final bg = RoadsterColors.softForTier(tier);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 3 : 5,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.25)),
      ),
      child: Text(
        tier.toUpperCase(),
        style: TextStyle(
          fontSize: compact ? 10 : 11,
          fontWeight: FontWeight.w800,
          color: color,
          letterSpacing: 0.4,
        ),
      ),
    );
  }
}

class KpiStatCard extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color bgColor;
  final Color accentColor;
  final VoidCallback? onTap;

  const KpiStatCard({
    super.key,
    required this.icon,
    required this.value,
    required this.label,
    required this.bgColor,
    required this.accentColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: bgColor,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 20, color: accentColor),
              const SizedBox(height: 8),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: RoadsterColors.charcoal,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: RoadsterColors.charcoal,
                  height: 1.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class QuickActionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const QuickActionTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: RoadsterColors.card,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: RoadsterColors.cardBorder),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: RoadsterColors.orangeSoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: RoadsterColors.orange, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: RoadsterColors.charcoal,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        color: RoadsterColors.mutedText,
                        height: 1.25,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CorridorHeroCard extends StatelessWidget {
  final HotspotSegment? peakHotspot;
  final VoidCallback onOpenMap;

  const CorridorHeroCard({
    super.key,
    required this.peakHotspot,
    required this.onOpenMap,
  });

  @override
  Widget build(BuildContext context) {
    final segId = peakHotspot?.segmentId ?? 'NH544-KM-024.0';
    final kmText = peakHotspot != null
        ? 'KM ${peakHotspot!.kmBin500m.toStringAsFixed(1)} · Risk ${peakHotspot!.compositeRiskScore.toStringAsFixed(0)}'
        : 'KM 24.0 · Risk 72';

    return Container(
      height: 188,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF1F2B21),
            Color(0xFF2B3D2C),
            Color(0xFF172219),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: RoadsterColors.charcoal.withOpacity(0.14),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Stack(
          children: [
            // Stylized highway & terrain lines
            CustomPaint(
              size: const Size(double.infinity, 188),
              painter: _CorridorTerrainPainter(),
            ),
            // Dark left readability gradient
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.black.withOpacity(0.72),
                    Colors.black.withOpacity(0.25),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
            // Glowing hotspot marker + callout
            Positioned(
              right: 22,
              top: 48,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: RoadsterColors.orange.withOpacity(0.25),
                    ),
                    child: Center(
                      child: Container(
                        width: 14,
                        height: 14,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: RoadsterColors.orange,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                    decoration: BoxDecoration(
                      color: RoadsterColors.charcoal.withOpacity(0.92),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.15),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          segId,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          kmText,
                          style: const TextStyle(
                            color: Color(0xFFD0CEC9),
                            fontSize: 10,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // Fullscreen icon top-right
            Positioned(
              top: 12,
              right: 12,
              child: Material(
                color: Colors.black.withOpacity(0.45),
                borderRadius: BorderRadius.circular(10),
                child: InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: onOpenMap,
                  child: const Padding(
                    padding: EdgeInsets.all(6),
                    child: Icon(Icons.fullscreen_rounded,
                        color: Colors.white, size: 18),
                  ),
                ),
              ),
            ),
            // Left content
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Corridor\nIntelligence',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                          height: 1.12,
                          letterSpacing: -0.3,
                        ),
                      ),
                      SizedBox(height: 5),
                      SizedBox(
                        width: 175,
                        child: Text(
                          'Explore risk zones, merges and safety insights.',
                          style: TextStyle(
                            color: Color(0xFFE0DDD6),
                            fontSize: 11,
                            height: 1.25,
                          ),
                        ),
                      ),
                    ],
                  ),
                  ElevatedButton(
                    onPressed: onOpenMap,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: RoadsterColors.background,
                      foregroundColor: RoadsterColors.charcoal,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 8),
                      minimumSize: const Size(0, 34),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    child: const Text(
                      'Open Map  →',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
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
}

class _CorridorTerrainPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = Colors.white.withOpacity(0.06)
      ..strokeWidth = 1;
    for (double x = 0; x < size.width; x += 28) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (double y = 0; y < size.height; y += 28) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    // Highway diagonal ribbon
    final roadPaint = Paint()
      ..color = const Color(0xFF9EA69B).withOpacity(0.55)
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(size.width * 0.56, -10),
      Offset(size.width * 0.78, size.height + 10),
      roadPaint,
    );

    final centerDash = Paint()
      ..color = Colors.white.withOpacity(0.75)
      ..strokeWidth = 1.5;
    canvas.drawLine(
      Offset(size.width * 0.56, -10),
      Offset(size.width * 0.78, size.height + 10),
      centerDash,
    );

    // Feeder road merge
    final feederPaint = Paint()
      ..color = const Color(0xFFC2C6BE).withOpacity(0.45)
      ..strokeWidth = 4;
    canvas.drawLine(
      Offset(size.width * 0.42, size.height * 0.65),
      Offset(size.width * 0.67, size.height * 0.46),
      feederPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class ServerStatusSheet extends StatefulWidget {
  final RoadsterState state;

  const ServerStatusSheet({super.key, required this.state});

  @override
  State<ServerStatusSheet> createState() => _ServerStatusSheetState();
}

class _ServerStatusSheetState extends State<ServerStatusSheet> {
  late TextEditingController _urlCtrl;

  @override
  void initState() {
    super.initState();
    _urlCtrl = TextEditingController(text: widget.state.repository.baseUrl);
  }

  @override
  void dispose() {
    _urlCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset(
                  'assets/images/roadster_logo.jpg',
                  width: 42,
                  height: 42,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Roadster Engine Status',
                      style:
                          TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                    ),
                    Text(
                      'Model: ${s.modelVersion}',
                      style: const TextStyle(
                          fontSize: 12, color: RoadsterColors.mutedText),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: s.liveConnected
                      ? RoadsterColors.mintTint
                      : RoadsterColors.peachTint,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  s.liveConnected ? 'LIVE API' : 'OFFLINE ENGINE',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: s.liveConnected
                        ? RoadsterColors.mintAccent
                        : RoadsterColors.peachAccent,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Text(
            'FastAPI Backend URL (optional)',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: _urlCtrl,
            decoration: InputDecoration(
              hintText: 'http://127.0.0.1:8000',
              filled: true,
              fillColor: RoadsterColors.card,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide:
                    const BorderSide(color: RoadsterColors.cardBorder),
              ),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Active WSP Patches: ${s.activeWspPatches.isEmpty ? "None (Base Weights)" : s.activeWspPatches.join(", ")}',
            style:
                const TextStyle(fontSize: 12, color: RoadsterColors.mutedText),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () async {
                await s.updateServerUrl(_urlCtrl.text);
                if (context.mounted) Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: RoadsterColors.charcoal,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: const Text('Reconnect & Sync',
                  style: TextStyle(fontWeight: FontWeight.w700)),
            ),
          ),
        ],
      ),
    );
  }
}
