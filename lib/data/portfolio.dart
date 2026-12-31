import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'upstox.dart';

const _store = FlutterSecureStorage();
const _portfolioKey = 'stoxs_portfolio_v1';

class Holding {
  const Holding({
    required this.stock,
    required this.qty,
    required this.avgBuyPrice,
    required this.buyDate,
    this.notes = '',
  });

  final Stock stock;
  final double qty;
  final double avgBuyPrice;
  final String buyDate;
  final String notes;

  double get invested => qty * avgBuyPrice;

  Map<String, dynamic> toJson() => {
        'stock': stock.toJson(),
        'qty': qty,
        'avgBuyPrice': avgBuyPrice,
        'buyDate': buyDate,
        'notes': notes,
      };

  factory Holding.fromJson(Map<String, dynamic> j) => Holding(
        stock: Stock.fromJson(j['stock'] as Map<String, dynamic>),
        qty: (j['qty'] as num).toDouble(),
        avgBuyPrice: (j['avgBuyPrice'] as num).toDouble(),
        buyDate: (j['buyDate'] as String?) ?? '',
        notes: (j['notes'] as String?) ?? '',
      );
}

const defaultHoldings = <Holding>[
  Holding(
    stock: Stock('RELIANCE', 'NSE_EQ|INE002A01018'),
    qty: 20,
    avgBuyPrice: 1380.00,
    buyDate: '2026-06-15',
    notes: 'Core long-term holding',
  ),
  Holding(
    stock: Stock('TCS', 'NSE_EQ|INE467B01029'),
    qty: 8,
    avgBuyPrice: 3820.00,
    buyDate: '2026-08-04',
    notes: 'IT sector pick',
  ),
  Holding(
    stock: Stock('HDFCBANK', 'NSE_EQ|INE040A01034'),
    qty: 15,
    avgBuyPrice: 1790.00,
    buyDate: '2026-09-12',
    notes: 'Banking leader',
  ),
];

Future<List<Holding>> readHoldings() async {
  try {
    final raw = await _store.read(key: _portfolioKey);
    if (raw == null || raw.isEmpty) return List.of(defaultHoldings);
    final list = jsonDecode(raw) as List;
    return [for (final item in list) Holding.fromJson(item as Map<String, dynamic>)];
  } catch (_) {
    return List.of(defaultHoldings);
  }
}

Future<void> saveHoldings(List<Holding> holdings) => _store.write(
      key: _portfolioKey,
      value: jsonEncode([for (final h in holdings) h.toJson()]),
    );
