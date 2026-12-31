import 'dart:math';
import 'package:flutter/material.dart';
import '../data/fundamentals.dart';
import '../data/indicators.dart';
import '../data/screener_api.dart';
import '../data/upstox.dart';
import '../data/watchlist.dart';
import '../nav.dart';
import '../ui.dart';

class _ScreenedRow {
  const _ScreenedRow({
    required this.fund,
    required this.price,
    required this.dayPct,
    required this.rsi14,
    required this.emaStackedUp,
    required this.goldenCross,
    required this.near52High,
    required this.near52Low,
  });
  final StockFundamentals fund;
  final double price;
  final double dayPct;
  final double? rsi14;
  final bool emaStackedUp;
  final bool goldenCross;
  final bool near52High;
  final bool near52Low;
}

class ScreenerScreen extends StatefulWidget {
  const ScreenerScreen({super.key});
  @override
  State<ScreenerScreen> createState() => _ScreenerScreenState();
}

class _ScreenerScreenState extends State<ScreenerScreen> {
  String tab = 'Technical'; // Technical | Fundamental
  String preset = 'All';
  List<_ScreenedRow> rows = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _compute();
  }

  Future<void> _compute() async {
    final useLiveApi = await hasScreenerConfig();
    final out = <_ScreenedRow>[];
    for (final base in sampleFundamentals) {
      StockFundamentals f = base;
      if (useLiveApi) {
        try {
          f = (await fetchFundamentals(base.stock)).$1;
        } catch (_) {}
      }
      final candles = sampleCandlesFor(f.stock);
      final closes = [for (final c in candles) c.close];
      final price = closes.last;
      final prev = closes.length > 1 ? closes[closes.length - 2] : price;
      final dayPct = prev == 0 ? 0.0 : (price - prev) / prev * 100;

      final e20 = calcEma(closes, 20).last;
      final e50 = calcEma(closes, 50).last;
      final e200 = calcEma(closes, 200).last;
      final rsi = calcRsi(closes).last;

      final yr = candles.skip(max(0, candles.length - 252)).toList();
      final high52 = yr.map((c) => c.high).reduce(max);
      final low52 = yr.map((c) => c.low).reduce(min);

      out.add(_ScreenedRow(
        fund: f,
        price: price,
        dayPct: dayPct,
        rsi14: rsi,
        emaStackedUp: e20 != null && e50 != null && e200 != null && price > e20 && e20 > e50 && e50 > e200,
        goldenCross: e50 != null && e200 != null && e50 > e200,
        near52High: price >= high52 * 0.92,
        near52Low: price <= low52 * 1.12,
      ));
    }
    if (!mounted) return;
    setState(() {
      rows = out;
      loading = false;
    });
  }

  List<_ScreenedRow> _filtered() {
    return rows.where((r) {
      if (preset == 'All') return true;
      if (tab == 'Technical') {
        return switch (preset) {
          'Uptrend EMA' => r.emaStackedUp,
          'Golden Cross' => r.goldenCross,
          'Near 52W High' => r.near52High,
          'Near 52W Low' => r.near52Low,
          'RSI < 40' => r.rsi14 != null && r.rsi14! < 40,
          'RSI > 60' => r.rsi14 != null && r.rsi14! > 60,
          _ => true,
        };
      }
      return switch (preset) {
        'Low Debt + ROE' => r.fund.debtToEquity <= 0.5 && r.fund.roe >= 15,
        'Value (Low P/E)' => r.fund.pe <= 22,
        'High Dividend' => r.fund.dividendYield >= 1.5,
        'High Growth' => r.fund.profitGrowthPct >= 14,
        _ => true,
      };
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final presets = tab == 'Technical'
        ? const ['All', 'Uptrend EMA', 'Golden Cross', 'Near 52W High', 'Near 52W Low', 'RSI < 40', 'RSI > 60']
        : const ['All', 'Low Debt + ROE', 'Value (Low P/E)', 'High Dividend', 'High Growth'];
    final filtered = _filtered();

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(backgroundColor: navBg, title: const Text('Stock Screener')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: loading
                ? const Center(child: CircularProgressIndicator())
                : ListView(
                    padding: const EdgeInsets.all(12),
                    children: [
                      const Text(
                        'Filter stocks by chart signals or company fundamentals (sample catalog ready for live API)',
                        style: TextStyle(fontSize: 12, color: gold),
                      ),
                      const SizedBox(height: 10),
                      SegmentedButton<String>(
                        segments: const [
                          ButtonSegment(value: 'Technical', icon: Icon(Icons.show_chart, size: 17), label: Text('Technical')),
                          ButtonSegment(value: 'Fundamental', icon: Icon(Icons.analytics_outlined, size: 17), label: Text('Fundamental')),
                        ],
                        selected: {tab},
                        onSelectionChanged: (s) => setState(() {
                          tab = s.first;
                          preset = 'All';
                        }),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          for (final p in presets)
                            ChoiceChip(
                              label: Text(p, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: preset == p ? bg : Colors.white)),
                              selected: preset == p,
                              selectedColor: gold,
                              visualDensity: VisualDensity.compact,
                              onSelected: (_) => setState(() => preset = p),
                            ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text('${filtered.length} matching stocks', style: const TextStyle(fontSize: 12.5, color: soft, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 8),
                      for (final r in filtered) _resultCard(r),
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  Widget _resultCard(_ScreenedRow r) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Material(
          color: card,
          shape: RoundedRectangleBorder(side: const BorderSide(color: line), borderRadius: BorderRadius.circular(14)),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () => openStock(context, r.fund.stock),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(r.fund.stock.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800)),
                      ),
                      Text('₹${r.price.toStringAsFixed(2)}', style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700)),
                      const SizedBox(width: 8),
                      Text(
                        '${r.dayPct >= 0 ? '+' : ''}${r.dayPct.toStringAsFixed(2)}%',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: r.dayPct >= 0 ? green : red),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text('${r.fund.sector} • ${r.fund.marketCapLabel}', style: const TextStyle(fontSize: 11.5, color: soft)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      if (tab == 'Technical') ...[
                        _tag('RSI ${r.rsi14?.toStringAsFixed(1) ?? '—'}', r.rsi14 != null && r.rsi14! > 70 ? red : (r.rsi14 != null && r.rsi14! < 30 ? green : soft)),
                        _tag(r.goldenCross ? 'Golden Cross' : 'Death Cross', r.goldenCross ? green : red),
                        if (r.emaStackedUp) _tag('EMA Stacked', green),
                        if (r.near52High) _tag('Near 52W High', gold),
                        if (r.near52Low) _tag('Near 52W Low', red),
                      ] else ...[
                        _tag('P/E ${r.fund.pe.toStringAsFixed(1)}', soft),
                        _tag('ROE ${r.fund.roe.toStringAsFixed(1)}%', r.fund.roe >= 15 ? green : soft),
                        _tag('D/E ${r.fund.debtToEquity.toStringAsFixed(2)}', r.fund.debtToEquity <= 0.5 ? green : gold),
                        _tag('Div ${r.fund.dividendYield.toStringAsFixed(2)}%', gold),
                        _tag('Health ${r.fund.healthScore}%', r.fund.healthScore >= 85 ? green : gold),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      );

  Widget _tag(String label, Color color) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: color.withValues(alpha: 0.55)),
        ),
        child: Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: color)),
      );
}
