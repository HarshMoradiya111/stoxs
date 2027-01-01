import 'dart:math';
import 'package:flutter/material.dart';
import '../data/fundamentals.dart';
import '../data/indicators.dart';
import '../data/signal_engine.dart';
import '../data/upstox.dart';
import '../ui.dart';

const lengths = [20, 50, 100, 200];
const emaColors = [Color(0xFFFF4D4D), Color(0xFF2196F3), Color(0xFF1B5E20), Color(0xFF000000)];
const sma20Color = Color(0xFF26C6DA);
const sma50Color = Color(0xFFFFEE58);
const bbColor = Color(0xFF78909C);
const vwapColor = Color(0xFFE040FB);

/// EMA per candle; null until there are [n] candles. Starts from the simple average.
List<double?> ema(List<double> closes, int n) => calcEma(closes, n);

/// SAMPLE data only (not real Reliance prices): 1500 trading days.
List<double> sampleDaily() {
  final r = Random(7);
  var price = 100.0;
  final list = List.generate(1500, (_) => price *= 1 + 0.0006 + (r.nextDouble() - 0.5) * 0.025);
  final scale = 1492.30 / list.last;
  return [for (final p in list) p * scale];
}

int _weekId(DateTime x) => (DateTime.utc(x.year, x.month, x.day).millisecondsSinceEpoch ~/ 86400000 + 3) ~/ 7;
int _monthId(DateTime x) => x.year * 12 + x.month;

/// Keeps the last value of each calendar week (Monday to Sunday).
List<T> weekEnds<T>(List<T> v, List<DateTime> d) =>
    [for (var i = 0; i < v.length; i++) if (i == v.length - 1 || _weekId(d[i]) != _weekId(d[i + 1])) v[i]];

/// Keeps the last value of each calendar month.
List<T> monthEnds<T>(List<T> v, List<DateTime> d) =>
    [for (var i = 0; i < v.length; i++) if (i == v.length - 1 || _monthId(d[i]) != _monthId(d[i + 1])) v[i]];

List<Candle> _aggregateCandles(List<Candle> daily, int Function(DateTime) bucket) {
  if (daily.isEmpty) return [];
  final out = <Candle>[];
  var o = daily.first.open;
  var h = daily.first.high;
  var l = daily.first.low;
  var v = daily.first.volume;
  for (var i = 0; i < daily.length; i++) {
    final c = daily[i];
    if (c.high > h) h = c.high;
    if (c.low < l) l = c.low;
    if (i > 0) v += c.volume;
    final end = i == daily.length - 1 || bucket(c.date) != bucket(daily[i + 1].date);
    if (end) {
      out.add(Candle(date: c.date, open: o, high: h, low: l, close: c.close, volume: v));
      if (i + 1 < daily.length) {
        final next = daily[i + 1];
        o = next.open;
        h = next.high;
        l = next.low;
        v = next.volume;
      }
    }
  }
  return out;
}

/// Aggregates daily OHLCV candles into weekly OHLCV candles.
List<Candle> weekCandles(List<Candle> daily) => _aggregateCandles(daily, _weekId);

/// Aggregates daily OHLCV candles into monthly OHLCV candles.
List<Candle> monthCandles(List<Candle> daily) => _aggregateCandles(daily, _monthId);

enum _Interval { daily, weekly, monthly }

class EmaScreen extends StatefulWidget {
  const EmaScreen({
    super.key,
    required this.dates,
    required this.daily,
    required this.name,
    required this.sample,
    this.stock,
    this.candles,
    this.actions = const [],
    this.initialWeekly = true,
    this.initialCandle = true,
  });
  final List<DateTime> dates;
  final List<double> daily;
  final Stock? stock;
  final List<Candle>? candles;
  final String name;
  final bool sample;
  final List<Widget> actions;
  final bool initialWeekly;
  final bool initialCandle;
  @override
  State<EmaScreen> createState() => _EmaScreenState();
}

class _EmaScreenState extends State<EmaScreen> {
  List<double> get daily => widget.daily;
  late _Interval interval = widget.initialWeekly ? _Interval.weekly : _Interval.daily;
  late bool candleMode = widget.initialCandle;
  String range = '1Y';
  final shownEmas = {...lengths};
  bool showSma20 = false;
  bool showSma50 = false;
  bool showBollinger = false;
  bool showVwap = false;
  bool showSupertrend = false;
  bool showPivots = false;
  bool showVolume = true;
  bool showRsi = true;
  bool showMacd = false;
  bool showCalc = false;
  double zoomFactor = 1.0; // >1 zooms in, <1 zooms out

  int? selectedIndex; // crosshair candle index in chartCandles

  late final TextEditingController buyCtrl;
  late final TextEditingController qtyCtrl;
  late final TextEditingController targetCtrl;
  late final TextEditingController stopCtrl;

  @override
  void initState() {
    super.initState();
    final ltp = widget.daily.isNotEmpty ? widget.daily.last : 1000.0;
    buyCtrl = TextEditingController(text: ltp.toStringAsFixed(2));
    qtyCtrl = TextEditingController(text: '100');
    targetCtrl = TextEditingController(text: (ltp * 1.05).toStringAsFixed(2));
    stopCtrl = TextEditingController(text: (ltp * 0.97).toStringAsFixed(2));
  }

  @override
  void dispose() {
    buyCtrl.dispose();
    qtyCtrl.dispose();
    targetCtrl.dispose();
    stopCtrl.dispose();
    super.dispose();
  }

  List<Candle> _resolvedDailyCandles() {
    if (widget.candles != null && widget.candles!.length == widget.daily.length) {
      return widget.candles!;
    }
    final out = <Candle>[];
    for (var i = 0; i < daily.length; i++) {
      final c = daily[i];
      final o = i == 0 ? c : daily[i - 1];
      out.add(Candle(
        date: widget.dates[i],
        open: o,
        high: max(o, c) * 1.005,
        low: min(o, c) * 0.995,
        close: c,
        volume: 0,
      ));
    }
    return out;
  }

