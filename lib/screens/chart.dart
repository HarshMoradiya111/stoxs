import 'package:flutter/material.dart';
import '../nav.dart';
import '../ui.dart';
import 'stock_header.dart';

class ChartScreen extends StatefulWidget {
  const ChartScreen({super.key});
  @override
  State<ChartScreen> createState() => _ChartScreenState();
}

class _ChartScreenState extends State<ChartScreen> {
  final buy = TextEditingController(text: '1492.30');
  final qty = TextEditingController(text: '100');
  final target = TextEditingController(text: '1540');
  final stop = TextEditingController(text: '1450');
  double profit = 0, loss = 0, profitPct = 0, lossPct = 0;

  @override
  void initState() {
    super.initState();
    _calculate();
  }

  @override
  void dispose() {
    for (final c in [buy, qty, target, stop]) {
      c.dispose();
    }
    super.dispose();
  }

  double _num(TextEditingController c) => double.tryParse(c.text.replaceAll(',', '')) ?? 0;

  void _calculate() {
    final b = _num(buy), q = _num(qty), t = _num(target), s = _num(stop);
    profit = (t - b) * q;
    loss = (b - s) * q;
    profitPct = b == 0 ? 0 : (t - b) / b * 100;
    lossPct = b == 0 ? 0 : (s - b) / b * 100;
  }

  Widget _field(double x, double y, TextEditingController c, [double w = 238]) => at(
      x, y, w, 32,
      TextField(
        controller: c,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        textAlign: TextAlign.center,
        textAlignVertical: TextAlignVertical.center,
        style: const TextStyle(fontSize: 20, color: bg, fontWeight: FontWeight.w700),
        decoration: const InputDecoration(filled: true, fillColor: Colors.white, contentPadding: EdgeInsets.zero, isCollapsed: true, border: OutlineInputBorder()),
        expands: true,
        maxLines: null,
      ));

