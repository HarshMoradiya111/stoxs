import 'dart:math';
import 'package:flutter/material.dart';
import '../data/fundamentals.dart';
import '../data/screener_api.dart';
import '../data/upstox.dart';
import '../nav.dart';
import '../ui.dart';

class ResearchScreen extends StatefulWidget {
  const ResearchScreen({super.key, this.stock = reliance});
  final Stock stock;
  @override
  State<ResearchScreen> createState() => _ResearchScreenState();
}

class _ResearchScreenState extends State<ResearchScreen> {
  late StockFundamentals f = fundamentalsFor(widget.stock);
  bool sample = true;

  @override
  void initState() {
    super.initState();
    _loadLive();
  }

  Future<void> _loadLive() async {
    try {
      final (data, isSample) = await fetchFundamentals(widget.stock);
      if (!mounted) return;
      setState(() {
        f = data;
        sample = isSample;
      });
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final peers = sampleFundamentals.where((p) => p.sector == f.sector).toList();
    final maxRev = f.history.map((h) => h.revenueCr).reduce(max);
    final maxProfit = f.history.map((h) => h.profitCr.abs()).reduce(max);

    Widget panel(Widget child) => Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: card, border: Border.all(color: line), borderRadius: BorderRadius.circular(14)),
          child: child,
        );

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: navBg,
        title: Text('${f.stock.name} · Research'),
        actions: [
          IconButton(
            tooltip: 'Open Chart',
            icon: const Icon(Icons.candlestick_chart),
            onPressed: () => openStock(context, f.stock),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.all(12),
              children: [
                // Header + Health Score
                panel(Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(f.companyName, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                          const SizedBox(height: 4),
                          Text('${f.sector} • ${f.marketCapLabel}', style: const TextStyle(fontSize: 12.5, color: soft)),
                          const SizedBox(height: 6),
                          Text(
                            sample ? 'Sample fundamentals · Set Screener API in Settings' : 'Live Fundamentals API',
                            style: TextStyle(fontSize: 11, color: sample ? gold : green),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    SizedBox(
                      width: 64,
                      height: 64,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          CircularProgressIndicator(
                            value: f.healthScore / 100,
                            strokeWidth: 6,
                            color: f.healthScore >= 85 ? green : gold,
                            backgroundColor: line,
                          ),
                          Text(
                            '${f.healthScore}%',
                            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w900, color: f.healthScore >= 85 ? green : gold),
                          ),
                        ],
                      ),
                    ),
                  ],
                )),