  int _windowCount(int total) {
    final desired = switch (range) {
      '1M' => switch (interval) {
          _Interval.daily => 22,
          _Interval.weekly => 8,
          _Interval.monthly => 6,
        },
      '3M' => switch (interval) {
          _Interval.daily => 65,
          _Interval.weekly => 14,
          _Interval.monthly => 10,
        },
      '6M' => switch (interval) {
          _Interval.daily => 130,
          _Interval.weekly => 26,
          _Interval.monthly => 12,
        },
      '1Y' => switch (interval) {
          _Interval.daily => 250,
          _Interval.weekly => 52,
          _Interval.monthly => 18,
        },
      '2Y' => switch (interval) {
          _Interval.daily => 500,
          _Interval.weekly => 104,
          _Interval.monthly => 24,
        },
      _ => total,
    };
    final zoomed = (desired / zoomFactor).round();
    return min(total, max(12, zoomed));
  }

  void _openIndicatorsSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: card,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(18))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) {
          void toggle(VoidCallback fn) {
            fn();
            setSheet(() {});
            setState(() {});
          }

          Widget check(String title, String subtitle, Color dot, bool val, ValueChanged<bool> onChanged) => SwitchListTile(
                dense: true,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                secondary: CircleAvatar(radius: 6, backgroundColor: dot),
                title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                subtitle: Text(subtitle, style: const TextStyle(color: soft, fontSize: 11.5)),
                value: val,
                activeThumbColor: gold,
                onChanged: (v) => toggle(() => onChanged(v)),
              );

          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    child: Text('Indicators & Overlays', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: gold)),
                  ),
                  const Divider(color: line),
                  for (var i = 0; i < lengths.length; i++)
                    check(
                      'EMA ${lengths[i]}',
                      'Exponential Moving Average (${lengths[i]} days)',
                      emaColors[i],
                      shownEmas.contains(lengths[i]),
                      (on) => on ? shownEmas.add(lengths[i]) : shownEmas.remove(lengths[i]),
                    ),
                  check('SMA 20', 'Simple Moving Average (20)', sma20Color, showSma20, (v) => showSma20 = v),
                  check('SMA 50', 'Simple Moving Average (50)', sma50Color, showSma50, (v) => showSma50 = v),
                  check('Bollinger Bands (20, 2)', 'Volatility envelope bands', bbColor, showBollinger, (v) => showBollinger = v),
                  check('VWAP', 'Volume-weighted average price', vwapColor, showVwap, (v) => showVwap = v),
                  check('Supertrend (10, 3)', 'Trend-following trailing stop line', green, showSupertrend, (v) => showSupertrend = v),
                  check('Pivot Points', 'Classic P / R1 / R2 / S1 / S2 levels', gold, showPivots, (v) => showPivots = v),
                  const Divider(color: line),
                  check('Volume Bars', 'Histogram along bottom of chart', green, showVolume, (v) => showVolume = v),
                  check('RSI (14)', 'Relative Strength Index sub-panel', gold, showRsi, (v) => showRsi = v),
                  check('MACD (12, 26, 9)', 'Momentum oscillator sub-panel', const Color(0xFF42A5F5), showMacd, (v) => showMacd = v),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dailyOhlc = _resolvedDailyCandles();
    final chartCandles = switch (interval) {
      _Interval.daily => dailyOhlc,
      _Interval.weekly => weekCandles(dailyOhlc),
      _Interval.monthly => monthCandles(dailyOhlc),
    };
    final closes = [for (final c in chartCandles) c.close];

    // Calculate EMAs on daily candles (industry standard), then project to weekly/monthly endpoints.
    final emaLines = {
      for (final n in lengths)
        n: switch (interval) {
          _Interval.daily => calcEma(daily, n),
          _Interval.weekly => weekEnds(calcEma(daily, n), widget.dates),
          _Interval.monthly => monthEnds(calcEma(daily, n), widget.dates),
        },
    };
    final sma20Line = calcSma(closes, 20);
    final sma50Line = calcSma(closes, 50);
    final bb = calcBollinger(closes);
    final vwapLine = calcVwap(chartCandles);
    final supertrend = calcSupertrend(chartCandles);
    final pivots = chartCandles.length > 1 ? calcPivots(chartCandles[chartCandles.length - 2]) : null;
    final rsiLine = calcRsi(closes);
    final macd = calcMacd(closes);

    final latest = chartCandles.last;
    final prevCloseLatest = chartCandles.length > 1 ? chartCandles[chartCandles.length - 2].close : latest.open;
    final dayDiff = latest.close - prevCloseLatest;
    final dayPct = prevCloseLatest == 0 ? 0.0 : dayDiff / prevCloseLatest * 100;
    final isUp = dayDiff >= 0;

    // 52-Week high/low from last ~252 daily candles
    final yearSlice = dailyOhlc.skip(max(0, dailyOhlc.length - 252)).toList();
    final high52 = yearSlice.map((c) => c.high).reduce(max);
    final low52 = yearSlice.map((c) => c.low).reduce(min);
    final pos52 = (high52 - low52) < 0.001 ? 0.5 : ((latest.close - low52) / (high52 - low52)).clamp(0.0, 1.0);

    // Support / Resistance (last 20 candles)
    final srSlice = chartCandles.skip(max(0, chartCandles.length - 20)).toList();
    final support = srSlice.map((c) => c.low).reduce(min);
    final resistance = srSlice.map((c) => c.high).reduce(max);

    // Active crosshair candle or latest candle
    final inspectIdx = (selectedIndex != null && selectedIndex! >= 0 && selectedIndex! < chartCandles.length)
        ? selectedIndex!
        : chartCandles.length - 1;
    final activeCandle = chartCandles[inspectIdx];
    final activePrev = inspectIdx > 0 ? chartCandles[inspectIdx - 1].close : activeCandle.open;

    // EMA trend verdict
    final lastEmas = {for (final n in lengths) n: emaLines[n]!.last};
    final ready = lastEmas.values.every((v) => v != null);
    var verdict = 'Not enough history';
    var verdictColor = soft;
    var aboveCount = 0;
    if (ready) {
      final v = [for (final n in lengths) lastEmas[n]!];
      aboveCount = v.where((e) => latest.close > e).length;
      final up = v[0] > v[1] && v[1] > v[2] && v[2] > v[3];
      final down = v[0] < v[1] && v[1] < v[2] && v[2] < v[3];
      if (aboveCount == 4 && up) {
        verdict = 'Strong uptrend';
        verdictColor = green;
      } else if (aboveCount == 0 && down) {
        verdict = 'Strong downtrend';
        verdictColor = red;
      } else {
        verdict = 'Mixed trend';
        verdictColor = gold;
      }
    }

    final rsiLast = rsiLine.last;
    final rsiLabel = rsiLast == null
        ? '—'
        : rsiLast >= 70
            ? 'Overbought'
            : rsiLast <= 30
                ? 'Oversold'
                : 'Neutral';
    final macdLast = macd.macd.last;
    final sigLast = macd.signal.last;
    final macdBull = macdLast != null && sigLast != null && macdLast >= sigLast;

    final count = _windowCount(chartCandles.length);
    final startIdx = max(0, chartCandles.length - count);

    final activeIndicatorCount = shownEmas.length +
        (showSma20 ? 1 : 0) +
        (showSma50 ? 1 : 0) +
        (showBollinger ? 1 : 0) +
        (showVwap ? 1 : 0) +
        (showSupertrend ? 1 : 0) +
        (showPivots ? 1 : 0) +
        (showRsi ? 1 : 0) +
        (showMacd ? 1 : 0);

    Widget panel(Widget child) => Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: card, border: Border.all(color: line), borderRadius: BorderRadius.circular(14)),
          child: child,
        );

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(backgroundColor: navBg, title: Text(widget.name), actions: widget.actions),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 580),
            child: ListView(
              padding: const EdgeInsets.all(12),
              children: [
                // Live / Sample banner + LTP Header
                panel(Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                          decoration: BoxDecoration(
                            color: (widget.sample ? gold : green).withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            widget.sample ? 'SAMPLE DATA' : 'UPSTOX LIVE',
                            style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: widget.sample ? gold : green),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'As of ${widget.dates.last.toString().substring(0, 10)}',
                            textAlign: TextAlign.right,
                            style: const TextStyle(fontSize: 11.5, color: soft),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 10,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text('₹${latest.close.toStringAsFixed(2)}', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900)),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: (isUp ? green : red).withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '${isUp ? '+' : ''}₹${dayDiff.toStringAsFixed(2)} (${isUp ? '+' : ''}${dayPct.toStringAsFixed(2)}%)',
                            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: isUp ? green : red),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    // 52-Week High/Low Bar
                    Row(
                      children: [
                        Text('52W L ₹${low52.toStringAsFixed(0)}', style: const TextStyle(fontSize: 11, color: soft)),
                        const Spacer(),
                        Text('52W H ₹${high52.toStringAsFixed(0)}', style: const TextStyle(fontSize: 11, color: soft)),
                      ],
                    ),
                    const SizedBox(height: 4),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: Stack(
                        children: [
                          Container(height: 6, color: line),
                          FractionallySizedBox(
                            widthFactor: pos52,
                            child: Container(height: 6, color: isUp ? green : red),
                          ),
                        ],
                      ),
                    ),
                  ],
                )),

                // Dynamic OHLCV Readout Strip (updates on chart scrub!)
                panel(Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          selectedIndex != null
                              ? 'Candle: ${activeCandle.date.toString().substring(0, 10)}'
                              : 'Latest OHLCV (${activeCandle.date.toString().substring(0, 10)})',
                          style: const TextStyle(fontSize: 11.5, color: gold, fontWeight: FontWeight.w700),
                        ),
                        const Spacer(),
                        if (selectedIndex != null)
                          GestureDetector(
                            onTap: () => setState(() => selectedIndex = null),
                            child: const Text('Clear ×', style: TextStyle(fontSize: 11.5, color: soft)),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        _ohlcCell('Open', activeCandle.open),
                        _ohlcCell('High', activeCandle.high, color: green),
                        _ohlcCell('Low', activeCandle.low, color: red),
                        _ohlcCell('Close', activeCandle.close, color: activeCandle.close >= activePrev ? green : red),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        _textCell('Prev Close', '₹${activePrev.toStringAsFixed(2)}'),
                        _textCell('Volume', formatVolume(activeCandle.volume)),
                        _textCell('Support', '₹${support.toStringAsFixed(0)}'),
                        _textCell('Resist.', '₹${resistance.toStringAsFixed(0)}'),
                      ],
                    ),
                  ],
                )),

                // Controls row: Interval, Chart type, Indicators button
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    SegmentedButton<_Interval>(
                      segments: const [
                        ButtonSegment(value: _Interval.daily, label: Text('1D')),
                        ButtonSegment(value: _Interval.weekly, label: Text('1W')),
                        ButtonSegment(value: _Interval.monthly, label: Text('1M')),
                      ],
                      selected: {interval},
                      onSelectionChanged: (s) => setState(() {
                        interval = s.first;
                        selectedIndex = null;
                      }),
                    ),
                    SegmentedButton<bool>(
                      segments: const [
                        ButtonSegment(value: true, icon: Icon(Icons.candlestick_chart, size: 17)),
                        ButtonSegment(value: false, icon: Icon(Icons.show_chart, size: 17)),
                      ],
                      selected: {candleMode},
                      onSelectionChanged: (s) => setState(() => candleMode = s.first),
                    ),
                    FilledButton.tonalIcon(
                      onPressed: _openIndicatorsSheet,
                      icon: const Icon(Icons.tune, size: 16),
                      label: Text('Indicators ($activeIndicatorCount)', style: const TextStyle(fontSize: 12.5)),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                // Range selector
                Wrap(spacing: 6, runSpacing: 4, children: [
                  for (final r in const ['1M', '3M', '6M', '1Y', '2Y', 'All'])
                    ChoiceChip(
                      label: Text(r),
                      selected: range == r,
                      selectedColor: gold,
                      labelStyle: TextStyle(color: range == r ? bg : Colors.white, fontWeight: FontWeight.w700, fontSize: 11.5),
                      visualDensity: VisualDensity.compact,
                      onSelected: (_) => setState(() {
                        range = r;
                        selectedIndex = null;
                      }),
                    ),
                ]),
                const SizedBox(height: 8),

                // Main Interactive Chart with Crosshair
                panel(Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Drag chart to inspect O/H/L/C',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 10.5, color: soft),
                          ),
                        ),
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                          tooltip: 'Zoom out',
                          icon: const Icon(Icons.zoom_out, size: 18, color: soft),
                          onPressed: () => setState(() => zoomFactor = max(0.25, zoomFactor * 0.7)),
                        ),
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                          tooltip: 'Zoom in',
                          icon: const Icon(Icons.zoom_in, size: 18, color: soft),
                          onPressed: () => setState(() => zoomFactor = min(6.0, zoomFactor * 1.4)),
                        ),
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                          tooltip: 'Full screen chart',
                          icon: const Icon(Icons.fullscreen, size: 20, color: gold),
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => _FullScreenChartPage(
                                title: widget.name,
                                candles: chartCandles,
                                initialStartIdx: startIdx,
                                candleMode: candleMode,
                                showVolume: showVolume,
                                emaLines: emaLines,
                                shownEmas: {...shownEmas},
                                sma20: showSma20 ? sma20Line : null,
                                sma50: showSma50 ? sma50Line : null,
                                bollinger: showBollinger ? bb : null,
                                vwap: showVwap ? vwapLine : null,
                                supertrend: showSupertrend ? supertrend : null,
                                pivots: showPivots ? pivots : null,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        void handleTouch(Offset pos) {
                          const axisW = 58.0;
                          final plotW = max(10.0, constraints.maxWidth - axisW);
                          final frac = (pos.dx / plotW).clamp(0.0, 1.0);
                          final localCount = chartCandles.length - startIdx;
                          final idx = startIdx + (frac * (localCount - 1)).round();
                          setState(() => selectedIndex = idx.clamp(startIdx, chartCandles.length - 1));
                        }

                        return GestureDetector(
                          onTapDown: (d) => handleTouch(d.localPosition),
                          onHorizontalDragStart: (d) => handleTouch(d.localPosition),
                          onHorizontalDragUpdate: (d) => handleTouch(d.localPosition),
                          onDoubleTap: () => setState(() {
                            selectedIndex = null;
                            zoomFactor = 1.0;
                          }),
                          child: SizedBox(
                            height: 290,
                            width: double.infinity,
                            child: CustomPaint(
                              painter: _MainChartPainter(
                                candles: chartCandles,
                                startIdx: startIdx,
                                candleMode: candleMode,
                                showVolume: showVolume,
                                emaLines: emaLines,
                                shownEmas: {...shownEmas},
                                sma20: showSma20 ? sma20Line : null,
                                sma50: showSma50 ? sma50Line : null,
                                bollinger: showBollinger ? bb : null,
                                vwap: showVwap ? vwapLine : null,
                                supertrend: showSupertrend ? supertrend : null,
                                pivots: showPivots ? pivots : null,
                                crosshairIndex: selectedIndex,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                    // RSI Sub-Panel
                    if (showRsi) ...[
                      const Divider(color: line, height: 18),
                      Row(
                        children: [
                          const Text('RSI (14)', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: gold)),
                          const SizedBox(width: 8),
                          Text(
                            rsiLine[inspectIdx] != null ? rsiLine[inspectIdx]!.toStringAsFixed(1) : '—',
                            style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800),
                          ),
                          const Spacer(),
                          Text(rsiLabel, style: const TextStyle(fontSize: 11, color: soft)),
                        ],
                      ),
                      const SizedBox(height: 4),
                      SizedBox(
                        height: 70,
                        width: double.infinity,
                        child: CustomPaint(
                          painter: _RsiPainter(values: rsiLine, startIdx: startIdx, crosshairIndex: selectedIndex),
                        ),
                      ),
                    ],
                    // MACD Sub-Panel
                    if (showMacd) ...[
                      const Divider(color: line, height: 18),
                      Row(
                        children: [
                          const Text('MACD (12,26,9)', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFF42A5F5))),
                          const Spacer(),
                          Text(
                            macdLast == null ? '—' : (macdBull ? 'Bullish' : 'Bearish'),
                            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: macdBull ? green : red),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      SizedBox(
                        height: 76,
                        width: double.infinity,
                        child: CustomPaint(
                          painter: _MacdPainter(macd: macd, startIdx: startIdx, crosshairIndex: selectedIndex),
                        ),
                      ),
                    ],
                  ],
                )),

                // Signal Summary Card
                panel(Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(verdict, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: verdictColor)),
                        const Spacer(),
                        if (ready)
                          Text(
                            '50 vs 200: ${lastEmas[50]! > lastEmas[200]! ? 'Golden' : 'Death'}',
                            style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: lastEmas[50]! > lastEmas[200]! ? green : red),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Close ₹${latest.close.toStringAsFixed(2)} is above $aboveCount of 4 daily EMAs.',
                      style: const TextStyle(color: soft, fontSize: 12.5),
                    ),
                  ],
                )),

                // JAN NIVESH 100-Point Buying Signal, Swing Targets & Risk Score
                panel(_buildSignalSystem(dailyOhlc)),

                // Expandable Profit / Loss & Risk:Reward Calculator
                panel(Column(
                  children: [
                    InkWell(
                      onTap: () => setState(() => showCalc = !showCalc),
                      child: Row(
                        children: [
                          const Icon(Icons.calculate_outlined, color: gold, size: 20),
                          const SizedBox(width: 8),
                          const Expanded(child: Text('Profit / Risk Calculator', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15))),
                          Icon(showCalc ? Icons.expand_less : Icons.expand_more, color: soft),
                        ],
                      ),
                    ),
                    if (showCalc) _buildCalculator(),
                  ],
                )),

                // Active Technicals Table
                panel(Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Technical Indicators', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: gold)),
                    const SizedBox(height: 8),
                    for (var i = 0; i < lengths.length; i++)
                      if (shownEmas.contains(lengths[i]))
                        _techRow('EMA ${lengths[i]}', emaColors[i], lastEmas[lengths[i]], latest.close),
                    if (showSma20) _techRow('SMA 20', sma20Color, sma20Line.last, latest.close),
                    if (showSma50) _techRow('SMA 50', sma50Color, sma50Line.last, latest.close),
                    if (showBollinger) _techRow('BB Upper (20,2)', bbColor, bb.upper.last, latest.close),
                    if (showBollinger) _techRow('BB Lower (20,2)', bbColor, bb.lower.last, latest.close),
                    if (showVwap) _techRow('VWAP', vwapColor, vwapLine.last, latest.close),
                    if (showSupertrend)
                      _techRow(
                        'Supertrend (${supertrend.bullish.last ? 'Buy' : 'Sell'})',
                        supertrend.bullish.last ? green : red,
                        supertrend.values.last,
                        latest.close,
                      ),
                    if (showPivots && pivots != null) ...[
                      _techRow('Pivot R2', red, pivots.r2, latest.close),
                      _techRow('Pivot R1', red, pivots.r1, latest.close),
                      _techRow('Pivot P', gold, pivots.pivot, latest.close),
                      _techRow('Pivot S1', green, pivots.s1, latest.close),
                      _techRow('Pivot S2', green, pivots.s2, latest.close),
                    ],
                  ],
                )),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSignalSystem(List<Candle> dailyOhlc) {
    final fund = fundamentalsFor(widget.stock ?? reliance);
    final weeklyOhlc = weekCandles(dailyOhlc);
    final monthlyOhlc = monthCandles(dailyOhlc);
    final sig = evaluateSignal(daily: dailyOhlc, weekly: weeklyOhlc, monthly: monthlyOhlc, fund: fund);

    final safetyCol = sig.safetyColor == 'GREEN'
        ? green
        : sig.safetyColor == 'RED'
            ? red
            : gold;

    // Position Sizing for ₹1,00,000 capital @ 1.5% max risk per trade
    const demoCapital = 100000.0;
    const riskBudget = demoCapital * 0.015;
    final perShareRisk = max(1.0, sig.swingEntry - sig.stopLoss);
    final recQty = max(1, (riskBudget / perShareRisk).floor());

    Widget checkRow(String label, bool pass, String note) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 2.5),
          child: Row(
            children: [
              Icon(pass ? Icons.check_circle : Icons.cancel, size: 15, color: pass ? green : red),
              const SizedBox(width: 6),
              Expanded(child: Text(label, style: const TextStyle(fontSize: 12))),
              Text(note, style: TextStyle(fontSize: 11.5, color: pass ? green : soft, fontWeight: FontWeight.w700)),
            ],
          ),
        );

    Widget targetCell(String lbl, double val, Color c) => Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 6),
            decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(8), border: Border.all(color: c.withValues(alpha: 0.45))),
            child: Column(
              children: [
                Text(lbl, style: const TextStyle(fontSize: 10, color: soft)),
                Text('₹${val.toStringAsFixed(0)}', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: c)),
              ],
            ),
          ),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text('Jan Nivesh Buying Signal', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: gold)),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(color: safetyCol.withValues(alpha: 0.16), borderRadius: BorderRadius.circular(6), border: Border.all(color: safetyCol)),
              child: Text('${sig.safetyColor} • ${sig.totalScore}/100', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: safetyCol)),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(sig.levelLabel, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: safetyCol)),
        Text(sig.safetyMessage, style: const TextStyle(fontSize: 11.5, color: soft)),
        const Divider(color: line, height: 16),
        // 8-Point Checklist
        checkRow('1. Fundamentals (≥₹5K Cr, ROE/ROCE)', sig.passFundamental, sig.passFundamental ? 'Pass' : 'Fail'),
        checkRow('2. Monthly EMA 50 Close', sig.passMonthlyEma50, sig.passMonthlyEma50 ? 'Above' : 'Below'),
        checkRow('3. Weekly EMA 100 / 200 Close', sig.passWeeklyEma, sig.passWeeklyEma ? 'Above' : 'Below'),
        checkRow('4. Daily EMA 20 Close', sig.passDailyEma20, sig.passDailyEma20 ? 'Above' : 'Below'),
        checkRow('5. RSI (14) > 50 Momentum', sig.rsi != null && sig.rsi! > 50, sig.rsi != null ? sig.rsi!.toStringAsFixed(1) : '—'),
        checkRow('6. MACD Bullish Crossover', sig.macdBullish, sig.macdBullish ? 'Bullish' : 'Weak'),
        checkRow('7. ADX (14) Trend Strength', sig.adx != null && sig.adx! >= 20, sig.adx != null ? sig.adx!.toStringAsFixed(1) : '—'),
        checkRow('8. Volume / Breakout (vs 20d avg)', sig.breakout || sig.volumeRatio >= 1.1, '${sig.volumeRatio.toStringAsFixed(2)}x'),
        if (sig.patterns.isNotEmpty) ...[
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            children: [
              for (final p in sig.patterns)
                Chip(
                  visualDensity: VisualDensity.compact,
                  label: Text(p, style: const TextStyle(fontSize: 11, color: bg, fontWeight: FontWeight.w700)),
                  backgroundColor: green,
                ),
            ],
          ),
        ],
        const SizedBox(height: 10),
        const Text('Swing Trading Targets & Trailing SL', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: gold)),
        const SizedBox(height: 6),
        Row(
          children: [
            targetCell('SL', sig.stopLoss, red),
            const SizedBox(width: 5),
            targetCell('Trail SL', sig.trailingStop, gold),
            const SizedBox(width: 5),
            targetCell('T1', sig.target1, green),
            const SizedBox(width: 5),
            targetCell('T2', sig.target2, green),
            const SizedBox(width: 5),
            targetCell('T3', sig.target3, green),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          'Position Sizing (₹1L capital, 1.5% risk): ~$recQty shares (₹${(recQty * sig.swingEntry).toStringAsFixed(0)} allocated).',
          style: const TextStyle(fontSize: 11.5, color: soft),
        ),
        const SizedBox(height: 4),
        Text(
          'Score breakdown: Fund ${sig.fundamentalPts}/25 • Val ${sig.valuationPts}/15 • M ${sig.monthlyPts}/20 • W ${sig.weeklyPts}/15 • D ${sig.dailyPts}/15 • Vol ${sig.volumePts}/10. Possible buy candidate, not guaranteed profit.',
          style: const TextStyle(fontSize: 10.5, color: soft),
        ),
      ],
    );
  }

  Widget _buildCalculator() {
    double numOf(TextEditingController c) => double.tryParse(c.text.replaceAll(',', '')) ?? 0;
    final b = numOf(buyCtrl), q = numOf(qtyCtrl), t = numOf(targetCtrl), s = numOf(stopCtrl);
    final profit = (t - b) * q;
    final loss = (b - s) * q;
    final rr = loss > 0 ? profit / loss : 0.0;

    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        children: [
          Row(children: [
            Expanded(child: _numField('Buy Price (₹)', buyCtrl)),
            const SizedBox(width: 8),
            Expanded(child: _numField('Quantity', qtyCtrl)),
          ]),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(child: _numField('Target (₹)', targetCtrl)),
            const SizedBox(width: 8),
            Expanded(child: _numField('Stop Loss (₹)', stopCtrl)),
          ]),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: const Color(0xFF0E4A28), borderRadius: BorderRadius.circular(10), border: Border.all(color: green)),
                child: Column(children: [
                  const Text('Profit', style: TextStyle(fontSize: 11, color: soft)),
                  Text('₹${profit.toStringAsFixed(0)}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
                ]),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: const Color(0xFF4A1220), borderRadius: BorderRadius.circular(10), border: Border.all(color: red)),
                child: Column(children: [
                  const Text('Risk', style: TextStyle(fontSize: 11, color: soft)),
                  Text('₹${loss.toStringAsFixed(0)}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
                ]),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(10), border: Border.all(color: gold)),
                child: Column(children: [
                  const Text('R : R', style: TextStyle(fontSize: 11, color: soft)),
                  Text('1 : ${rr.toStringAsFixed(2)}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: gold)),
                ]),
              ),
            ),
          ]),
        ],
      ),
    );
  }

  Widget _numField(String label, TextEditingController c) => TextField(
        controller: c,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        onChanged: (_) => setState(() {}),
        decoration: InputDecoration(labelText: label, border: const OutlineInputBorder(), isDense: true),
      );

  Widget _ohlcCell(String label, double val, {Color color = Colors.white}) => Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(fontSize: 10.5, color: soft)),
            Text('₹${val.toStringAsFixed(2)}', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: color)),
          ],
        ),
      );

  Widget _textCell(String label, String val) => Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(fontSize: 10.5, color: soft)),
            Text(val, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
          ],
        ),
      );

  Widget _techRow(String label, Color color, double? value, double price) {
    if (value == null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(children: [
          Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w700)),
          const Spacer(),
          const Text('Needs more data', style: TextStyle(color: soft, fontSize: 12)),
        ]),
      );
    }
    final diff = value == 0 ? 0.0 : (price - value) / value * 100;
    final up = diff >= 0;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(children: [
        CircleAvatar(radius: 4.5, backgroundColor: color),
        const SizedBox(width: 8),
        Expanded(child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13))),
        Text('₹${value.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
        const SizedBox(width: 10),
        SizedBox(
          width: 72,
          child: Text(
            '${up ? '+' : ''}${diff.toStringAsFixed(1)}%',
            textAlign: TextAlign.right,
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: up ? green : red),
          ),
        ),
      ]),
    );
  }
}

