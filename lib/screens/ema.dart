import 'dart:math';
import 'package:flutter/material.dart';
import '../ui.dart';

const lengths = [20, 50, 100, 200];
const emaColors = [Color(0xFF3B9BFF), Color(0xFFFF9800), Color(0xFFBA68C8), Color(0xFFFF5252)];

/// EMA per candle; null until there are [n] candles. Starts from the simple average.
List<double?> ema(List<double> closes, int n) {
  final out = List<double?>.filled(closes.length, null);
  if (closes.length < n) return out;
  var value = closes.take(n).reduce((a, b) => a + b) / n;
  out[n - 1] = value;
  for (var i = n; i < closes.length; i++) {
    value += (closes[i] - value) * 2 / (n + 1);
    out[i] = value;
  }
  return out;
}

/// SAMPLE data only (not real Reliance prices): 1500 trading days.
List<double> sampleDaily() {
  final r = Random(7);
  var price = 100.0;
  final list = List.generate(1500, (_) => price *= 1 + 0.0006 + (r.nextDouble() - 0.5) * 0.025);
  final scale = 1492.30 / list.last;
  return [for (final p in list) p * scale];
}

/// Keeps the last value of each calendar week (Monday to Sunday).
List<T> weekEnds<T>(List<T> v, List<DateTime> d) {
  int week(DateTime x) => (DateTime.utc(x.year, x.month, x.day).millisecondsSinceEpoch ~/ 86400000 + 3) ~/ 7;
  return [for (var i = 0; i < v.length; i++) if (i == v.length - 1 || week(d[i]) != week(d[i + 1])) v[i]];
}

class EmaScreen extends StatefulWidget {
  const EmaScreen({super.key, required this.dates, required this.daily, required this.name, required this.sample, this.actions = const []});
  final List<DateTime> dates;
  final List<double> daily;
  final String name;
  final bool sample;
  final List<Widget> actions;
  @override
  State<EmaScreen> createState() => _EmaScreenState();
}

class _EmaScreenState extends State<EmaScreen> {
  List<double> get daily => widget.daily;
  bool weekly = true;
  final shown = {...lengths};

  @override
  Widget build(BuildContext context) {
    final closes = weekly ? weekEnds(daily, widget.dates) : daily;
    final lines = {for (final n in lengths) n: weekly ? weekEnds(ema(daily, n), widget.dates) : ema(daily, n)};
    final price = closes.last;
    final last = {for (final n in lengths) n: lines[n]!.last};
    final ready = last.values.every((v) => v != null);

    var verdict = 'Not enough history';
    var color = soft;
    var above = 0;
    if (ready) {
      final v = [for (final n in lengths) last[n]!];
      above = v.where((e) => price > e).length;
      final up = v[0] > v[1] && v[1] > v[2] && v[2] > v[3];
      final down = v[0] < v[1] && v[1] < v[2] && v[2] < v[3];
      if (above == 4 && up) {
        verdict = 'Strong uptrend';
        color = green;
      } else if (above == 0 && down) {
        verdict = 'Strong downtrend';
        color = red;
      } else {
        verdict = 'Mixed trend';
        color = gold;
      }
    }
    const unit = 'day';

    Widget panel(Widget child) => Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: card, border: Border.all(color: line), borderRadius: BorderRadius.circular(14)),
          child: child,
        );

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(backgroundColor: navBg, title: Text(widget.name), actions: widget.actions),
      body: SafeArea(
        child: ListView(padding: const EdgeInsets.all(12), children: [
          Text(widget.sample ? 'Sample data. Add your API token in Settings.' : 'Upstox data up to ${widget.dates.last.toString().substring(0, 10)}', style: const TextStyle(color: gold)),
          const SizedBox(height: 8),
          SegmentedButton<bool>(
            segments: const [ButtonSegment(value: true, label: Text('Weekly')), ButtonSegment(value: false, label: Text('Daily'))],
            selected: {weekly},
            onSelectionChanged: (s) => setState(() => weekly = s.first),
          ),
          const SizedBox(height: 8),
          Wrap(spacing: 8, children: [
            for (var i = 0; i < lengths.length; i++)
              FilterChip(
                label: Text('EMA ${lengths[i]}', style: TextStyle(color: emaColors[i])),
                selected: shown.contains(lengths[i]),
                onSelected: (on) => setState(() => on ? shown.add(lengths[i]) : shown.remove(lengths[i])),
              ),
          ]),
          const SizedBox(height: 8),
          panel(SizedBox(height: 260, width: double.infinity, child: CustomPaint(painter: EmaPainter(closes, lines, {...shown})))),
          panel(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(verdict, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: color)),
            const SizedBox(height: 4),
            Text('Close ₹${price.toStringAsFixed(2)} is above $above of 4 EMAs (${weekly ? 'weekly' : 'daily'} chart).'),
            if (ready) Text('EMA 50 is ${last[50]! > last[200]! ? 'above' : 'below'} EMA 200.'),
          ])),
          for (var i = 0; i < lengths.length; i++)
            if (shown.contains(lengths[i])) panel(_row(lengths[i], emaColors[i], last[lengths[i]], price, unit)),
        ]),
      ),
    );
  }

  Widget _row(int n, Color color, double? value, double price, String unit) {
    if (value == null) return Text('EMA $n: needs $n ${unit}s of data', style: TextStyle(color: color));
    final diff = (price - value) / value * 100;
    final up = diff >= 0;
    return Row(children: [
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('EMA $n ($n ${unit}s)', style: TextStyle(color: color, fontWeight: FontWeight.bold)),
          Text('₹${value.toStringAsFixed(2)}', style: const TextStyle(fontSize: 18)),
        ]),
      ),
      Text('Price ${diff.abs().toStringAsFixed(1)}% ${up ? 'above' : 'below'}', style: TextStyle(color: up ? green : red)),
    ]);
  }
}

/// Draws the last 100 closes and the selected EMA lines.
class EmaPainter extends CustomPainter {
  EmaPainter(this.closes, this.lines, this.shown);
  final List<double> closes;
  final Map<int, List<double?>> lines;
  final Set<int> shown;

  @override
  void paint(Canvas canvas, Size size) {
    final start = max(0, closes.length - 100);
    final series = <(List<double?>, Color)>[
      (closes, Colors.white),
      for (var i = 0; i < lengths.length; i++)
        if (shown.contains(lengths[i])) (lines[lengths[i]]!, emaColors[i]),
    ];
    final all = [for (final s in series) ...s.$1.skip(start).whereType<double>()];
    final low = all.reduce(min), high = all.reduce(max);

    for (final (values, color) in series) {
      final path = Path();
      var started = false;
      for (var i = start; i < values.length; i++) {
        final v = values[i];
        if (v == null) continue;
        final x = size.width * (i - start) / (values.length - start - 1);
        final y = size.height - (v - low) / (high - low) * size.height;
        started ? path.lineTo(x, y) : path.moveTo(x, y);
        started = true;
      }
      canvas.drawPath(
          path,
          Paint()
            ..color = color
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2);
    }
  }

  @override
  bool shouldRepaint(EmaPainter old) => true;
}
