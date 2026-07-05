import 'package:flutter/material.dart';

import '../widgets/common.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String _batteryMode = 'Adaptive';
  bool _backgroundTracking = true;
  bool _encryptStorage = true;
  bool _notifGeofence = true;
  bool _notifSharing = true;
  bool _notifSystem = false;

  void _pickBatteryMode() async {
    final selected = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        const modes = ['High accuracy', 'Adaptive', 'Battery saver'];
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(18, 16, 18, 8),
                child: Text(
                  'Battery mode',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                ),
              ),
              for (final mode in modes)
                ListTile(
                  title: Text(mode, style: const TextStyle(fontSize: 13)),
                  trailing: mode == _batteryMode ? const Icon(Icons.check, color: kAccent) : null,
                  onTap: () => Navigator.pop(context, mode),
                ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
    if (selected != null) setState(() => _batteryMode = selected);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F6F4),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const ScreenHeader(title: 'Settings', subtitle: 'Tracking, privacy & alerts'),
            Expanded(
              child: ListView(
                physics: const BouncingScrollPhysics(),
                children: [
                  _SectionLabel('Account'),
                  SectionCard(
                    padding: EdgeInsets.zero,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      child: InfoRow(
                        icon: Icons.person_outline,
                        iconColor: kAccent,
                        title: 'Alex Carter',
                        subtitle: 'alex.carter@email.com',
                        trailing: const Icon(Icons.chevron_right, size: 18, color: Colors.grey),
                        showTopBorder: false,
                      ),
                    ),
                  ),
                  _SectionLabel('Tracking'),
                  SectionCard(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Column(
                      children: [
                        _SwitchRow(
                          icon: Icons.bolt_outlined,
                          title: 'Background tracking',
                          subtitle: 'Keep recording when the app is closed',
                          value: _backgroundTracking,
                          onChanged: (v) => setState(() => _backgroundTracking = v),
                          showTopBorder: false,
                        ),
                        InkWell(
                          onTap: _pickBatteryMode,
                          child: InfoRow(
                            icon: Icons.battery_charging_full,
                            iconColor: kSuccess,
                            title: 'Battery mode',
                            subtitle: _batteryMode,
                            trailing: const Icon(Icons.chevron_right, size: 18, color: Colors.grey),
                          ),
                        ),
                      ],
                    ),
                  ),
                  _SectionLabel('Privacy & permissions'),
                  SectionCard(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Column(
                      children: [
                        InfoRow(
                          icon: Icons.gps_fixed,
                          iconColor: kAccent,
                          title: 'Location permission',
                          subtitle: 'Always allow',
                          trailing: const Icon(Icons.chevron_right, size: 18, color: Colors.grey),
                          showTopBorder: false,
                        ),
                        _SwitchRow(
                          icon: Icons.lock_outline,
                          title: 'Encrypt stored location data',
                          value: _encryptStorage,
                          onChanged: (v) => setState(() => _encryptStorage = v),
                        ),
                        InfoRow(
                          icon: Icons.delete_outline,
                          iconColor: kDanger,
                          title: 'Clear location history',
                          trailing: const Icon(Icons.chevron_right, size: 18, color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                  _SectionLabel('Notifications'),
                  SectionCard(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Column(
                      children: [
                        _SwitchRow(
                          icon: Icons.shield_outlined,
                          title: 'Geofence alerts',
                          value: _notifGeofence,
                          onChanged: (v) => setState(() => _notifGeofence = v),
                          showTopBorder: false,
                        ),
                        _SwitchRow(
                          icon: Icons.people_outline,
                          title: 'Sharing requests',
                          value: _notifSharing,
                          onChanged: (v) => setState(() => _notifSharing = v),
                        ),
                        _SwitchRow(
                          icon: Icons.warning_amber_outlined,
                          title: 'System alerts',
                          subtitle: 'Tracking stopped, low accuracy',
                          value: _notifSystem,
                          onChanged: (v) => setState(() => _notifSystem = v),
                        ),
                      ],
                    ),
                  ),
                  _SectionLabel('About'),
                  SectionCard(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Column(
                      children: const [
                        InfoRow(
                          icon: Icons.info_outline,
                          iconColor: Colors.grey,
                          title: 'App version',
                          subtitle: '1.0.0',
                          showTopBorder: false,
                        ),
                        InfoRow(icon: Icons.logout, iconColor: kDanger, title: 'Sign out'),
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

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 18, 4),
      child: Text(
        text.toUpperCase(),
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.4,
          color: Colors.grey.shade500,
        ),
      ),
    );
  }
}

class _SwitchRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
  final bool showTopBorder;
  const _SwitchRow({
    required this.icon,
    required this.title,
    this.subtitle,
    required this.value,
    required this.onChanged,
    this.showTopBorder = true,
  });

  @override
  Widget build(BuildContext context) {
    return InfoRow(
      icon: icon,
      iconColor: kAccent,
      title: title,
      subtitle: subtitle,
      showTopBorder: showTopBorder,
      trailing: Switch(value: value, activeColor: kAccent, onChanged: onChanged),
    );
  }
}