class _MainChartPainter extends CustomPainter {
  _MainChartPainter({
    required this.candles,
    required this.startIdx,
    required this.candleMode,
    required this.showVolume,
    required this.emaLines,
    required this.shownEmas,
    this.sma20,
    this.sma50,
    this.bollinger,
    this.vwap,
    this.supertrend,
    this.pivots,
    this.crosshairIndex,
  });

  final List<Candle> candles;
  final int startIdx;
  final bool candleMode;
  final bool showVolume;
  final Map<int, List<double?>> emaLines;
  final Set<int> shownEmas;
  final List<double?>? sma20;
  final List<double?>? sma50;
  final BollingerBands? bollinger;
  final List<double?>? vwap;
  final SupertrendResult? supertrend;
  final PivotLevels? pivots;
  final int? crosshairIndex;

  @override
  void paint(Canvas canvas, Size size) {
    final n = candles.length - startIdx;
    if (n < 2) return;
    const axisW = 58.0;
    final plotW = max(10.0, size.width - axisW);
    final volH = showVolume ? size.height * 0.2 : 0.0;
    final priceH = size.height - volH - 10;

    final all = <double>[];
    var maxVol = 0.0;
    for (var i = startIdx; i < candles.length; i++) {
      final c = candles[i];
      if (candleMode) {
        all.add(c.high);
        all.add(c.low);
      } else {
        all.add(c.close);
      }
      if (c.volume > maxVol) maxVol = c.volume;
    }

    void collect(List<double?>? list) {
      if (list == null) return;
      for (var i = startIdx; i < list.length; i++) {
        final v = list[i];
        if (v != null) all.add(v);
      }
    }

    for (final k in shownEmas) {
      collect(emaLines[k]);
    }
    collect(sma20);
    collect(sma50);
    collect(bollinger?.upper);
    collect(bollinger?.lower);
    collect(vwap);
    collect(supertrend?.values);
    if (pivots != null) {
      all.addAll([pivots!.r1, pivots!.r2, pivots!.pivot, pivots!.s1, pivots!.s2]);
    }

    var low = all.reduce(min);
    var high = all.reduce(max);
    if (high - low < 0.001) {
      high += 1;
      low -= 1;
    }
    final pad = (high - low) * 0.06;
    low -= pad;
    high += pad;

    double yFor(double v) => priceH - (v - low) / (high - low) * priceH;
    double xFor(int idx) => plotW * (idx - startIdx) / (n - 1);

    // Grid & axis labels
    final grid = Paint()
      ..color = const Color(0x28809ACB)
      ..strokeWidth = 1;
    for (var g = 0; g <= 4; g++) {
      final p = low + (high - low) * g / 4;
      final y = yFor(p);
      canvas.drawLine(Offset(0, y), Offset(plotW, y), grid);
      TextPainter(
        text: TextSpan(text: p.toStringAsFixed(0), style: const TextStyle(color: soft, fontSize: 10)),
        textDirection: TextDirection.ltr,
      )
        ..layout()
        ..paint(canvas, Offset(plotW + 6, y - 6));
    }

    void drawLine(List<double?>? list, Color color, [double stroke = 1.6]) {
      if (list == null) return;
      final path = Path();
      var started = false;
      for (var i = startIdx; i < list.length; i++) {
        final v = list[i];
        if (v == null) continue;
        final x = xFor(i);
        final y = yFor(v);
        started ? path.lineTo(x, y) : path.moveTo(x, y);
        started = true;
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke,
      );
    }

    // Volume bars
    if (showVolume && maxVol > 0) {
      final bw = max(1.2, min(8.0, (plotW / n) * 0.65));
      for (var i = startIdx; i < candles.length; i++) {
        final c = candles[i];
        final h = (c.volume / maxVol) * (volH - 6);
        final x = xFor(i);
        final col = (c.close >= c.open ? green : red).withValues(alpha: 0.45);
        canvas.drawRect(Rect.fromLTWH(x - bw / 2, size.height - h, bw, h), Paint()..color = col);
      }
    }

    // Candles or close line
    if (candleMode) {
      final bw = max(1.5, min(9.0, (plotW / n) * 0.66));
      for (var i = startIdx; i < candles.length; i++) {
        final c = candles[i];
        final x = xFor(i);
        final col = c.close >= c.open ? green : red;
        canvas.drawLine(Offset(x, yFor(c.high)), Offset(x, yFor(c.low)), Paint()..color = col..strokeWidth = 1.1);
        final y1 = yFor(max(c.open, c.close));
        final y2 = max(y1 + 1.2, yFor(min(c.open, c.close)));
        canvas.drawRect(Rect.fromLTRB(x - bw / 2, y1, x + bw / 2, y2), Paint()..color = col);
      }
    } else {
      final path = Path();
      for (var i = startIdx; i < candles.length; i++) {
        final x = xFor(i);
        final y = yFor(candles[i].close);
        i == startIdx ? path.moveTo(x, y) : path.lineTo(x, y);
      }
      canvas.drawPath(path, Paint()..color = Colors.white..style = PaintingStyle.stroke..strokeWidth = 2);
    }

    // Indicator overlays
    for (var k = 0; k < lengths.length; k++) {
      if (shownEmas.contains(lengths[k])) {
        if (emaColors[k] == const Color(0xFF000000)) {
          // Subtle light halo so black EMA 200 stays visible on dark background.
          drawLine(emaLines[lengths[k]], Colors.white54, 3.4);
        }
        drawLine(emaLines[lengths[k]], emaColors[k], 1.9);
      }
    }
    drawLine(sma20, sma20Color, 1.5);
    drawLine(sma50, sma50Color, 1.5);
    drawLine(bollinger?.upper, bbColor, 1.2);
    drawLine(bollinger?.middle, bbColor.withValues(alpha: 0.7), 1.0);
    drawLine(bollinger?.lower, bbColor, 1.2);
    drawLine(vwap, vwapColor, 1.5);

    // Classic Pivot Points horizontal levels
    if (pivots != null) {
      void drawLevel(double level, Color col, String lbl) {
        final y = yFor(level);
        canvas.drawLine(Offset(0, y), Offset(plotW, y), Paint()..color = col.withValues(alpha: 0.45)..strokeWidth = 1);
        TextPainter(
          text: TextSpan(text: lbl, style: TextStyle(color: col, fontSize: 9.5, fontWeight: FontWeight.w700)),
          textDirection: TextDirection.ltr,
        )
          ..layout()
          ..paint(canvas, Offset(4, y - 11));
      }

      drawLevel(pivots!.r2, red, 'R2');
      drawLevel(pivots!.r1, red, 'R1');
      drawLevel(pivots!.pivot, gold, 'P');
      drawLevel(pivots!.s1, green, 'S1');
      drawLevel(pivots!.s2, green, 'S2');
    }

    // Supertrend (green bullish / red bearish segments)
    if (supertrend != null) {
      for (var i = startIdx + 1; i < candles.length; i++) {
        final v1 = supertrend!.values[i - 1];
        final v2 = supertrend!.values[i];
        if (v1 == null || v2 == null) continue;
        final col = supertrend!.bullish[i] ? green : red;
        canvas.drawLine(Offset(xFor(i - 1), yFor(v1)), Offset(xFor(i), yFor(v2)), Paint()..color = col..strokeWidth = 2.0);
      }
    }

    // Crosshair
    if (crosshairIndex != null && crosshairIndex! >= startIdx && crosshairIndex! < candles.length) {
      final cx = xFor(crosshairIndex!);
      final cy = yFor(candles[crosshairIndex!].close);
      final crossPaint = Paint()
        ..color = gold.withValues(alpha: 0.85)
        ..strokeWidth = 1;
      canvas.drawLine(Offset(cx, 0), Offset(cx, size.height), crossPaint);
      canvas.drawLine(Offset(0, cy), Offset(plotW, cy), crossPaint);
      canvas.drawCircle(Offset(cx, cy), 4, Paint()..color = gold);
    }
  }

