import 'dart:math';
import 'upstox.dart';

/// Exponential Moving Average; null until there are [n] candles.
List<double?> calcEma(List<double> values, int n) {
  final out = List<double?>.filled(values.length, null);
  if (values.length < n || n <= 0) return out;
  var value = values.take(n).reduce((a, b) => a + b) / n;
  out[n - 1] = value;
  final k = 2 / (n + 1);
  for (var i = n; i < values.length; i++) {
    value += (values[i] - value) * k;
    out[i] = value;
  }
  return out;
}

/// Simple Moving Average; null until there are [n] candles.
List<double?> calcSma(List<double> values, int n) {
  final out = List<double?>.filled(values.length, null);
  if (values.length < n || n <= 0) return out;
  var sum = 0.0;
  for (var i = 0; i < values.length; i++) {
    sum += values[i];
    if (i >= n) sum -= values[i - n];
    if (i >= n - 1) out[i] = sum / n;
  }
  return out;
}

class BollingerBands {
  const BollingerBands(this.upper, this.middle, this.lower);
  final List<double?> upper;
  final List<double?> middle;
  final List<double?> lower;
}

/// Bollinger Bands (default period 20, multiplier 2).
BollingerBands calcBollinger(List<double> closes, {int period = 20, double mult = 2.0}) {
  final mid = calcSma(closes, period);
  final upper = List<double?>.filled(closes.length, null);
  final lower = List<double?>.filled(closes.length, null);
  if (closes.length >= period) {
    for (var i = period - 1; i < closes.length; i++) {
      final m = mid[i]!;
      var variance = 0.0;
      for (var j = i - period + 1; j <= i; j++) {
        final d = closes[j] - m;
        variance += d * d;
      }
      final std = sqrt(variance / period);
      upper[i] = m + mult * std;
      lower[i] = m - mult * std;
    }
  }
  return BollingerBands(upper, mid, lower);
}

/// Wilder's RSI (default period 14).
List<double?> calcRsi(List<double> closes, {int period = 14}) {
  final out = List<double?>.filled(closes.length, null);
  if (closes.length <= period) return out;
  var avgGain = 0.0;
  var avgLoss = 0.0;
  for (var i = 1; i <= period; i++) {
    final diff = closes[i] - closes[i - 1];
    if (diff >= 0) {
      avgGain += diff;
    } else {
      avgLoss -= diff;
    }
  }
  avgGain /= period;
  avgLoss /= period;
  out[period] = avgLoss == 0 ? 100.0 : 100.0 - (100.0 / (1.0 + avgGain / avgLoss));

  for (var i = period + 1; i < closes.length; i++) {
    final diff = closes[i] - closes[i - 1];
    final gain = diff >= 0 ? diff : 0.0;
    final loss = diff < 0 ? -diff : 0.0;
    avgGain = (avgGain * (period - 1) + gain) / period;
    avgLoss = (avgLoss * (period - 1) + loss) / period;
    out[i] = avgLoss == 0 ? 100.0 : 100.0 - (100.0 / (1.0 + avgGain / avgLoss));
  }
  return out;
}

class MacdResult {
  const MacdResult(this.macd, this.signal, this.histogram);
  final List<double?> macd;
  final List<double?> signal;
  final List<double?> histogram;
}

/// MACD (12, 26, 9).
MacdResult calcMacd(List<double> closes, {int fast = 12, int slow = 26, int signalPeriod = 9}) {
  final emaFast = calcEma(closes, fast);
  final emaSlow = calcEma(closes, slow);
  final macdLine = List<double?>.filled(closes.length, null);
  final validMacd = <double>[];
  final validIdx = <int>[];

  for (var i = 0; i < closes.length; i++) {
    final f = emaFast[i];
    final s = emaSlow[i];
    if (f != null && s != null) {
      final m = f - s;
      macdLine[i] = m;
      validMacd.add(m);
      validIdx.add(i);
    }
  }

  final sigCompact = calcEma(validMacd, signalPeriod);
  final signalLine = List<double?>.filled(closes.length, null);
  final hist = List<double?>.filled(closes.length, null);
  for (var k = 0; k < validIdx.length; k++) {
    final i = validIdx[k];
    final sig = sigCompact[k];
    if (sig != null) {
      signalLine[i] = sig;
      hist[i] = macdLine[i]! - sig;
    }
  }
  return MacdResult(macdLine, signalLine, hist);
}

