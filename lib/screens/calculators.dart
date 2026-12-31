import 'dart:math';
import 'package:flutter/material.dart';
import '../ui.dart';

class CalculatorsScreen extends StatefulWidget {
  const CalculatorsScreen({super.key});
  @override
  State<CalculatorsScreen> createState() => _CalculatorsScreenState();
}

class _CalculatorsScreenState extends State<CalculatorsScreen> {
  String mode = 'SIP'; // SIP | Lumpsum | CAGR

  // SIP
  double sipMonthly = 5000;
  double sipRate = 12;
  double sipYears = 10;

  // Lumpsum
  double lumpAmount = 100000;
  double lumpRate = 12;
  double lumpYears = 10;

  // CAGR
  double cagrStart = 100000;
  double cagrEnd = 250000;
  double cagrYears = 5;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(backgroundColor: navBg, title: const Text('Calculators')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.all(12),
              children: [
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'SIP', label: Text('SIP')),
                    ButtonSegment(value: 'Lumpsum', label: Text('Lumpsum')),
                    ButtonSegment(value: 'CAGR', label: Text('CAGR')),
                  ],
                  selected: {mode},
                  onSelectionChanged: (s) => setState(() => mode = s.first),
                ),
                const SizedBox(height: 12),
                if (mode == 'SIP') _sipView(),
                if (mode == 'Lumpsum') _lumpsumView(),
                if (mode == 'CAGR') _cagrView(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _card(List<Widget> children) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: card, border: Border.all(color: line), borderRadius: BorderRadius.circular(14)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
      );

  Widget _sliderRow(String label, String valueLabel, double value, double minV, double maxV, int divisions, ValueChanged<double> onChanged) =>
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(label, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600))),
              Text(valueLabel, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: gold)),
            ],
          ),
          Slider(
            value: value,
            min: minV,
            max: maxV,
            divisions: divisions,
            activeColor: gold,
            inactiveColor: line,
            onChanged: onChanged,
          ),
        ],
      );

  Widget _resultBar(double invested, double total) {
    final gain = max(0.0, total - invested);
    final invFlex = total <= 0 ? 1 : (invested / total * 1000).round().clamp(1, 1000);
    final gainFlex = total <= 0 ? 1 : (gain / total * 1000).round().clamp(1, 1000);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: SizedBox(
            height: 12,
            child: Row(
              children: [
                Expanded(flex: invFlex, child: const ColoredBox(color: Color(0xFF3B9BFF))),
                Expanded(flex: gainFlex, child: const ColoredBox(color: green)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            _stat('Invested', '₹${invested.toStringAsFixed(0)}', const Color(0xFF3B9BFF)),
            _stat('Est. Returns', '₹${gain.toStringAsFixed(0)}', green),
            _stat('Total Value', '₹${total.toStringAsFixed(0)}', gold),
          ],
        ),
      ],
    );
  }

  Widget _stat(String label, String value, Color color) => Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(fontSize: 11, color: soft)),
            const SizedBox(height: 2),
            Text(value, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: color)),
          ],
        ),
      );

  Widget _sipView() {
    final months = (sipYears * 12).round();
    final r = sipRate / 12 / 100;
    final invested = sipMonthly * months;
    final fv = r == 0 ? invested : sipMonthly * ((pow(1 + r, months) - 1) / r) * (1 + r);

    return _card([
      const Text('SIP Returns Estimator', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: gold)),
      const SizedBox(height: 12),
      _sliderRow('Monthly Investment', '₹${sipMonthly.toStringAsFixed(0)}', sipMonthly, 500, 100000, 199, (v) => setState(() => sipMonthly = v)),
      _sliderRow('Expected Return (p.a.)', '${sipRate.toStringAsFixed(1)}%', sipRate, 1, 30, 58, (v) => setState(() => sipRate = v)),
      _sliderRow('Time Period', '${sipYears.toStringAsFixed(0)} yrs', sipYears, 1, 35, 34, (v) => setState(() => sipYears = v)),
      _resultBar(invested, fv),
    ]);
  }

  Widget _lumpsumView() {
    final fv = lumpAmount * pow(1 + lumpRate / 100, lumpYears);
    return _card([
      const Text('Lumpsum Returns Estimator', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: gold)),
      const SizedBox(height: 12),
      _sliderRow('Total Investment', '₹${lumpAmount.toStringAsFixed(0)}', lumpAmount, 5000, 2000000, 199, (v) => setState(() => lumpAmount = v)),
      _sliderRow('Expected Return (p.a.)', '${lumpRate.toStringAsFixed(1)}%', lumpRate, 1, 30, 58, (v) => setState(() => lumpRate = v)),
      _sliderRow('Time Period', '${lumpYears.toStringAsFixed(0)} yrs', lumpYears, 1, 35, 34, (v) => setState(() => lumpYears = v)),
      _resultBar(lumpAmount, fv),
    ]);
  }

  Widget _cagrView() {
    final cagr = (cagrStart > 0 && cagrEnd > 0 && cagrYears > 0)
        ? (pow(cagrEnd / cagrStart, 1 / cagrYears) - 1) * 100
        : 0.0;
    final absPct = cagrStart > 0 ? (cagrEnd - cagrStart) / cagrStart * 100 : 0.0;

    return _card([
      const Text('CAGR Calculator', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: gold)),
      const SizedBox(height: 12),
      _sliderRow('Initial Value', '₹${cagrStart.toStringAsFixed(0)}', cagrStart, 5000, 1000000, 199, (v) => setState(() => cagrStart = v)),
      _sliderRow('Final Value', '₹${cagrEnd.toStringAsFixed(0)}', cagrEnd, 5000, 3000000, 199, (v) => setState(() => cagrEnd = v)),
      _sliderRow('Duration', '${cagrYears.toStringAsFixed(0)} yrs', cagrYears, 1, 30, 29, (v) => setState(() => cagrYears = v)),
      const SizedBox(height: 10),
      Row(
        children: [
          _stat('CAGR (Annual)', '${cagr.toStringAsFixed(2)}%', cagr >= 0 ? green : red),
          _stat('Absolute Return', '${absPct >= 0 ? '+' : ''}${absPct.toStringAsFixed(1)}%', absPct >= 0 ? green : red),
        ],
      ),
    ]);
  }
}
