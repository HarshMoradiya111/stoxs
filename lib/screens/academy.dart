import 'package:flutter/material.dart';
import '../ui.dart';

class _AcademyLevel {
  const _AcademyLevel({
    required this.level,
    required this.title,
    required this.subtitleHindi,
    required this.icon,
    required this.color,
    required this.topics,
  });
  final String level, title, subtitleHindi;
  final IconData icon;
  final Color color;
  final List<String> topics;
}

const _levels = <_AcademyLevel>[
  _AcademyLevel(
    level: 'Level 1',
    title: 'Basic Knowledge',
    subtitleHindi: 'शेयर क्या है, NSE, BSE, IPO, Demat Account और निवेश की बुनियादी जानकारी।',
    icon: Icons.school_outlined,
    color: green,
    topics: [
      'Share / Equity ownership basics',
      'NSE & BSE stock exchanges',
      'What is an IPO & how listing works',
      'Demat & Trading account basics',
      'Market Cap (Large, Mid, Small cap)',
    ],
  ),
  _AcademyLevel(
    level: 'Level 2',
    title: 'Fundamental Analysis',
    subtitleHindi: 'कंपनी का मुनाफा, कर्ज, बैलेंस शीट, कैश फ्लो और वैल्यूएशन।',
    icon: Icons.analytics_outlined,
    color: Color(0xFF3B9BFF),
    topics: [
      'Market Cap ≥ ₹5,000 Cr filter',
      'P/E Ratio vs Sector P/E',
      'ROE & ROCE ≥ 15% quality check',
      'Debt/Equity & Operating Cash Flow',
      'Promoter Pledge & 5-year Profit consistency',
    ],
  ),
  _AcademyLevel(
    level: 'Level 3',
    title: 'Technical Analysis',
    subtitleHindi: 'कैंडलस्टिक, सपोर्ट, रेजिस्टेंस, ट्रेंड और वॉल्यूम।',
    icon: Icons.candlestick_chart,
    color: gold,
    topics: [
      'EMA 20 (Red), 50 (Blue), 100 (Dark Green), 200 (Black)',
      'RSI (14): > 50 positive, > 60 strong momentum',
      'MACD bullish crossover & histogram',
      'ADX (14) trend strength & 20-day Volume check',
      'Patterns: Bullish Engulfing, Hammer, Morning Star',
    ],
  ),
  _AcademyLevel(
    level: 'Level 4',
    title: 'Risk Management',
    subtitleHindi: 'स्टॉप लॉस, पोजीशन साइज, Diversification और नुकसान को समझना।',
    icon: Icons.shield_outlined,
    color: Color(0xFFFF7043),
    topics: [
      'Stop Loss & Trailing Stop Loss discipline',
      'Position Sizing based on total capital & risk %',
      'Sector & Portfolio concentration check',
      'Risk : Reward ratio (minimum 1:1.5 or 1:2)',
      'Capital Protection during results / negative news',
    ],
  ),
  _AcademyLevel(
    level: 'Level 5',
    title: 'Practical Learning',
    subtitleHindi: 'पुराने चार्ट का अध्ययन, पेपर ट्रेडिंग और अपने निर्णयों की समीक्षा।',
    icon: Icons.auto_graph,
    color: Color(0xFFBA68C8),
    topics: [
      'Backtest past charts before trusting any signal',
      'Multi-timeframe check: Monthly EMA 50 → Weekly 100/200 → Daily 20',
      'Use Jan Nivesh Watchlist & Track-Only Portfolio to practice',
      'Wait for actual candle close above EMA (never wick only)',
    ],
  ),
];

class AcademyScreen extends StatelessWidget {
  const AcademyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(backgroundColor: navBg, title: const Text('Jan Nivesh Academy')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.all(12),
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: card,
                    border: Border.all(color: gold.withValues(alpha: 0.5)),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Column(
                    children: [
                      Text('JAN NIVESH', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: green)),
                      SizedBox(height: 2),
                      Text('INVESTMENT LEARNING ACADEMY', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800)),
                      SizedBox(height: 4),
                      Text('Learn • Understand • Practice', style: TextStyle(fontSize: 12, color: gold)),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                for (final lv in _levels)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Material(
                      color: card,
                      shape: RoundedRectangleBorder(side: const BorderSide(color: line), borderRadius: BorderRadius.circular(14)),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () => showModalBottomSheet(
                          context: context,
                          backgroundColor: card,
                          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(18))),
                          builder: (_) => Padding(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('${lv.level} – ${lv.title}', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: lv.color)),
                                const SizedBox(height: 6),
                                Text(lv.subtitleHindi, style: const TextStyle(fontSize: 13, color: soft)),
                                const Divider(color: line, height: 20),
                                for (final t in lv.topics)
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 6),
                                    child: Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Icon(Icons.check_circle, size: 16, color: lv.color),
                                        const SizedBox(width: 8),
                                        Expanded(child: Text(t, style: const TextStyle(fontSize: 13))),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 24,
                                backgroundColor: lv.color.withValues(alpha: 0.16),
                                child: Icon(lv.icon, color: lv.color),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('${lv.level} – ${lv.title}', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
                                    const SizedBox(height: 4),
                                    Text(lv.subtitleHindi, style: const TextStyle(fontSize: 12, color: soft, height: 1.3)),
                                  ],
                                ),
                              ),
                              const Icon(Icons.chevron_right, color: gold),
                            ],
                          ),
                        ),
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
