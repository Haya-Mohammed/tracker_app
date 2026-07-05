import 'package:flutter/material.dart';

import '../widgets/common.dart';

class ShareScreen extends StatefulWidget {
  const ShareScreen({super.key});

  @override
  State<ShareScreen> createState() => _ShareScreenState();
}

class _Member {
  final String name;
  final String status;
  final Color statusColor;
  final String initials;
  bool sharing;
  _Member({
    required this.name,
    required this.status,
    required this.statusColor,
    required this.initials,
    this.sharing = true,
  });
}

class _ShareScreenState extends State<ShareScreen> {
  bool _liveShareEnabled = true;

  final List<_Member> _members = [
    _Member(name: 'You', status: 'Sharing live', statusColor: kSuccess, initials: 'Y'),
    _Member(name: 'Sara', status: 'Last seen 4 min ago', statusColor: Colors.grey, initials: 'S'),
    _Member(name: 'Jordan', status: 'Sharing live', statusColor: kSuccess, initials: 'J'),
    _Member(name: 'Mom', status: 'Invite pending', statusColor: kWarning, initials: 'M'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F6F4),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const ScreenHeader(title: 'Sharing', subtitle: 'Family & team mode'),
            Expanded(
              child: ListView(
                physics: const BouncingScrollPhysics(),
                children: [
                  SectionCard(
                    child: Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: kAccent.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.share_location_outlined,
                            size: 18,
                            color: kAccent,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Live location sharing',
                                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                              ),
                              Text(
                                _liveShareEnabled ? 'Visible to your circle' : 'Currently off',
                                style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                              ),
                            ],
                          ),
                        ),
                        Switch(
                          value: _liveShareEnabled,
                          activeColor: kAccent,
                          onChanged: (v) => setState(() => _liveShareEnabled = v),
                        ),
                      ],
                    ),
                  ),
                  SectionCard(
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Secure tracking link',
                                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Expires in 24 hours · view-only',
                                style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                              ),
                            ],
                          ),
                        ),
                        OutlinedButton.icon(
                          onPressed: () {},
                          icon: const Icon(Icons.link, size: 16),
                          label: const Text('Generate', style: TextStyle(fontSize: 12)),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: kAccent,
                            side: const BorderSide(color: kAccent),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 12, 18, 4),
                    child: Row(
                      children: [
                        const Text(
                          'Your circle',
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                        ),
                        const Spacer(),
                        TextButton.icon(
                          onPressed: () {},
                          icon: const Icon(Icons.person_add_alt, size: 16),
                          label: const Text('Invite', style: TextStyle(fontSize: 12)),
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
                  SectionCard(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Column(
                      children: [
                        for (final m in _members)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 16,
                                  backgroundColor: kAccent.withOpacity(0.15),
                                  child: Text(
                                    m.initials,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: kAccent,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        m.name,
                                        style: const TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      Row(
                                        children: [
                                          Icon(Icons.circle, size: 6, color: m.statusColor),
                                          const SizedBox(width: 4),
                                          Text(
                                            m.status,
                                            style: TextStyle(
                                              fontSize: 11,
                                              color: Colors.grey.shade600,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                Switch(
                                  value: m.sharing,
                                  activeColor: kAccent,
                                  onChanged: (v) => setState(() => m.sharing = v),
                                ),
                              ],
                            ),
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