  @override
  Widget build(BuildContext context) {
    const tabs = [
      (Icons.info, 'Overview', 22.0, 204.0),
      (Icons.bar_chart, 'Chart', 239.0, 185.0),
      (Icons.newspaper, 'News', 437.0, 168.0),
      (Icons.pie_chart, 'Analysis', 616.0, 184.0),
      (Icons.storage, 'Financials', 812.0, 201.0),
      (Icons.people, 'Peers', 1026.0, 169.0),
    ];
    const tools = [Icons.add, Icons.show_chart, Icons.notes, Icons.title, Icons.polyline, Icons.timeline, Icons.straighten, Icons.sentiment_satisfied];
    const summary = [('52 Week High', '₹1,620.00'), ('52 Week Low', '₹1,120.00'), ('Market Cap', '₹18.54 L Cr'), ('P/E Ratio', '32.45'), ('Dividend Yield', '0.42%')];

    return ScaledPage(
      width: 600,
      height: 1745,
      selected: 2,
      nav: navItems(context),
      body: phoneLayout([
        ic(28, 62, 42, Icons.arrow_back),
        hit(10, 45, 90, 70, () => Navigator.pop(context)),
        ...brandBar(158),
        ic(1040, 62, 40, Icons.notifications_none),
        badge(1062, 56),
        ic(1102, 60, 42, Icons.star, gold),
        ic(1162, 62, 36, Icons.share),

        box(16, 114, 1186, 126),
        img(54, 130, 92, 92, 'reliance'),
        tx(180, 135, 200, 'Reliance', 36, weight: FontWeight.w800),
        tx(180, 176, 235, 'Industries Limited', 27),
        at(429, 132, 2, 90, const ColoredBox(color: line)),
        tx(468, 131, 260, '₹1,492.30', 46, weight: FontWeight.w800),
        ic(464, 189, 34, Icons.arrow_drop_up, green),
        tx(505, 188, 240, '+41.15 (+2.84%)', 28, color: green, weight: FontWeight.w700),
        at(762, 132, 2, 90, const ColoredBox(color: line)),
        for (final (i, r) in const [('High', '₹1,505.20'), ('Low', '₹1,463.50'), ('Volume', '3.18 Cr')].indexed) ...[
          tx(807, 130 + i * 33, 100, r.$1, 22),
          tx(928, 130 + i * 33, 120, r.$2, 22),
        ],
        box(1084, 132, 102, 45, color: const Color(0xFF0F5A2E), border: const Color(0xFF1F8F4E), radius: 22),
        tx(1096, 140, 55, 'NSE', 22, weight: FontWeight.w800),
        ic(1146, 140, 30, Icons.arrow_drop_down),

        for (final (i, t) in tabs.indexed) ...[
          box(t.$3, 253, t.$4, 56, color: i == 1 ? gold : card, border: i == 1 ? gold : line),
          at(t.$3, 253, t.$4, 56, FittedBox(fit: BoxFit.scaleDown, child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(t.$1, size: 28, color: i == 1 ? bg : Colors.white),
            const SizedBox(width: 12),
            Text(t.$2, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: i == 1 ? bg : Colors.white)),
          ]))),
        ],
        hit(22, 253, 204, 56, () => openOverview(context)),

        box(16, 328, 866, 486),
        box(404, 337, 55, 38, border: gold, radius: 8),
        for (final (x, s) in const [(48.0, '1m'), (118.0, '5m'), (186.0, '15m'), (267.0, '30m'), (349.0, '1h'), (416.0, '1D')])
          tx(x, 342, 50, s, 21, color: s == '1D' ? gold : Colors.white, weight: FontWeight.w700),
        ic(474, 342, 30, Icons.arrow_drop_down),
        ic(544, 340, 32, Icons.candlestick_chart),
        tx(628, 342, 30, 'ƒx', 23),
        tx(670, 342, 100, 'Indicators', 21),
        ic(797, 341, 29, Icons.edit),
        ic(849, 340, 32, Icons.fullscreen),
        at(18, 384, 862, 2, const ColoredBox(color: line)),
        for (final (i, t) in tools.indexed) ic(34, 410 + i * 49, 32, t, i == 0 ? const Color(0xFF42A5F5) : soft),
        at(88, 390, 792, 420, CustomPaint(painter: CandlePainter())),

        box(898, 328, 304, 486),
        ic(916, 342, 32, Icons.lightbulb, gold),
        tx(956, 345, 230, 'Trading Suggestion', 22, weight: FontWeight.w700),
        box(906, 388, 283, 64, color: const Color(0xFF0F5A2E), border: green, radius: 14),
        tx(906, 396, 283, 'BUY ↗', 36, weight: FontWeight.w900, align: TextAlign.center),
        tx(912, 471, 200, 'Entry Price', 22),
        tx(912, 504, 272, '₹1,480 – ₹1,492', 23, weight: FontWeight.w800, align: TextAlign.right),
        for (final (i, r) in const [('Target 1', '₹1,540', '(+3.3%)', green), ('Target 2', '₹1,580', '(+6.0%)', green), ('Stop Loss', '₹1,450', '(-2.8%)', red)].indexed) ...[
          at(912, 542 + i * 62, 276, 2, const ColoredBox(color: line)),
          tx(912, 549 + i * 62, 200, r.$1, 22),
          tx(995, 574 + i * 62, 90, r.$2, 23, color: r.$4, weight: FontWeight.w800),
          tx(1095, 574 + i * 62, 90, r.$3, 22, color: r.$4, align: TextAlign.right),
        ],
        box(898, 741, 304, 73),
        tx(916, 749, 250, 'If Price Falls Below', 21),
        tx(940, 778, 80, '₹1,450', 22, color: red, weight: FontWeight.w800),
        tx(1038, 778, 140, '→  Exit / Sell', 21),

        box(16, 827, 544, 248),
        ic(36, 838, 32, Icons.calculate, gold),
        tx(91, 839, 320, 'Your Investment Calculator', 23, weight: FontWeight.w700),
        tx(37, 884, 200, 'Buy Price (₹)', 19),
        tx(331, 884, 200, 'Target Price (₹)', 19),
        _field(37, 912, buy),
        _field(332, 912, target, 207),
        tx(37, 948, 200, 'Quantity', 19),
        tx(331, 948, 200, 'Stop Loss (₹)', 19),
        _field(37, 975, qty),
        _field(332, 975, stop, 207),
        box(37, 1020, 507, 43, color: gold, border: gold, radius: 14, onTap: () {
          FocusScope.of(context).unfocus();
          setState(_calculate);
        }),
        at(37, 1020, 507, 43, const IgnorePointer(child: Center(child: Text('Calculate', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: bg))))),