                // Key Ratios Grid
                panel(Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Key Ratios', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: gold)),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _ratioTile('P/E Ratio', f.pe.toStringAsFixed(1)),
                        _ratioTile('P/B Ratio', f.pb.toStringAsFixed(1)),
                        _ratioTile('ROE', '${f.roe.toStringAsFixed(1)}%', valueColor: f.roe >= 15 ? green : Colors.white),
                        _ratioTile('ROCE', '${f.roce.toStringAsFixed(1)}%', valueColor: f.roce >= 15 ? green : Colors.white),
                        _ratioTile('Debt / Eq', f.debtToEquity.toStringAsFixed(2), valueColor: f.debtToEquity <= 0.5 ? green : gold),
                        _ratioTile('Div Yield', '${f.dividendYield.toStringAsFixed(2)}%'),
                        _ratioTile('EPS', '₹${f.eps.toStringAsFixed(1)}'),
                        _ratioTile('Sales YoY', '+${f.salesGrowthPct.toStringAsFixed(1)}%', valueColor: green),
                        _ratioTile('Profit YoY', '+${f.profitGrowthPct.toStringAsFixed(1)}%', valueColor: green),
                      ],
                    ),
                  ],
                )),

                // Annual Financials Bar Chart
                panel(Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Expanded(child: Text('Financials (₹ Cr)', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: gold))),
                        const CircleAvatar(radius: 4, backgroundColor: Color(0xFF3B9BFF)),
                        const SizedBox(width: 4),
                        const Text('Rev', style: TextStyle(fontSize: 11, color: soft)),
                        const SizedBox(width: 10),
                        const CircleAvatar(radius: 4, backgroundColor: green),
                        const SizedBox(width: 4),
                        const Text('Profit', style: TextStyle(fontSize: 11, color: soft)),
                      ],
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      height: 140,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          for (final h in f.history)
                            Expanded(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Container(
                                        width: 16,
                                        height: max(6, (h.revenueCr / max(1, maxRev)) * 96),
                                        decoration: BoxDecoration(color: const Color(0xFF3B9BFF), borderRadius: BorderRadius.circular(3)),
                                      ),
                                      const SizedBox(width: 4),
                                      Container(
                                        width: 16,
                                        height: max(6, (h.profitCr.abs() / max(1, maxProfit)) * 84),
                                        decoration: BoxDecoration(color: h.profitCr >= 0 ? green : red, borderRadius: BorderRadius.circular(3)),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Text(h.year, style: const TextStyle(fontSize: 11, color: soft)),
                                  Text('EPS ₹${h.eps.toStringAsFixed(0)}', style: const TextStyle(fontSize: 9.5, color: soft)),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                )),

                // Shareholding Pattern
                panel(Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Shareholding Pattern', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: gold)),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: SizedBox(
                        height: 14,
                        child: Row(
                          children: [
                            if (f.promoterHolding > 0)
                              Expanded(flex: (f.promoterHolding * 10).round(), child: const ColoredBox(color: gold)),
                            if (f.fiiHolding > 0)
                              Expanded(flex: (f.fiiHolding * 10).round(), child: const ColoredBox(color: Color(0xFF3B9BFF))),
                            if (f.diiHolding > 0)
                              Expanded(flex: (f.diiHolding * 10).round(), child: const ColoredBox(color: green)),
                            if (f.publicHolding > 0)
                              Expanded(flex: (f.publicHolding * 10).round(), child: const ColoredBox(color: Color(0xFFBA68C8))),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 12,
                      runSpacing: 6,
                      children: [
                        _legendDot('Promoter', f.promoterHolding, gold),
                        _legendDot('FII', f.fiiHolding, const Color(0xFF3B9BFF)),
                        _legendDot('DII', f.diiHolding, green),
                        _legendDot('Public', f.publicHolding, const Color(0xFFBA68C8)),
                      ],
                    ),
                  ],
                )),

                // Peer Comparison
                panel(Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${f.sector} Peers', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: gold)),
                    const SizedBox(height: 8),
                    for (final p in peers)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Material(
                          color: p.stock.key == f.stock.key ? bg : Colors.transparent,
                          borderRadius: BorderRadius.circular(8),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(8),
                            onTap: p.stock.key == f.stock.key
                                ? null
                                : () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => ResearchScreen(stock: p.stock))),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      p.stock.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(fontWeight: FontWeight.w700, color: p.stock.key == f.stock.key ? gold : Colors.white),
                                    ),
                                  ),
                                  Text('P/E ${p.pe.toStringAsFixed(1)}', style: const TextStyle(fontSize: 12, color: soft)),
                                  const SizedBox(width: 10),
                                  Text('ROE ${p.roe.toStringAsFixed(0)}%', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: p.roe >= 15 ? green : soft)),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                )),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _ratioTile(String label, String value, {Color valueColor = Colors.white}) => Container(
        width: 98,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(10), border: Border.all(color: line)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10.5, color: soft)),
            const SizedBox(height: 2),
            Text(value, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: valueColor)),
          ],
        ),
      );

  Widget _legendDot(String label, double pct, Color color) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(radius: 4.5, backgroundColor: color),
          const SizedBox(width: 5),
          Text('$label ${pct.toStringAsFixed(1)}%', style: const TextStyle(fontSize: 11.5, color: soft)),
        ],
      );
}
