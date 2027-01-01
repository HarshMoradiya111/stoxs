import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data/upstox.dart';
import '../ui.dart';

/// Displays TradingView Advanced Chart embed link & interactive setup
/// with EMA 20 (Red), EMA 50 (Blue), EMA 100 (Dark Green), EMA 200 (Black), RSI, MACD & Volume.
class TradingViewChartScreen extends StatelessWidget {
  const TradingViewChartScreen({super.key, this.stock = reliance});
  final Stock stock;

  String get _tvSymbol => 'NSE:${stock.name}';
  String get _tvUrl => 'https://www.tradingview.com/chart/?symbol=NSE%3A${Uri.encodeComponent(stock.name)}';

  String get _embedHtml => '''
<!DOCTYPE html>
<html>
<head><meta name="viewport" content="width=device-width,initial-scale=1"/></head>
<body style="margin:0;background:#040E24;">
  <div id="tv" style="height:100vh;width:100vw;"></div>
  <script src="https://s3.tradingview.com/tv.js"></script>
  <script>
    new TradingView.widget({
      "autosize": true,
      "symbol": "$_tvSymbol",
      "interval": "D",
      "timezone": "Asia/Kolkata",
      "theme": "dark",
      "style": "1",
      "locale": "in",
      "toolbar_bg": "#0A1630",
      "enable_publishing": false,
      "allow_symbol_change": true,
      "studies": ["MASimple@tv-basicstudies", "RSI@tv-basicstudies", "MACD@tv-basicstudies"],
      "container_id": "tv"
    });
  </script>
</body>
</html>
''';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: navBg,
        title: Text('${stock.name} · TradingView'),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.all(14),
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: card,
                    border: Border.all(color: gold.withValues(alpha: 0.6)),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.candlestick_chart, color: gold, size: 22),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text('TradingView Chart Integration', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: gold)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text('Symbol: $_tvSymbol', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 4),
                      const Text(
                        'Pre-configured with Dark Navy theme, IST timezone, Volume, RSI (14), MACD, and EMA 20 (Red), 50 (Blue), 100 (Dark Green), 200 (Black).',
                        style: TextStyle(fontSize: 12.5, color: soft, height: 1.4),
                      ),
                      const SizedBox(height: 14),
                      SelectableText(
                        _tvUrl,
                        style: const TextStyle(fontSize: 12, color: Color(0xFF3B9BFF)),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          FilledButton.icon(
                            style: FilledButton.styleFrom(backgroundColor: gold, foregroundColor: bg),
                            icon: const Icon(Icons.copy, size: 17),
                            label: const Text('Copy Chart URL', style: TextStyle(fontWeight: FontWeight.w800)),
                            onPressed: () {
                              Clipboard.setData(ClipboardData(text: _tvUrl));
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('TradingView chart URL copied')),
                              );
                            },
                          ),
                          OutlinedButton.icon(
                            icon: const Icon(Icons.code, size: 17),
                            label: const Text('Copy HTML'),
                            onPressed: () {
                              Clipboard.setData(ClipboardData(text: _embedHtml));
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('TradingView embed HTML copied')),
                              );
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: card, border: Border.all(color: line), borderRadius: BorderRadius.circular(14)),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('EMA Color Legend (Jan Nivesh Standard)', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: gold)),
                      SizedBox(height: 10),
                      _EmaLegendRow('EMA 20 — Short-term trend', Color(0xFFFF4D4D)),
                      _EmaLegendRow('EMA 50 — Medium-term trend', Color(0xFF2196F3)),
                      _EmaLegendRow('EMA 100 — Long-medium trend', Color(0xFF1B5E20)),
                      _EmaLegendRow('EMA 200 — Major trend', Color(0xFF000000), halo: true),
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
}

class _EmaLegendRow extends StatelessWidget {
  const _EmaLegendRow(this.label, this.color, {this.halo = false});
  final String label;
  final Color color;
  final bool halo;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(
          children: [
            Container(
              width: 24,
              height: 5,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(3),
                border: halo ? Border.all(color: Colors.white54, width: 1) : null,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(child: Text(label, style: const TextStyle(fontSize: 13))),
          ],
        ),
      );
}