        box(573, 833, 309, 119, color: const Color(0xFF0E4A28), border: green),
        tx(611, 844, 220, 'Potential Profit', 21, weight: FontWeight.w700),
        ic(597, 878, 52, Icons.arrow_drop_up, green),
        tx(664, 876, 200, '₹${profit.toStringAsFixed(0)}', 36, weight: FontWeight.w900),
        tx(664, 920, 130, '(${profitPct.toStringAsFixed(2)}%)', 20, align: TextAlign.center),
        box(573, 961, 309, 111, color: const Color(0xFF4A1220), border: red),
        tx(611, 969, 220, 'Potential Loss', 21, weight: FontWeight.w700),
        ic(597, 998, 52, Icons.arrow_drop_down, red),
        tx(664, 998, 200, '₹${loss.toStringAsFixed(0)}', 36, weight: FontWeight.w900),
        tx(664, 1042, 130, '(${lossPct.toStringAsFixed(2)}%)', 20, align: TextAlign.center),

        box(898, 827, 304, 248),
        ic(918, 838, 34, Icons.bar_chart_rounded, gold),
        tx(977, 840, 200, 'Stock Summary', 23, weight: FontWeight.w700),
        for (final (i, r) in summary.indexed) ...[
          tx(918, 884 + i * 36, 160, r.$1, 20),
          tx(1086, 884 + i * 36, 108, r.$2, 20),
        ],

        box(16, 1087, 1186, 83),
        at(778, 1089, 2, 79, const ColoredBox(color: line)),
        ic(40, 1102, 50, Icons.trending_up, gold),
        tx(110, 1098, 300, 'Technical Outlook', 22, weight: FontWeight.w700),
        tx(110, 1129, 75, 'Trend:', 21),
        tx(174, 1129, 80, 'Bullish', 21, color: green),
        tx(264, 1129, 500, '|  Support: ₹1,470   |   Resistance: ₹1,520', 21),
        ic(799, 1096, 36, Icons.star, gold),
        tx(849, 1094, 200, 'Key Insight', 21, color: gold, weight: FontWeight.w700),
        tx(849, 1119, 345, 'Stock is in uptrend. Buy on dips', 19),
        tx(849, 1142, 345, 'with strict stop loss.', 19),
      ]),
    );
  }
}

/// Sample candle chart; swap the data for a live feed later.
class CandlePainter extends CustomPainter {
  static const closes = <double>[
    1356, 1362, 1372, 1376, 1392, 1402, 1395, 1384, 1376, 1362, 1340, 1350, 1364, 1372, 1386, 1383, 1400, 1407, 1422,
    1412, 1406, 1395, 1400, 1409, 1394, 1402, 1412, 1420, 1428, 1420, 1444, 1452, 1464, 1458, 1478, 1474, 1466, 1472,
    1462, 1446, 1454, 1462, 1468, 1484, 1488, 1506, 1496, 1490, 1520, 1508, 1488, 1492.3,
  ];

