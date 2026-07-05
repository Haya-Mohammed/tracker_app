import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'presentation/screens/geofence_screen.dart';
import 'presentation/screens/history_screen.dart';
import 'presentation/screens/map_screen.dart';
import 'presentation/screens/settings_screen.dart';
import 'presentation/screens/share_screen.dart';
import 'presentation/widgets/common.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  Firebase.initializeApp();

  runApp(const LocationTrackerApp());
}

class LocationTrackerApp extends StatelessWidget {
  const LocationTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Location Tracker',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF6F6F4),
        colorScheme: ColorScheme.fromSeed(seedColor: kAccent, primary: kAccent),
        fontFamily: 'Roboto',
      ),
      home: const RootShell(),
    );
  }
}

class RootShell extends StatefulWidget {
  const RootShell({super.key});

  @override
  State<RootShell> createState() => _RootShellState();
}

class _NavItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  const _NavItem({required this.icon, required this.activeIcon, required this.label});
}

class _RootShellState extends State<RootShell> {
  int _navIndex = 0;

  final List<_NavItem> _navItems = const [
    _NavItem(icon: Icons.map_outlined, activeIcon: Icons.map, label: 'Map'),
    _NavItem(icon: Icons.history, activeIcon: Icons.history, label: 'History'),
    _NavItem(icon: Icons.shield_outlined, activeIcon: Icons.shield, label: 'Geofence'),
    _NavItem(icon: Icons.people_outline, activeIcon: Icons.people, label: 'Share'),
    _NavItem(icon: Icons.settings_outlined, activeIcon: Icons.settings, label: 'Settings'),
  ];

  // IndexedStack keeps each screen's state alive when switching tabs.
  final List<Widget> _screens = const [
    MapScreen(),
    HistoryScreen(),
    GeofenceScreen(),
    ShareScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _navIndex, children: _screens),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(top: BorderSide(color: kBorder)),
          ),
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(_navItems.length, (i) {
              final item = _navItems[i];
              final selected = i == _navIndex;
              final color = selected ? kAccent : Colors.grey.shade600;
              return InkWell(
                onTap: () => setState(() => _navIndex = i),
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(selected ? item.activeIcon : item.icon, size: 22, color: color),
                      const SizedBox(height: 2),
                      Text(item.label, style: TextStyle(fontSize: 10, color: color)),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