  @override
  bool shouldRepaint(_MainChartPainter old) => true;
}

class _RsiPainter extends CustomPainter {
  _RsiPainter({required this.values, required this.startIdx, this.crosshairIndex});
  final List<double?> values;
  final int startIdx;
  final int? crosshairIndex;

  @override
  void paint(Canvas canvas, Size size) {
    final n = values.length - startIdx;
    if (n < 2) return;
    const axisW = 58.0;
    final plotW = max(10.0, size.width - axisW);
    double yFor(double v) => size.height - (v / 100.0) * size.height;
    double xFor(int idx) => plotW * (idx - startIdx) / (n - 1);

    final ref = Paint()
      ..color = const Color(0x44809ACB)
      ..strokeWidth = 1;
    canvas.drawLine(Offset(0, yFor(70)), Offset(plotW, yFor(70)), ref);
    canvas.drawLine(Offset(0, yFor(30)), Offset(plotW, yFor(30)), ref);

    final path = Path();
    var started = false;
    for (var i = startIdx; i < values.length; i++) {
      final v = values[i];
      if (v == null) continue;
      final x = xFor(i);
      final y = yFor(v.clamp(0, 100));
      started ? path.lineTo(x, y) : path.moveTo(x, y);
      started = true;
    }
    canvas.drawPath(path, Paint()..color = gold..style = PaintingStyle.stroke..strokeWidth = 1.6);

    if (crosshairIndex != null && crosshairIndex! >= startIdx && crosshairIndex! < values.length) {
      final cx = xFor(crosshairIndex!);
      canvas.drawLine(Offset(cx, 0), Offset(cx, size.height), Paint()..color = gold.withValues(alpha: 0.7)..strokeWidth = 1);
    }
  }

