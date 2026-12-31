import 'package:flutter/material.dart';
import '../nav.dart';
import '../ui.dart';

class _NewsItem {
  const _NewsItem({
    required this.category,
    required this.title,
    required this.source,
    required this.time,
    required this.summary,
  });
  final String category, title, source, time, summary;
}

const _sampleNews = <_NewsItem>[
  _NewsItem(
    category: 'Markets',
    title: 'Sensex ends higher for 3rd day, Nifty closes above 25,450',
    source: 'Business Today',
    time: '1 hour ago',
    summary: 'Benchmark indices extended gains led by IT, Banking, and Oil & Gas heavyweights amid steady domestic inflows.',
  ),
  _NewsItem(
    category: 'RBI',
    title: 'RBI keeps repo rate unchanged at 5.50%',
    source: 'Economic Times',
    time: '2 hours ago',
    summary: 'The Monetary Policy Committee maintained a neutral stance while highlighting resilient domestic growth.',
  ),
  _NewsItem(
    category: 'Earnings',
    title: 'Reliance Industries posts strong Q2 revenue growth',
    source: 'Mint',
    time: '4 hours ago',
    summary: 'Digital services and retail segments contributed to healthy operating margins during the quarter.',
  ),
  _NewsItem(
    category: 'IPO',
    title: 'Tata Capital upcoming IPO sees strong institutional interest',
    source: 'Moneycontrol',
    time: '5 hours ago',
    summary: 'Market participants are closely watching subscription demand across QIB, NII, and retail categories.',
  ),
  _NewsItem(
    category: 'Markets',
    title: 'IT stocks rally on positive global demand commentary',
    source: 'CNBC-TV18',
    time: '6 hours ago',
    summary: 'TCS, Infosys, and Wipro advanced as deal pipelines remained healthy for large enterprise clients.',
  ),
];

class NewsScreen extends StatefulWidget {
  const NewsScreen({super.key});
  @override
  State<NewsScreen> createState() => _NewsScreenState();
}

class _NewsScreenState extends State<NewsScreen> {
  String category = 'All';

  @override
  Widget build(BuildContext context) {
    final items = category == 'All' ? _sampleNews : _sampleNews.where((n) => n.category == category).toList();
    final nav = navItems(context);

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: navBg,
        title: const Text('Market News'),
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
                        'Sample market news · Connect a live news feed later',
                        style: TextStyle(color: gold, fontSize: 12.5),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        children: [
                          for (final c in const ['All', 'Markets', 'RBI', 'Earnings', 'IPO'])
                            ChoiceChip(
                              label: Text(c),
                              selected: category == c,
                              selectedColor: gold,
                              labelStyle: TextStyle(color: category == c ? bg : Colors.white, fontWeight: FontWeight.w700),
                              onSelected: (_) => setState(() => category = c),
                            ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      for (final n in items)
                        Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: card,
                            border: Border.all(color: line),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: gold.withValues(alpha: 0.16),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(n.category, style: const TextStyle(fontSize: 11, color: gold, fontWeight: FontWeight.w700)),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      '${n.time} • ${n.source}',
                                      textAlign: TextAlign.right,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(fontSize: 11.5, color: soft),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(n.title, style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700)),
                              const SizedBox(height: 6),
                              Text(n.summary, style: const TextStyle(fontSize: 13, color: soft, height: 1.35)),
                            ],
                          ),
                        ),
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
}
