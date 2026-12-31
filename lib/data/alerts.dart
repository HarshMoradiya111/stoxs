import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'upstox.dart';

const _store = FlutterSecureStorage();
const _alertsKey = 'stoxs_alerts_v1';

class PriceAlert {
  const PriceAlert({
    required this.id,
    required this.stock,
    required this.condition, // 'Above' | 'Below'
    required this.targetPrice,
    this.active = true,
  });

  final String id;
  final Stock stock;
  final String condition;
  final double targetPrice;
  final bool active;

  Map<String, dynamic> toJson() => {
        'id': id,
        'stock': stock.toJson(),
        'condition': condition,
        'targetPrice': targetPrice,
        'active': active,
      };

  factory PriceAlert.fromJson(Map<String, dynamic> j) => PriceAlert(
        id: j['id'] as String,
        stock: Stock.fromJson(j['stock'] as Map<String, dynamic>),
        condition: (j['condition'] as String?) ?? 'Above',
        targetPrice: (j['targetPrice'] as num).toDouble(),
        active: (j['active'] as bool?) ?? true,
      );
}

const defaultAlerts = <PriceAlert>[
  PriceAlert(id: '1', stock: Stock('RELIANCE', 'NSE_EQ|INE002A01018'), condition: 'Above', targetPrice: 1540),
  PriceAlert(id: '2', stock: Stock('TCS', 'NSE_EQ|INE467B01029'), condition: 'Below', targetPrice: 3900),
];

Future<List<PriceAlert>> readAlerts() async {
  try {
    final raw = await _store.read(key: _alertsKey);
    if (raw == null || raw.isEmpty) return List.of(defaultAlerts);
    final list = jsonDecode(raw) as List;
    return [for (final item in list) PriceAlert.fromJson(item as Map<String, dynamic>)];
  } catch (_) {
    return List.of(defaultAlerts);
  }
}

Future<void> saveAlerts(List<PriceAlert> alerts) => _store.write(
      key: _alertsKey,
      value: jsonEncode([for (final a in alerts) a.toJson()]),
    );
