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
}

const reliance = Stock('RELIANCE', 'NSE_EQ|INE002A01018');

Future<List<Stock>> searchStocks(String query) async {
  final data = await _get(Uri.https('api.upstox.com', '/v2/instruments/search', {'query': query, 'exchanges': 'NSE', 'segments': 'EQ', 'records': '20'}));
  return [for (final s in data as List) Stock(s['trading_symbol'], s['instrument_key'])];
}

/// About 5 years of daily closes, oldest first.
Future<(List<DateTime>, List<double>)> dailyCloses(Stock s) async {
  String day(DateTime d) => d.toIso8601String().substring(0, 10);
  final now = DateTime.now();
  final data = await _get(Uri.parse('https://api.upstox.com/v3/historical-candle/${Uri.encodeComponent(s.key)}/days/1/${day(now)}/${day(DateTime(now.year - 5, now.month, now.day))}'));
  final candles = [...data['candles'] as List]..sort((a, b) => (a[0] as String).compareTo(b[0] as String));
  if (candles.length < 2) throw 'No price history for ${s.name}';
  return (
    [for (final c in candles) DateTime.parse((c[0] as String).substring(0, 10))],
    [for (final c in candles) (c[4] as num).toDouble()],
  );
}
