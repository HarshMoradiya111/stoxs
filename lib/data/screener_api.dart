import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'fundamentals.dart';
import 'upstox.dart';

const _store = FlutterSecureStorage();
const _urlKey = 'stoxs_screener_url';
const _tokenKey = 'stoxs_screener_token';

Future<String> readScreenerUrl() async => await _store.read(key: _urlKey) ?? '';
Future<String> readScreenerToken() async => await _store.read(key: _tokenKey) ?? '';

Future<void> saveScreenerConfig({required String url, required String token}) async {
  await _store.write(key: _urlKey, value: url.trim());
  await _store.write(key: _tokenKey, value: token.trim());
}

Future<bool> hasScreenerConfig() async => (await readScreenerUrl()).isNotEmpty;

/// Fetches live fundamentals for [stock] from the user-configured Screener API endpoint.
/// Expects JSON with optional keys matching StockFundamentals (falls back to sample data when unset or unreachable).
Future<(StockFundamentals, bool)> fetchFundamentals(Stock stock) async {
  final baseUrl = await readScreenerUrl();
  if (baseUrl.isEmpty) {
    return (fundamentalsFor(stock), true);
  }

  final token = await readScreenerToken();
  final separator = baseUrl.contains('?') ? '&' : '?';
  final uri = Uri.parse('$baseUrl${separator}symbol=${Uri.encodeQueryComponent(stock.name)}');
  final headers = <String, String>{
    'Accept': 'application/json',
    if (token.isNotEmpty) 'Authorization': 'Bearer $token',
  };

  final res = await http.get(uri, headers: headers).timeout(const Duration(seconds: 15));
  if (res.statusCode == 401 || res.statusCode == 403) {
    throw 'Screener API key rejected (${res.statusCode}). Check Settings.';
  }
  if (res.statusCode != 200) {
    throw 'Screener API error ${res.statusCode}';
  }

  final decoded = jsonDecode(res.body);
  final map = (decoded is Map<String, dynamic> && decoded['data'] is Map<String, dynamic>)
      ? decoded['data'] as Map<String, dynamic>
      : (decoded as Map<String, dynamic>);

  final fallback = fundamentalsFor(stock);
  double numVal(String k, double def) {
    final v = map[k];
    if (v is num) return v.toDouble();
    if (v is String) return double.tryParse(v) ?? def;
    return def;
  }

  final live = StockFundamentals(
    stock: stock,
    companyName: (map['companyName'] as String?) ?? (map['name'] as String?) ?? fallback.companyName,
    sector: (map['sector'] as String?) ?? fallback.sector,
    marketCapCr: numVal('marketCapCr', fallback.marketCapCr),
    pe: numVal('pe', fallback.pe),
    pb: numVal('pb', fallback.pb),
    roe: numVal('roe', fallback.roe),
    roce: numVal('roce', fallback.roce),
    debtToEquity: numVal('debtToEquity', fallback.debtToEquity),
    dividendYield: numVal('dividendYield', fallback.dividendYield),
    eps: numVal('eps', fallback.eps),
    salesGrowthPct: numVal('salesGrowthPct', fallback.salesGrowthPct),
    profitGrowthPct: numVal('profitGrowthPct', fallback.profitGrowthPct),
    promoterHolding: numVal('promoterHolding', fallback.promoterHolding),
    fiiHolding: numVal('fiiHolding', fallback.fiiHolding),
    diiHolding: numVal('diiHolding', fallback.diiHolding),
    healthScore: numVal('healthScore', fallback.healthScore.toDouble()).round().clamp(0, 100),
    history: fallback.history,
  );
  return (live, false);
}
