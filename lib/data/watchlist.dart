import 'dart:convert';
import 'dart:math';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'upstox.dart';

const _store = FlutterSecureStorage();
const _watchlistKey = 'stoxs_watchlist_v1';
const _multiWatchlistKey = 'stoxs_watchlists_v2';

Future<Map<String, List<Stock>>> readAllWatchlists() async {
  try {
    final raw = await _store.read(key: _multiWatchlistKey);
    if (raw != null && raw.isNotEmpty) {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      if (decoded.isNotEmpty) {
        return {
          for (final e in decoded.entries)
            e.key: [for (final item in (e.value as List)) Stock.fromJson(item as Map<String, dynamic>)],
        };
      }
    }
  } catch (_) {}
  final legacy = await readWatchlist();
  return {
    'Favourites': legacy,
    'Swing': [
      const Stock('TCS', 'NSE_EQ|INE467B01029'),
      const Stock('INFY', 'NSE_EQ|INE009A01021'),
      const Stock('SBIN', 'NSE_EQ|INE062A01020'),
    ],
    'Long Term': [
      const Stock('RELIANCE', 'NSE_EQ|INE002A01018'),
      const Stock('HDFCBANK', 'NSE_EQ|INE040A01034'),
      const Stock('ICICIBANK', 'NSE_EQ|INE090A01021'),
    ],
  };
}

Future<void> saveAllWatchlists(Map<String, List<Stock>> map) async {
  final encoded = jsonEncode({
    for (final e in map.entries) e.key: [for (final s in e.value) s.toJson()],
  });
  await _store.write(key: _multiWatchlistKey, value: encoded);
  if (map.isNotEmpty) {
    await saveWatchlist(map.values.first);
  }
}

const defaultWatchlist = <Stock>[
  Stock('RELIANCE', 'NSE_EQ|INE002A01018'),
  Stock('TCS', 'NSE_EQ|INE467B01029'),
  Stock('HDFCBANK', 'NSE_EQ|INE040A01034'),
  Stock('INFY', 'NSE_EQ|INE009A01021'),
  Stock('ICICIBANK', 'NSE_EQ|INE090A01021'),
];

const sampleCatalog = <Stock>[
  ...defaultWatchlist,
  Stock('SBIN', 'NSE_EQ|INE062A01020'),
  Stock('LT', 'NSE_EQ|INE018A01030'),
  Stock('ITC', 'NSE_EQ|INE154A01025'),
  Stock('BHARTIARTL', 'NSE_EQ|INE397D01024'),
  Stock('AXISBANK', 'NSE_EQ|INE238A01034'),
  Stock('TATAMOTORS', 'NSE_EQ|INE155A01022'),
  Stock('WIPRO', 'NSE_EQ|INE075A01022'),
];

const _sampleTargets = <String, double>{
  'RELIANCE': 1492.30,
  'TCS': 4058.60,
  'HDFCBANK': 1940.20,
  'INFY': 1875.40,
  'ICICIBANK': 1318.75,
  'SBIN': 842.50,
  'LT': 3680.10,
  'ITC': 478.20,
  'BHARTIARTL': 1624.90,
  'AXISBANK': 1148.60,
  'TATAMOTORS': 792.40,
  'WIPRO': 298.80,
};

Future<List<Stock>> readWatchlist() async {
  try {
    final raw = await _store.read(key: _watchlistKey);
    if (raw == null || raw.isEmpty) return List.of(defaultWatchlist);
    final decoded = jsonDecode(raw) as List;
    if (decoded.isEmpty) return [];
    return [for (final item in decoded) Stock.fromJson(item as Map<String, dynamic>)];
  } catch (_) {
    return List.of(defaultWatchlist);
  }
}

Future<void> saveWatchlist(List<Stock> stocks) {
  final encoded = jsonEncode([for (final s in stocks) s.toJson()]);
  return _store.write(key: _watchlistKey, value: encoded);
}

Future<bool> isInWatchlist(Stock stock) async {
  final list = await readWatchlist();
  return list.contains(stock);
}

Future<bool> toggleWatchlist(Stock stock) async {
  final list = await readWatchlist();
  final exists = list.contains(stock);
  if (exists) {
    list.removeWhere((s) => s.key == stock.key);
  } else {
    list.add(stock);
  }
  await saveWatchlist(list);
  return !exists;
}

/// Generates deterministic SAMPLE OHLCV candles for offline/no-token demo use.
List<Candle> sampleCandlesFor(Stock stock, {int days = 900}) {
  final seed = stock.name.codeUnits.fold<int>(7, (a, b) => a * 31 + b);
  final r = Random(seed);
  final target = _sampleTargets[stock.name] ?? 1000.0;
  final drift = switch (seed % 3) {
    0 => 0.00075, // uptrend
    1 => -0.00025, // downtrend / weak
    _ => 0.0002, // sideways / mixed
  };

  final dates = <DateTime>[];
  for (var d = DateTime.now(); dates.length < days; d = d.subtract(const Duration(days: 1))) {
    if (d.weekday <= 5) dates.add(DateTime(d.year, d.month, d.day));
  }
  final orderedDates = dates.reversed.toList();

  var price = 100.0;
  final closes = List<double>.generate(days, (_) {
    price *= 1 + drift + (r.nextDouble() - 0.5) * 0.024;
    return price;
  });
  final scale = target / closes.last;

  final out = <Candle>[];
  var prevClose = closes.first * scale;
  for (var i = 0; i < days; i++) {
    final c = closes[i] * scale;
    final o = prevClose * (1 + (r.nextDouble() - 0.5) * 0.006);
    final wickUp = max(o, c) * (1 + r.nextDouble() * 0.01);
    final wickDown = min(o, c) * (1 - r.nextDouble() * 0.01);
    final vol = 500000.0 + r.nextDouble() * 4500000.0;
    out.add(Candle(date: orderedDates[i], open: o, high: wickUp, low: wickDown, close: c, volume: vol));
    prevClose = c;
  }
  return out;
}