  @override
  bool shouldRepaint(_RsiPainter old) => true;
}

class _MacdPainter extends CustomPainter {
  _MacdPainter({required this.macd, required this.startIdx, this.crosshairIndex});
  final MacdResult macd;
  final int startIdx;
  final int? crosshairIndex;

  @override
  void paint(Canvas canvas, Size size) {
    final n = macd.macd.length - startIdx;
    if (n < 2) return;
    const axisW = 58.0;
    final plotW = max(10.0, size.width - axisW);

    final all = <double>[0];
    for (var i = startIdx; i < macd.macd.length; i++) {
      if (macd.macd[i] != null) all.add(macd.macd[i]!);
      if (macd.signal[i] != null) all.add(macd.signal[i]!);
      if (macd.histogram[i] != null) all.add(macd.histogram[i]!);
    }
    var low = all.reduce(min);
    var high = all.reduce(max);
    if (high - low < 0.001) {
      high += 1;
      low -= 1;
    }
    double yFor(double v) => size.height - (v - low) / (high - low) * size.height;
    double xFor(int idx) => plotW * (idx - startIdx) / (n - 1);

    final y0 = yFor(0);
    canvas.drawLine(Offset(0, y0), Offset(plotW, y0), Paint()..color = const Color(0x44809ACB));

    final bw = max(1.2, min(6.0, (plotW / n) * 0.6));
    for (var i = startIdx; i < macd.histogram.length; i++) {
      final h = macd.histogram[i];
      if (h == null) continue;
      final x = xFor(i);
      final yh = yFor(h);
      canvas.drawRect(Rect.fromLTRB(x - bw / 2, min(y0, yh), x + bw / 2, max(y0, yh)), Paint()..color = (h >= 0 ? green : red).withValues(alpha: 0.6));
    }

    void drawLine(List<double?> list, Color color) {
      final path = Path();
      var started = false;
      for (var i = startIdx; i < list.length; i++) {
        final v = list[i];
        if (v == null) continue;
        final x = xFor(i);
        final y = yFor(v);
        started ? path.lineTo(x, y) : path.moveTo(x, y);
        started = true;
      }
      canvas.drawPath(path, Paint()..color = color..style = PaintingStyle.stroke..strokeWidth = 1.4);
    }

    drawLine(macd.macd, const Color(0xFF42A5F5));
    drawLine(macd.signal, const Color(0xFFFF9800));

    if (crosshairIndex != null && crosshairIndex! >= startIdx && crosshairIndex! < macd.macd.length) {
      final cx = xFor(crosshairIndex!);
      canvas.drawLine(Offset(cx, 0), Offset(cx, size.height), Paint()..color = gold.withValues(alpha: 0.7)..strokeWidth = 1);
    }
  }

