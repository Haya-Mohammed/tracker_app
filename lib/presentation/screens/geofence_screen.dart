import 'package:flutter/material.dart';

import '../widgets/common.dart';

class GeofenceScreen extends StatefulWidget {
  const GeofenceScreen({super.key});

  @override
  State<GeofenceScreen> createState() => _GeofenceScreenState();
}

class _Zone {
  final String name;
  final String address;
  final String radius;
  final IconData icon;
  bool enterAlert;
  bool exitAlert;
  bool enabled;
  _Zone({
    required this.name,
    required this.address,
    required this.radius,
    required this.icon,
    this.enterAlert = true,
    this.exitAlert = true,
    this.enabled = true,
  });
}

class _GeofenceScreenState extends State<GeofenceScreen> {
  final List<_Zone> _zones = [
    _Zone(name: 'Home', address: '24 Maple street', radius: '150 m', icon: Icons.home_outlined),
    _Zone(
      name: 'Office',
      address: '500 Market street',
      radius: '100 m',
      icon: Icons.apartment_outlined,
    ),
    _Zone(
      name: 'Lincoln elementary',
      address: '142 Oak avenue',
      radius: '120 m',
      icon: Icons.school_outlined,
      exitAlert: false,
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
            const ScreenHeader(title: 'Geofencing', subtitle: 'Virtual boundaries & alerts'),
            Expanded(
              child: ListView(
                physics: const BouncingScrollPhysics(),
                children: [
                  const _ZoneMapPreview(),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 12, 18, 4),
                    child: Row(
                      children: [
                        const Text(
                          'Your zones',
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                        ),
                        const Spacer(),
                        TextButton.icon(
                          onPressed: () {},
                          icon: const Icon(Icons.add, size: 16),
                          label: const Text('Add zone', style: TextStyle(fontSize: 12)),
                          style: TextButton.styleFrom(
                            foregroundColor: kAccent,
                            padding: EdgeInsets.zero,
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                        ),
                      ],
                    ),
                  ),
                  for (final zone in _zones)
                    _ZoneCard(zone: zone, onChanged: () => setState(() {})),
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

class _ZoneMapPreview extends StatelessWidget {
  const _ZoneMapPreview();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 180,
      margin: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
      decoration: BoxDecoration(
        color: kCardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: kBorder),
      ),
      clipBehavior: Clip.antiAlias,
      child: CustomPaint(size: Size.infinite, painter: _ZonesPainter()),
    );
  }
}

class _ZonesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final gridPaint = Paint()
      ..color = const Color(0x14000000)
      ..strokeWidth = 1;
    for (final f in [0.33, 0.66]) {
      canvas.drawLine(Offset(0, h * f), Offset(w, h * f), gridPaint);
      canvas.drawLine(Offset(w * f, 0), Offset(w * f, h), gridPaint);
    }

    _zone(canvas, Offset(w * 0.28, h * 0.55), 36, const Color(0xFF0F6E56), 'Home');
    _zone(canvas, Offset(w * 0.7, h * 0.3), 28, kAccent, 'Office');
    _zone(canvas, Offset(w * 0.62, h * 0.78), 24, kWarning, 'School');
  }

  void _zone(Canvas canvas, Offset center, double radius, Color color, String label) {
    canvas.drawCircle(center, radius, Paint()..color = color.withOpacity(0.15));
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
    canvas.drawCircle(center, 4, Paint()..color = color);

    final tp = TextPainter(
      text: TextSpan(
        text: label,
        style: TextStyle(fontSize: 10, color: color.withOpacity(0.9)),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, center + Offset(-tp.width / 2, radius + 4));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _ZoneCard extends StatelessWidget {
  final _Zone zone;
  final VoidCallback onChanged;
  const _ZoneCard({required this.zone, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: kAccent.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(zone.icon, size: 18, color: kAccent),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      zone.name,
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                    ),
                    Text(
                      '${zone.address} · ${zone.radius} radius',
                      style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                    ),
                  ],
                ),
              ),
              Switch(
                value: zone.enabled,
                activeColor: kAccent,
                onChanged: (v) {
                  zone.enabled = v;
                  onChanged();
                },
              ),
            ],
          ),
          if (zone.enabled) ...[
            const Divider(height: 18),
            Row(
              children: [
                Expanded(
                  child: _AlertToggle(
                    label: 'Alert on entry',
                    value: zone.enterAlert,
                    onChanged: (v) {
                      zone.enterAlert = v;
                      onChanged();
                    },
                  ),
                ),
                Expanded(
                  child: _AlertToggle(
                    label: 'Alert on exit',
                    value: zone.exitAlert,
                    onChanged: (v) {
                      zone.exitAlert = v;
                      onChanged();
                    },
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _AlertToggle extends StatelessWidget {
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;
  const _AlertToggle({required this.label, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Checkbox(
          value: value,
          activeColor: kAccent,
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          onChanged: (v) => onChanged(v ?? false),
        ),
        Expanded(child: Text(label, style: const TextStyle(fontSize: 12))),
      ],
    );
  }
}