  @override
  void paint(Canvas c, Size s) {
    const plotW = 694.0;
    double y(double price) => 30 + (1520 - price) * (260 / 160);
    final grid = Paint()
      ..color = const Color(0x33809ACB)
      ..strokeWidth = 1;
    void label(String t, double x, double top, [Color color = Colors.white]) {
      TextPainter(text: TextSpan(text: t, style: TextStyle(fontSize: 18, color: color)), textDirection: TextDirection.ltr)
        ..layout()
        ..paint(c, Offset(x, top));
    }

    for (var p = 1360; p <= 1520; p += 40) {
      c.drawLine(Offset(0, y(p.toDouble())), Offset(plotW, y(p.toDouble())), grid);
      label('${p ~/ 1000},${(p % 1000).toString().padLeft(3, '0')}', 712, y(p.toDouble()) - 11);
    }

    final step = 680 / closes.length;
    var ema20 = 1346.0, ema50 = 1338.0, prev = 1348.0;
    final p20 = Path(), p50 = Path();
    for (var i = 0; i < closes.length; i++) {
      final x = step * i + step / 2, close = closes[i];
      final color = close >= prev ? const Color(0xFF1FC86B) : const Color(0xFFFF4D4D);
      final paint = Paint()
        ..color = color
        ..strokeWidth = 2;
      final high = (close > prev ? close : prev) + 9, low = (close < prev ? close : prev) - 9;
      c.drawLine(Offset(x, y(high)), Offset(x, y(low)), paint);
      c.drawRect(Rect.fromPoints(Offset(x - 4, y(prev)), Offset(x + 4, y(close) + 1)), paint);
      final volume = 16.0 + (i * 17 % 29);
      c.drawRect(Rect.fromLTWH(x - 5, 386 - volume, 10, volume), Paint()..color = color.withOpacity(.6));
      ema20 += (close - ema20) * 2 / 21;
      ema50 += (close - ema50) * 2 / 51;
      if (i == 0) {
        p20.moveTo(x, y(ema20));
        p50.moveTo(x, y(ema50));
      } else {
        p20.lineTo(x, y(ema20));
        p50.lineTo(x, y(ema50));
      }
      prev = close;
    }
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;
    c.drawPath(p20, stroke..color = const Color(0xFF3B9BFF));
    c.drawPath(p50, stroke..color = const Color(0xFFFF9800));

    for (var x = 0.0; x < plotW; x += 10) {
      c.drawLine(Offset(x, y(1492.3)), Offset(x + 5, y(1492.3)), Paint()..color = green);
    }
    c.drawRect(Rect.fromLTWH(plotW, y(1492.3) - 15, 98, 30), Paint()..color = const Color(0xFF14A85A));
    label('1,492.30', 708, y(1492.3) - 11);

    c.drawCircle(const Offset(22, 18), 8, Paint()..color = const Color(0xFF3B9BFF));
    label('EMA 20', 36, 7);
    c.drawCircle(const Offset(128, 18), 8, Paint()..color = const Color(0xFFFF9800));
    label('EMA 50', 142, 7);
    c.drawLine(Offset(0, s.height - 34), Offset(s.width, s.height - 34), grid);
    for (final (i, d) in ['Nov 25', 'Dec 02', 'Dec 09', 'Dec 16', 'Dec 23', 'Dec 29'].indexed) {
      label(d, 95 + i * 126.0 - (i == 5 ? 20 : 0), s.height - 26);
    }
  }

  @override
  bool shouldRepaint(CandlePainter old) => false;
}

/// Rearranges the wide design's blocks into one tall phone column.
List<Widget> phoneLayout(List<Widget> all) {
  final items = all
      .cast<Positioned>()
      .where((p) => p.width != 1186 && !(p.width == 2 && p.height! > 70))
      .toList();

  Widget part(Rect from, double x, double y, double w) => at(
      x, y, w, from.height * w / from.width,
      FittedBox(
        fit: BoxFit.fill,
        child: SizedBox(
          width: from.width,
          height: from.height,
          child: Stack(children: [
            for (final p in items)
              if (from.contains(Offset(p.left! + p.width! / 2, p.top! + p.height! / 2)))
                Positioned(left: p.left! - from.left, top: p.top! - from.top, width: p.width, height: p.height, child: p.child),
          ]),
        ),
      ));

  return [
    part(const Rect.fromLTWH(0, 0, 620, 112), 0, 0, 460), // back and brand
    part(const Rect.fromLTWH(1015, 0, 203, 112), 462, 6, 138), // top icons
    box(6, 88, 588, 228),
    part(const Rect.fromLTWH(16, 114, 746, 126), 6, 92, 588), // name and price
    part(const Rect.fromLTWH(775, 114, 427, 126), 86, 188, 427), // high, low
    part(const Rect.fromLTWH(16, 253, 592, 56), 6, 328, 588), // tabs row 1
    part(const Rect.fromLTWH(610, 253, 592, 56), 6, 390, 588), // tabs row 2
    part(const Rect.fromLTWH(16, 328, 866, 486), 6, 458, 588), // chart
    part(const Rect.fromLTWH(898, 328, 304, 486), 6, 800, 290), // suggestion
    part(const Rect.fromLTWH(898, 827, 304, 248), 304, 800, 290), // summary
    part(const Rect.fromLTWH(573, 833, 309, 119), 304, 1045, 290), // profit
    part(const Rect.fromLTWH(573, 961, 309, 111), 304, 1165, 290), // loss
    part(const Rect.fromLTWH(16, 827, 544, 248), 6, 1280, 588), // calculator
    box(6, 1560, 588, 70),
    part(const Rect.fromLTWH(16, 1087, 760, 83), 6, 1563, 588), // outlook
    box(6, 1642, 588, 90),
    part(const Rect.fromLTWH(785, 1087, 417, 83), 90, 1645, 417), // key insight
  ];
}
