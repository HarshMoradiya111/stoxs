import 'dart:math';
import 'fundamentals.dart';
import 'indicators.dart';
import 'upstox.dart';

/// Average Directional Index (ADX 14) for trend strength.
List<double?> calcAdx(List<Candle> candles, {int period = 14}) {
  final out = List<double?>.filled(candles.length, null);
  if (candles.length <= period * 2) return out;

  final tr = List<double>.filled(candles.length, 0);
  final plusDm = List<double>.filled(candles.length, 0);
  final minusDm = List<double>.filled(candles.length, 0);

  for (var i = 1; i < candles.length; i++) {
    final c = candles[i];
    final p = candles[i - 1];
    tr[i] = max(c.high - c.low, max((c.high - p.close).abs(), (c.low - p.close).abs()));
    final up = c.high - p.high;
    final dn = p.low - c.low;
    plusDm[i] = (up > dn && up > 0) ? up : 0;
    minusDm[i] = (dn > up && dn > 0) ? dn : 0;
  }

  var trSm = tr.sublist(1, period + 1).reduce((a, b) => a + b);
  var pSm = plusDm.sublist(1, period + 1).reduce((a, b) => a + b);
  var mSm = minusDm.sublist(1, period + 1).reduce((a, b) => a + b);
  final dx = List<double>.filled(candles.length, 0);

  for (var i = period + 1; i < candles.length; i++) {
    trSm = trSm - trSm / period + tr[i];
    pSm = pSm - pSm / period + plusDm[i];
    mSm = mSm - mSm / period + minusDm[i];
    final pDi = trSm == 0 ? 0.0 : 100 * pSm / trSm;
    final mDi = trSm == 0 ? 0.0 : 100 * mSm / trSm;
    final sum = pDi + mDi;
    dx[i] = sum == 0 ? 0.0 : 100 * (pDi - mDi).abs() / sum;
  }

  var adx = dx.sublist(period + 1, period * 2 + 1).reduce((a, b) => a + b) / period;
  out[period * 2] = adx;
  for (var i = period * 2 + 1; i < candles.length; i++) {
    adx = (adx * (period - 1) + dx[i]) / period;
    out[i] = adx;
  }
  return out;
}

/// Detects Bullish Engulfing, Hammer, and Morning Star on the latest candles.
List<String> detectPatterns(List<Candle> candles) {
  final found = <String>[];
  if (candles.length < 3) return found;
  final c = candles.last;
  final p = candles[candles.length - 2];
  final pp = candles[candles.length - 3];

  final body = (c.close - c.open).abs();
  final pBody = (p.close - p.open).abs();
  final lowerWick = min(c.open, c.close) - c.low;
  final upperWick = c.high - max(c.open, c.close);

  // Bullish Engulfing
  if (p.close < p.open && c.close > c.open && c.close >= p.open && c.open <= p.close && body > pBody) {
    found.add('Bullish Engulfing');
  }
  // Hammer
  if (body > 0 && lowerWick >= body * 2.0 && upperWick <= body * 0.6) {
    found.add('Hammer');
  }
  // Morning Star
  final ppBody = (pp.close - pp.open).abs();
  if (pp.close < pp.open && pBody < ppBody * 0.45 && c.close > c.open && c.close > (pp.open + pp.close) / 2) {
    found.add('Morning Star');
  }
  return found;
}

class SignalReport {
  const SignalReport({
    required this.totalScore,
    required this.fundamentalPts,
    required this.valuationPts,
    required this.monthlyPts,
    required this.weeklyPts,
    required this.dailyPts,
    required this.volumePts,
    required this.levelLabel, // LEVEL 1 / LEVEL 2 / LEVEL 3 / WAIT
    required this.safetyColor, // GREEN / YELLOW / RED
    required this.safetyMessage,
    required this.passFundamental,
    required this.passMonthlyEma50,
    required this.passWeeklyEma,
    required this.passDailyEma20,
    required this.breakout,
    required this.volumeRatio,
    required this.adx,
    required this.rsi,
    required this.macdBullish,
    required this.patterns,
    required this.swingEntry,
    required this.stopLoss,
    required this.trailingStop,
    required this.target1,
    required this.target2,
    required this.target3,
    required this.support,
    required this.resistance,
  });

  final int totalScore;
  final int fundamentalPts, valuationPts, monthlyPts, weeklyPts, dailyPts, volumePts;
  final String levelLabel;
  final String safetyColor; // GREEN | YELLOW | RED
  final String safetyMessage;
  final bool passFundamental, passMonthlyEma50, passWeeklyEma, passDailyEma20, breakout, macdBullish;
  final double volumeRatio;
  final double? adx, rsi;
  final List<String> patterns;
  final double swingEntry, stopLoss, trailingStop, target1, target2, target3, support, resistance;

  bool get isBuyCandidate => passFundamental && passMonthlyEma50 && passWeeklyEma && passDailyEma20;
}

