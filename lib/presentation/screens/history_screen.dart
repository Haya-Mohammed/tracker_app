import 'package:flutter/material.dart';

import '../widgets/common.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  int _rangeIndex = 0;
  final _ranges = const ['Today', 'Yesterday', 'This week', 'Custom'];

  final _entries = const [
    _HistoryEntry(
      time: '8:14 AM',
      title: 'Left home zone',
      subtitle: '24 Maple street',
      icon: Icons.logout,
      color: kWarning,
    ),
    _HistoryEntry(
      time: '8:42 AM',
      title: 'Arrived at Lincoln elementary',
      subtitle: '3.1 km · 18 min',
      icon: Icons.school_outlined,
      color: kAccent,
    ),
    _HistoryEntry(
      time: '3:10 PM',
      title: 'Left Lincoln elementary',
      subtitle: '142 Oak avenue',
      icon: Icons.logout,
      color: kWarning,
    ),
    _HistoryEntry(
      time: '3:34 PM',
      title: 'Entered home zone',
      subtitle: '24 Maple street',
      icon: Icons.login,
      color: kSuccess,
    ),
    _HistoryEntry(
      time: '6:02 PM',
      title: 'Left home zone',
      subtitle: '24 Maple street',
      icon: Icons.logout,
      color: kWarning,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F6F4),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const ScreenHeader(title: 'Location history', subtitle: 'Movement and zone events'),
            SizedBox(
              height: 36,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 18),
                itemCount: _ranges.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, i) => ChipToggle(
                  label: _ranges[i],
                  selected: i == _rangeIndex,
                  onTap: () => setState(() => _rangeIndex = i),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: ListView(
                physics: const BouncingScrollPhysics(),
                children: [
                  const _RoutePreview(),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 10, 18, 4),
                    child: Row(
                      children: const [
                        Expanded(
                          child: StatCard(label: 'Total distance', value: '18.7 km'),
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: StatCard(label: 'Active time', value: '2h 40m'),
                        ),
                      ],
                    ),
                  ),
                  SectionCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Padding(
                          padding: EdgeInsets.only(bottom: 4),
                          child: Text(
                            'Timeline',
                            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                          ),
                        ),
                        for (final e in _entries)
                          InfoRow(
                            icon: e.icon,
                            iconColor: e.color,
                            title: e.title,
                            subtitle: '${e.time} · ${e.subtitle}',
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 80),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HistoryEntry {
  final String time;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  const _HistoryEntry({
    required this.time,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
  });
}

class _RoutePreview extends StatelessWidget {
  const _RoutePreview();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 160,
      margin: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
      decoration: BoxDecoration(
        color: kCardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: kBorder),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          CustomPaint(size: Size.infinite, painter: _RoutePainter()),
          Positioned(
            left: 10,
            bottom: 10,
            child: Row(
              children: [
                _LegendDot(color: const Color(0xFF888780)),
                const SizedBox(width: 4),
                const Text('Start', style: TextStyle(fontSize: 10)),
                const SizedBox(width: 10),
                const _LegendDot(color: kAccent),
                const SizedBox(width: 4),
                const Text('Now', style: TextStyle(fontSize: 10)),
              ],
            ),
          ),
          Positioned(
            right: 10,
            top: 10,
            child: TextButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.play_circle_outline, size: 16),
              label: const Text('Playback', style: TextStyle(fontSize: 11)),
              style: TextButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: kAccent,
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  const _LegendDot({required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

class _RoutePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final paint = Paint()
      ..color = kAccent
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final path = Path()
      ..moveTo(w * 0.08, h * 0.85)
      ..cubicTo(w * 0.2, h * 0.55, w * 0.32, h * 0.7, w * 0.42, h * 0.4)
      ..cubicTo(w * 0.5, h * 0.18, w * 0.6, h * 0.5, w * 0.7, h * 0.35)
      ..cubicTo(w * 0.8, h * 0.22, w * 0.85, h * 0.3, w * 0.92, h * 0.15);
    canvas.drawPath(path, paint);

    canvas.drawCircle(Offset(w * 0.08, h * 0.85), 5, Paint()..color = const Color(0xFF888780));
    canvas.drawCircle(Offset(w * 0.92, h * 0.15), 6, Paint()..color = kAccent);
    canvas.drawCircle(Offset(w * 0.92, h * 0.15), 3, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
