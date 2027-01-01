import 'package:flutter/material.dart';
import '../nav.dart';
import '../ui.dart';

class _NewsItem {
  const _NewsItem({
    required this.category,
    required this.alertType,
    required this.safety, // GREEN | YELLOW | RED
    required this.verdict, // BUY | WAIT | AVOID
    required this.title,
    required this.source,
    required this.date,
    required this.impact,
  });
  final String category, alertType, safety, verdict, title, source, date, impact;
}

const _sampleNews = <_NewsItem>[
  _NewsItem(
    category: 'Earnings',
    alertType: 'Wait for Results',
    safety: 'YELLOW',
    verdict: 'WAIT',
    title: 'Reliance Industries Q3 results expected within 7 days',
    source: 'Official NSE Filing',
    date: 'Jan 01, 2027',
    impact: 'Possible high volatility around earnings release. Wait for clarity before acting on technical BUY signal.',
  ),
  _NewsItem(
    category: 'Markets',
    alertType: 'Positive News Alert',
    safety: 'GREEN',
    verdict: 'BUY',
    title: 'Sensex ends higher for 3rd day, Nifty closes above 25,450',
    source: 'Business Today',
    date: 'Jan 01, 2027',
    impact: 'Broad market trend remains above key EMAs with healthy domestic inflows.',
  ),
  _NewsItem(
    category: 'RBI',
    alertType: 'Positive News Alert',
    safety: 'GREEN',
    verdict: 'BUY',
    title: 'RBI keeps repo rate unchanged at 5.50%',
    source: 'Economic Times',
    date: 'Dec 31, 2026',
    impact: 'Stable interest rates support banking, auto, and infrastructure sentiment.',
  ),
  _NewsItem(
    category: 'Legal',
    alertType: 'Legal Risk Alert',
    safety: 'RED',
    verdict: 'AVOID',
    title: 'Regulatory review announced for select small-cap lenders',
    source: 'SEBI / Official Release',
    date: 'Dec 30, 2026',
    impact: 'Elevated downside risk. Jan Nivesh pauses BUY signals on affected stocks until resolved.',
  ),
  _NewsItem(
    category: 'IPO',
    alertType: 'Caution – Wait',
    safety: 'YELLOW',
    verdict: 'WAIT',
    title: 'Tata Capital upcoming IPO sees strong institutional interest',
    source: 'Moneycontrol',
    date: 'Dec 29, 2026',
    impact: 'Monitor valuation and listing day stability before taking any view.',
  ),
];

class NewsScreen extends StatefulWidget {
  const NewsScreen({super.key});
  @override
  State<NewsScreen> createState() => _NewsScreenState();
}

class _NewsScreenState extends State<NewsScreen> {
  String category = 'All';

  Color _safetyColor(String s) => switch (s) {
        'GREEN' => green,
        'RED' => red,
        _ => gold,
      };

  @override
  Widget build(BuildContext context) {
    final items = category == 'All' ? _sampleNews : _sampleNews.where((n) => n.category == category).toList();
    final nav = navItems(context);

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: navBg,
        title: const Text('Smart News & Alerts'),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(12),
                    children: [
                      const Text(
                        'JAN NIVESH Smart News Intelligence · Shows Date, Source, Impact & Verdict (sample feed)',
                        style: TextStyle(color: gold, fontSize: 12),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 6,
                        children: [
                          for (final c in const ['All', 'Earnings', 'Markets', 'RBI', 'Legal', 'IPO'])
                            ChoiceChip(
                              label: Text(c),
                              selected: category == c,
                              selectedColor: gold,
                              visualDensity: VisualDensity.compact,
                              labelStyle: TextStyle(color: category == c ? bg : Colors.white, fontWeight: FontWeight.w700, fontSize: 12),
                              onSelected: (_) => setState(() => category = c),
                            ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      for (final n in items) _newsCard(n),
                    ],
                  ),
                ),
                Material(
                  color: navBg,
                  child: SizedBox(
                    height: 62,
                    child: Row(
                      children: [
                        for (var i = 0; i < nav.length; i++)
                          Expanded(
                            child: InkWell(
                              onTap: i == 3 ? null : nav[i].onTap,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(nav[i].icon, size: 24, color: i == 3 ? gold : soft),
                                      const SizedBox(height: 3),
                                      FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: Text(
                                          nav[i].label,
                                          maxLines: 1,
                                          style: TextStyle(
                                            fontSize: 11.5,
                                            fontWeight: i == 3 ? FontWeight.w700 : FontWeight.w500,
                                            color: i == 3 ? gold : soft,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (i == 3)
                                    const Positioned(
                                      bottom: 4,
                                      left: 14,
                                      right: 14,
                                      child: SizedBox(height: 2.5, child: ColoredBox(color: gold)),
                                    ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _newsCard(_NewsItem n) {
    final sc = _safetyColor(n.safety);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: card,
        border: Border.all(color: sc.withValues(alpha: 0.6)),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 6,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(color: sc.withValues(alpha: 0.16), borderRadius: BorderRadius.circular(6)),
                child: Text(n.alertType, style: TextStyle(fontSize: 10.5, color: sc, fontWeight: FontWeight.w800)),
              ),
              Text(
                '${n.date} • ${n.source}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 11, color: soft),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(n.title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          Text('Impact: ${n.impact}', style: const TextStyle(fontSize: 12.5, color: soft, height: 1.35)),
          const SizedBox(height: 8),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 6,
            children: [
              const Text('Jan Nivesh Advice:', style: TextStyle(fontSize: 12, color: soft)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(color: sc, borderRadius: BorderRadius.circular(6)),
                child: Text(n.verdict, style: const TextStyle(fontSize: 11, color: bg, fontWeight: FontWeight.w900)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