/// Evaluates the full JAN NIVESH 8-point technical + fundamental + 100-pt risk score system.
SignalReport evaluateSignal({
  required List<Candle> daily,
  required List<Candle> weekly,
  required List<Candle> monthly,
  required StockFundamentals fund,
}) {
  final dCloses = [for (final c in daily) c.close];
  final wCloses = [for (final c in weekly) c.close];
  final mCloses = [for (final c in monthly) c.close];
  final ltp = dCloses.last;

  // Multi-timeframe EMA closing rules
  final dEma20 = calcEma(dCloses, 20).last;
  final wEma100 = calcEma(wCloses, 100).last;
  final wEma200 = calcEma(wCloses, 200).last;
  final mEma50 = calcEma(mCloses, 50).last;

  final passDailyEma20 = dEma20 != null && ltp > dEma20;
  final passWeeklyEma = (wEma100 != null && ltp > wEma100) || (wEma200 != null && ltp > wEma200);
  final passMonthlyEma50 = mEma50 != null && ltp > mEma50;

  // Fundamental Confirmation (Market Cap >= 5000 Cr, ROE >= 15%, ROCE >= 15%, D/E reasonable, Profit positive)
  final isBank = fund.sector.toLowerCase().contains('bank');
  final capOk = fund.marketCapCr >= 5000;
  final roeOk = fund.roe >= 15 || isBank;
  final roceOk = fund.roce >= 15 || isBank;
  final debtOk = isBank || fund.debtToEquity <= 1.2;
  final profitOk = fund.profitGrowthPct > 0;
  final peOk = fund.pe <= 35;
  final passFundamental = capOk && roeOk && roceOk && debtOk && profitOk;

  // Volume vs 20-day average
  final recentVols = daily.skip(max(0, daily.length - 21)).take(20).map((c) => c.volume).toList();
  final avgVol = recentVols.isEmpty ? 1.0 : recentVols.reduce((a, b) => a + b) / recentVols.length;
  final volumeRatio = avgVol <= 0 ? 1.0 : daily.last.volume / avgVol;

  // Support / Resistance & Breakout (prior 20 candles)
  final prior20 = daily.skip(max(0, daily.length - 21)).take(20).toList();
  final support = prior20.map((c) => c.low).reduce(min);
  final resistance = prior20.map((c) => c.high).reduce(max);
  final breakout = ltp > resistance && volumeRatio >= 1.1;

  final rsi = calcRsi(dCloses).last;
  final adx = calcAdx(daily).last;
  final macd = calcMacd(dCloses);
  final macdBullish = macd.macd.last != null && macd.signal.last != null && macd.macd.last! >= macd.signal.last!;
  final patterns = detectPatterns(daily);

  // 100-Point Risk Score Breakdown (per Jan Nivesh spec)
  var fundamentalPts = 0;
  if (capOk) fundamentalPts += 5;
  if (roeOk) fundamentalPts += 7;
  if (roceOk) fundamentalPts += 6;
  if (debtOk && profitOk) fundamentalPts += 7;

  final valuationPts = fund.pe <= 20
      ? 15
      : fund.pe <= 30
          ? 12
          : fund.pe <= 38
              ? 8
              : 4;
  final monthlyPts = passMonthlyEma50 ? 20 : 6;
  final weeklyPts = (wEma100 != null && ltp > wEma100 && wEma200 != null && ltp > wEma200)
      ? 15
      : (passWeeklyEma ? 10 : 4);
  final dailyPts = passDailyEma20 ? 15 : 5;
  final volumePts = volumeRatio >= 1.3 ? 10 : (volumeRatio >= 0.9 ? 6 : 3);
  final totalScore = (fundamentalPts + valuationPts + monthlyPts + weeklyPts + dailyPts + volumePts).clamp(0, 100);

  // 3 Levels + Traffic Light Safety Status
  final isBuy = passFundamental && passMonthlyEma50 && passWeeklyEma && passDailyEma20;
  final levelLabel = (isBuy && totalScore >= 80)
      ? 'LEVEL 3 · STRONG BUY CANDIDATE'
      : isBuy
          ? 'LEVEL 2 · BUY CANDIDATE'
          : passFundamental
              ? 'LEVEL 1 · QUALITY STOCK'
              : 'WATCH / WAIT';

  final safetyColor = (isBuy && totalScore >= 75)
      ? 'GREEN'
      : (passFundamental || passDailyEma20)
          ? 'YELLOW'
          : 'RED';
  final safetyMessage = safetyColor == 'GREEN'
      ? 'Normal technical & fundamental checks passed.'
      : safetyColor == 'YELLOW'
          ? 'WAIT FOR CLARITY — verify upcoming results / news.'
          : 'HIGH RISK — BUY signal paused.';

  // Swing Trading Targets & Trailing Stop Loss
  final stopLoss = min(ltp * 0.96, support);
  final risk = max(ltp * 0.02, ltp - stopLoss);
  final target1 = ltp + risk * 1.5;
  final target2 = ltp + risk * 2.5;
  final target3 = ltp + risk * 3.8;
  final trailingStop = dEma20 != null ? max(stopLoss, dEma20) : stopLoss;

  return SignalReport(
    totalScore: totalScore,
    fundamentalPts: fundamentalPts,
    valuationPts: valuationPts,
    monthlyPts: monthlyPts,
    weeklyPts: weeklyPts,
    dailyPts: dailyPts,
    volumePts: volumePts,
    levelLabel: levelLabel,
    safetyColor: safetyColor,
    safetyMessage: safetyMessage,
    passFundamental: passFundamental,
    passMonthlyEma50: passMonthlyEma50,
    passWeeklyEma: passWeeklyEma,
    passDailyEma20: passDailyEma20,
    breakout: breakout,
    volumeRatio: volumeRatio,
    adx: adx,
    rsi: rsi,
    macdBullish: macdBullish,
    patterns: patterns,
    swingEntry: ltp,
    stopLoss: stopLoss,
    trailingStop: trailingStop,
    target1: target1,
    target2: target2,
    target3: target3,
    support: support,
    resistance: resistance,
  );
}
