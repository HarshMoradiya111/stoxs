import 'package:flutter/material.dart';
import '../ui.dart';

class _IpoEntry {
  const _IpoEntry({
    required this.name,
    required this.status,
    required this.dates,
    required this.priceBand,
    required this.lotSize,
    required this.issueSize,
    required this.subscription,
    required this.category,
  });
  final String name, status, dates, priceBand, lotSize, issueSize, subscription, category;
}

const _sampleIpos = <_IpoEntry>[
  _IpoEntry(
    name: 'Tata Capital Ltd',
    status: 'Upcoming',
    dates: 'Dec 29 – 31, 2026',
    priceBand: '₹310 – ₹326',
    lotSize: '46 shares',
    issueSize: '₹15,000 Cr',
    subscription: 'Opens soon',
    category: 'Mainboard',
  ),
  _IpoEntry(
    name: 'NSDL Infrastructure Ltd',
    status: 'Open',
    dates: 'Dec 28 – 30, 2026',
    priceBand: '₹760 – ₹800',
    lotSize: '18 shares',
    issueSize: '₹4,200 Cr',
    subscription: '4.62x subscribed',
    category: 'Mainboard',
  ),
  _IpoEntry(
    name: 'SolarGrid Renewables',
    status: 'Open',
    dates: 'Dec 29 – 31, 2026',
    priceBand: '₹142 – ₹150',
    lotSize: '100 shares',
    issueSize: '₹620 Cr',
    subscription: '2.18x subscribed',
    category: 'Mainboard',
  ),
  _IpoEntry(
    name: 'Bharat EV Mobility',
    status: 'Listed',
    dates: 'Listed Dec 18, 2026',
    priceBand: '₹240 (Listed ₹296)',
    lotSize: '60 shares',
    issueSize: '₹1,850 Cr',
    subscription: '+23.3% listing gain',
    category: 'Mainboard',
  ),
  _IpoEntry(
    name: 'Apex Precision Tech',
    status: 'Listed',
    dates: 'Listed Dec 12, 2026',
    priceBand: '₹118 (Listed ₹134)',
    lotSize: '120 shares',
    issueSize: '₹94 Cr',
    subscription: '+13.6% listing gain',
    category: 'SME',
  ),
];

class IpoScreen extends StatefulWidget {
  const IpoScreen({super.key});
  @override
  State<IpoScreen> createState() => _IpoScreenState();
}

class _IpoScreenState extends State<IpoScreen> {
  String tab = 'All';

  @override
  Widget build(BuildContext context) {
    final items = tab == 'All' ? _sampleIpos : _sampleIpos.where((i) => i.status == tab).toList();

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(backgroundColor: navBg, title: const Text('IPO Tracker (View-Only)')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.all(12),
              children: [
                const Text('Sample IPO tracker · No UPI / applying inside app', style: TextStyle(fontSize: 12, color: gold)),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final t in const ['All', 'Open', 'Upcoming', 'Listed'])
                      ChoiceChip(
                        label: Text(t),
                        selected: tab == t,
                        selectedColor: gold,
                        labelStyle: TextStyle(color: tab == t ? bg : Colors.white, fontWeight: FontWeight.w700),
                        onSelected: (_) => setState(() => tab = t),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                for (final ipo in items)
                  Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(color: card, border: Border.all(color: line), borderRadius: BorderRadius.circular(14)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(child: Text(ipo.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800))),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: _badgeColor(ipo.status).withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(color: _badgeColor(ipo.status).withValues(alpha: 0.55)),
                              ),
                              child: Text(ipo.status, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: _badgeColor(ipo.status))),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text('${ipo.category} • ${ipo.dates}', style: const TextStyle(fontSize: 12, color: soft)),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            _cell('Price Band', ipo.priceBand),
                            _cell('Lot Size', ipo.lotSize),
                            _cell('Issue Size', ipo.issueSize),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(ipo.subscription, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: ipo.status == 'Listed' ? green : gold)),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Color _badgeColor(String status) => switch (status) {
        'Open' => green,
        'Upcoming' => gold,
        _ => const Color(0xFF3B9BFF),
      };

  Widget _cell(String label, String value) => Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(fontSize: 10.5, color: soft)),
            Text(value, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
          ],
        ),
      );
}
