import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

const _store = FlutterSecureStorage();
Future<String> readToken() async => await _store.read(key: 'upstox_token') ?? '';
Future<void> saveToken(String t) => _store.write(key: 'upstox_token', value: t.trim());

Future<dynamic> _get(Uri url) async {
  final res = await http.get(url, headers: {'Accept': 'application/json', 'Authorization': 'Bearer ${await readToken()}'}).timeout(const Duration(seconds: 20));
  if (res.statusCode == 401) throw 'API token is wrong or expired. Check Settings.';
  if (res.statusCode != 200) throw 'Upstox error ${res.statusCode}: ${res.body}';
  return jsonDecode(res.body)['data'];
}

class Stock {
  const Stock(this.name, this.key);
  final String name, key;

  Map<String, dynamic> toJson() => {'name': name, 'key': key};
  factory Stock.fromJson(Map<String, dynamic> j) => Stock(j['name'] as String, j['key'] as String);

  @override
  bool operator ==(Object other) => other is Stock && other.key == key;
  @override
  int get hashCode => key.hashCode;
}

class Candle {
  const Candle({
    required this.date,
    required this.open,
    required this.high,
    required this.low,
    required this.close,
    required this.volume,
  });
  final DateTime date;
  final double open, high, low, close, volume;
}

const reliance = Stock('RELIANCE', 'NSE_EQ|INE002A01018');

Future<List<Stock>> searchStocks(String query) async {
  final data = await _get(Uri.https('api.upstox.com', '/v2/instruments/search', {'query': query, 'exchanges': 'NSE', 'segments': 'EQ', 'records': '20'}));
  return [for (final s in data as List) Stock(s['trading_symbol'], s['instrument_key'])];
}

/// About 5 years of daily OHLCV candles, oldest first.
Future<List<Candle>> dailyCandles(Stock s) async {
  String day(DateTime d) => d.toIso8601String().substring(0, 10);
  final now = DateTime.now();
  final data = await _get(Uri.parse('https://api.upstox.com/v3/historical-candle/${Uri.encodeComponent(s.key)}/days/1/${day(now)}/${day(DateTime(now.year - 5, now.month, now.day))}'));
  final raw = [...data['candles'] as List]..sort((a, b) => (a[0] as String).compareTo(b[0] as String));
  if (raw.length < 2) throw 'No price history for ${s.name}';
  return [
    for (final c in raw)
      Candle(
        date: DateTime.parse((c[0] as String).substring(0, 10)),
        open: (c[1] as num).toDouble(),
        high: (c[2] as num).toDouble(),
        low: (c[3] as num).toDouble(),
        close: (c[4] as num).toDouble(),
        volume: c.length > 5 ? (c[5] as num).toDouble() : 0,
      ),
  ];
}

/// About 5 years of daily closes, oldest first.
Future<(List<DateTime>, List<double>)> dailyCloses(Stock s) async {
  final candles = await dailyCandles(s);
  return (
    [for (final c in candles) c.date],
    [for (final c in candles) c.close],
  );
}