/// Cumulative VWAP across the given candles.
List<double?> calcVwap(List<Candle> candles) {
  final out = List<double?>.filled(candles.length, null);
  var cumPv = 0.0;
  var cumVol = 0.0;
  for (var i = 0; i < candles.length; i++) {
    final c = candles[i];
    final typical = (c.high + c.low + c.close) / 3;
    final v = c.volume > 0 ? c.volume : 1.0;
    cumPv += typical * v;
    cumVol += v;
    out[i] = cumPv / cumVol;
  }
  return out;
}

/// Formats Indian-style volume cleanly (e.g., 3.18 Cr, 14.5 L, 82.4 K).
String formatVolume(double v) {
  if (v <= 0) return '—';
  if (v >= 10000000) return '${(v / 10000000).toStringAsFixed(2)} Cr';
  if (v >= 100000) return '${(v / 100000).toStringAsFixed(2)} L';
  if (v >= 1000) return '${(v / 1000).toStringAsFixed(1)} K';
  return v.toStringAsFixed(0);
}

/// Average True Range (default period 14).
List<double?> calcAtr(List<Candle> candles, {int period = 14}) {
  final out = List<double?>.filled(candles.length, null);
  if (candles.length <= period) return out;
  final tr = List<double>.filled(candles.length, 0);
  tr[0] = candles[0].high - candles[0].low;
  for (var i = 1; i < candles.length; i++) {
    final c = candles[i];
    final pc = candles[i - 1].close;
    tr[i] = max(c.high - c.low, max((c.high - pc).abs(), (c.low - pc).abs()));
  }
  var atr = tr.sublist(1, period + 1).reduce((a, b) => a + b) / period;
  out[period] = atr;
  for (var i = period + 1; i < candles.length; i++) {
    atr = (atr * (period - 1) + tr[i]) / period;
    out[i] = atr;
  }
  return out;
}

class SupertrendResult {
  const SupertrendResult(this.values, this.bullish);
  final List<double?> values;
  final List<bool> bullish;
}

/// Supertrend (default period 10, multiplier 3.0).
SupertrendResult calcSupertrend(List<Candle> candles, {int period = 10, double mult = 3.0}) {
  final atr = calcAtr(candles, period: period);
  final values = List<double?>.filled(candles.length, null);
  final bullish = List<bool>.filled(candles.length, true);
  double? prevUpper, prevLower;
  var prevBull = true;

  for (var i = 0; i < candles.length; i++) {
    final a = atr[i];
    if (a == null) continue;
    final c = candles[i];
    final hl2 = (c.high + c.low) / 2;
    var upper = hl2 + mult * a;
    var lower = hl2 - mult * a;
    if (prevUpper != null && prevLower != null) {
      final prevClose = candles[i - 1].close;
      if (upper < prevUpper || prevClose > prevUpper) {
        // keep new upper
      } else {
        upper = prevUpper;
      }
      if (lower > prevLower || prevClose < prevLower) {
        // keep new lower
      } else {
        lower = prevLower;
      }
      prevBull = c.close > upper ? true : (c.close < lower ? false : prevBull);
    } else {
      prevBull = c.close >= hl2;
    }
    values[i] = prevBull ? lower : upper;
    bullish[i] = prevBull;
    prevUpper = upper;
    prevLower = lower;
  }
  return SupertrendResult(values, bullish);
}

class PivotLevels {
  const PivotLevels({required this.pivot, required this.r1, required this.r2, required this.s1, required this.s2});
  final double pivot, r1, r2, s1, s2;
}

/// Classic floor Pivot Points from the previous completed candle.
PivotLevels calcPivots(Candle prev) {
  final p = (prev.high + prev.low + prev.close) / 3;
  final range = prev.high - prev.low;
  return PivotLevels(
    pivot: p,
    r1: 2 * p - prev.low,
    r2: p + range,
    s1: 2 * p - prev.high,
    s2: p - range,
  );
}