  @override
  bool shouldRepaint(_MacdPainter old) => true;
}

/// Full-screen interactive chart terminal (Angel One style expand view).
class _FullScreenChartPage extends StatefulWidget {
  const _FullScreenChartPage({
    required this.title,
    required this.candles,
    required this.initialStartIdx,
    required this.candleMode,
    required this.showVolume,
    required this.emaLines,
    required this.shownEmas,
    this.sma20,
    this.sma50,
    this.bollinger,
    this.vwap,
    this.supertrend,
    this.pivots,
  });

  final String title;
  final List<Candle> candles;
  final int initialStartIdx;
  final bool candleMode;
  final bool showVolume;
  final Map<int, List<double?>> emaLines;
  final Set<int> shownEmas;
  final List<double?>? sma20;
  final List<double?>? sma50;
  final BollingerBands? bollinger;
  final List<double?>? vwap;
  final SupertrendResult? supertrend;
  final PivotLevels? pivots;

  @override
  State<_FullScreenChartPage> createState() => _FullScreenChartPageState();
}

class _FullScreenChartPageState extends State<_FullScreenChartPage> {
  late int startIdx = widget.initialStartIdx;
  late bool candleMode = widget.candleMode;
  int? crosshairIdx;

  void _zoom(double factor) {
    final total = widget.candles.length;
    final current = total - startIdx;
    final next = (current * factor).round().clamp(12, total);
    setState(() {
      startIdx = max(0, total - next);
      if (crosshairIdx != null && crosshairIdx! < startIdx) crosshairIdx = startIdx;
    });
  }

