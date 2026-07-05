import 'package:flutter/material.dart';

import '../widgets/common.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  bool _trackingActive = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F6F4),
      body: SafeArea(
        child: Column(
          children: [
            ScreenHeader(
              title: 'Family map',
              subtitle: null,
              trailing: const CircleAvatar(
                radius: 18,
                backgroundColor: Color(0xFFE6F1FB),
                child: Icon(Icons.person, color: kAccent),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 6),
              child: Row(
                children: [
                  Icon(Icons.circle, size: 8, color: _trackingActive ? kSuccess : Colors.grey),
                  const SizedBox(width: 4),
                  Text(
                    _trackingActive ? 'Tracking active' : 'Tracking paused',
                    style: TextStyle(fontSize: 12, color: _trackingActive ? kSuccess : Colors.grey),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const _MapView(),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(18, 14, 18, 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Row(
                            children: [
                              Expanded(
                                child: StatCard(label: 'Distance today', value: '12.4 km'),
                              ),
                              SizedBox(width: 10),
                              Expanded(
                                child: StatCard(label: 'Battery mode', value: 'Adaptive'),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          const InfoRow(
                            icon: Icons.location_on_outlined,
                            iconColor: kAccent,
                            title: 'Maple street, apt 4B',
                            subtitle: 'Updated 2 min ago',
                          ),
                          const InfoRow(
                            icon: Icons.notifications_outlined,
                            iconColor: kWarning,
                            title: 'Left home zone at 8:14 AM',
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 80),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => setState(() => _trackingActive = !_trackingActive),
        backgroundColor: _trackingActive ? kDanger : kSuccess,
        icon: Icon(_trackingActive ? Icons.pause : Icons.play_arrow),
        label: Text(_trackingActive ? 'Pause tracking' : 'Start tracking'),
      ),
    );
  }
}

class _MapView extends StatelessWidget {
  const _MapView();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 320,
      margin: const EdgeInsets.symmetric(horizontal: 18),
      decoration: BoxDecoration(
        color: kCardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: kBorder),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          // Placeholder map background. Replace this CustomPaint with
          // GoogleMap(...) from google_maps_flutter, or FlutterMap(...)
          // from flutter_map, once an API key and plugin are wired up.
          CustomPaint(size: Size.infinite, painter: _MapPainter()),
          Positioned(
            bottom: 12,
            right: 12,
            child: Column(
              children: [
                _MapButton(icon: Icons.add, onTap: () {}),
                const SizedBox(height: 6),
                _MapButton(icon: Icons.remove, onTap: () {}),
                const SizedBox(height: 6),
                _MapButton(icon: Icons.my_location, onTap: () {}),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MapButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _MapButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Container(
          width: 32,
          height: 32,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0x1F000000)),
          ),
          child: Icon(icon, size: 16),
        ),
      ),
    );
  }
}

class _MapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final gridPaint = Paint()
      ..color = const Color(0x14000000)
      ..strokeWidth = 1;
    for (final f in [0.25, 0.5, 0.75]) {
      canvas.drawLine(Offset(0, h * f), Offset(w, h * f), gridPaint);
      canvas.drawLine(Offset(w * f, 0), Offset(w * f, h), gridPaint);
    }

    final routePaint = Paint()
      ..color = kAccent
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final path = Path()
      ..moveTo(w * 0.11, h * 0.81)
      ..cubicTo(w * 0.25, h * 0.62, w * 0.36, h * 0.69, w * 0.44, h * 0.53)
      ..cubicTo(w * 0.55, h * 0.34, w * 0.64, h * 0.34, w * 0.72, h * 0.28)
      ..cubicTo(w * 0.78, h * 0.24, w * 0.83, h * 0.22, w * 0.89, h * 0.16);
    canvas.drawPath(_dashPath(path, dashWidth: 6, gapWidth: 6), routePaint);

    final zoneCenter = Offset(w * 0.33, h * 0.47);
    canvas.drawCircle(zoneCenter, 40, Paint()..color = const Color(0x220F6E56));
    canvas.drawCircle(
      zoneCenter,
      40,
      Paint()
        ..color = const Color(0xFF0F6E56)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );

    final tp = TextPainter(
      text: const TextSpan(
        text: 'Home zone',
        style: TextStyle(fontSize: 11, color: Color(0xFF085041)),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, zoneCenter - Offset(tp.width / 2, tp.height / 2));

    canvas.drawCircle(Offset(w * 0.11, h * 0.81), 5, Paint()..color = const Color(0xFF888780));

    final markerCenter = Offset(w * 0.89, h * 0.16);
    canvas.drawCircle(markerCenter, 20, Paint()..color = const Color(0x33378ADD));
    canvas.drawCircle(markerCenter, 12, Paint()..color = kAccent);
    canvas.drawCircle(markerCenter, 4, Paint()..color = Colors.white);
  }

  Path _dashPath(Path source, {required double dashWidth, required double gapWidth}) {
    final dest = Path();
    for (final metric in source.computeMetrics()) {
      double distance = 0;
      bool draw = true;
      while (distance < metric.length) {
        final len = draw ? dashWidth : gapWidth;
        final next = (distance + len).clamp(0, metric.length);
        if (draw) {
          dest.addPath(metric.extractPath(distance, next.toDouble()), Offset.zero);
        }
        distance = next.toDouble();
        draw = !draw;
      }
    }
    return dest;
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