  @override
  Widget build(BuildContext context) {
    final active = widget.candles[crosshairIdx ?? (widget.candles.length - 1)];
    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: navBg,
        title: Text('${widget.title} · Full Chart'),
        actions: [
          IconButton(
            tooltip: 'Toggle candle/line',
            icon: Icon(candleMode ? Icons.show_chart : Icons.candlestick_chart),
            onPressed: () => setState(() => candleMode = !candleMode),
          ),
          IconButton(tooltip: 'Zoom out', icon: const Icon(Icons.zoom_out), onPressed: () => _zoom(1.35)),
          IconButton(tooltip: 'Zoom in', icon: const Icon(Icons.zoom_in), onPressed: () => _zoom(0.72)),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              color: card,
              child: Wrap(
                spacing: 12,
                runSpacing: 4,
                children: [
                  Text(active.date.toString().substring(0, 10), style: const TextStyle(color: gold, fontWeight: FontWeight.w700, fontSize: 12)),
                  Text('O: ₹${active.open.toStringAsFixed(2)}', style: const TextStyle(fontSize: 12)),
                  Text('H: ₹${active.high.toStringAsFixed(2)}', style: const TextStyle(fontSize: 12, color: green)),
                  Text('L: ₹${active.low.toStringAsFixed(2)}', style: const TextStyle(fontSize: 12, color: red)),
                  Text('C: ₹${active.close.toStringAsFixed(2)}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
                  Text('Vol: ${formatVolume(active.volume)}', style: const TextStyle(fontSize: 12, color: soft)),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    void scrub(Offset pos) {
                      const axisW = 58.0;
                      final plotW = max(10.0, constraints.maxWidth - axisW);
                      final frac = (pos.dx / plotW).clamp(0.0, 1.0);
                      final count = widget.candles.length - startIdx;
                      setState(() => crosshairIdx = (startIdx + (frac * (count - 1)).round()).clamp(startIdx, widget.candles.length - 1));
                    }

                    return GestureDetector(
                      onTapDown: (d) => scrub(d.localPosition),
                      onHorizontalDragStart: (d) => scrub(d.localPosition),
                      onHorizontalDragUpdate: (d) => scrub(d.localPosition),
                      onDoubleTap: () => setState(() => crosshairIdx = null),
                      child: CustomPaint(
                        size: Size(constraints.maxWidth, constraints.maxHeight),
                        painter: _MainChartPainter(
                          candles: widget.candles,
                          startIdx: startIdx,
                          candleMode: candleMode,
                          showVolume: widget.showVolume,
                          emaLines: widget.emaLines,
                          shownEmas: widget.shownEmas,
                          sma20: widget.sma20,
                          sma50: widget.sma50,
                          bollinger: widget.bollinger,
                          vwap: widget.vwap,
                          supertrend: widget.supertrend,
                          pivots: widget.pivots,
                          crosshairIndex: crosshairIdx,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
