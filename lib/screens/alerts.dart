import 'package:flutter/material.dart';
import '../data/alerts.dart';
import '../data/upstox.dart';
import '../data/watchlist.dart';
import '../nav.dart';
import '../ui.dart';

class AlertsScreen extends StatefulWidget {
  const AlertsScreen({super.key});
  @override
  State<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends State<AlertsScreen> {
  List<PriceAlert> alerts = [];
  final latestPrices = <String, double>{};
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final token = await readToken();
    final live = token.isNotEmpty;
    final list = await readAlerts();
    final prices = <String, double>{};
    for (final a in list) {
      if (prices.containsKey(a.stock.key)) continue;
      try {
        final candles = live ? await dailyCandles(a.stock) : sampleCandlesFor(a.stock);
        prices[a.stock.key] = candles.last.close;
      } catch (_) {}
    }
    if (!mounted) return;
    setState(() {
      alerts = list;
      latestPrices
        ..clear()
        ..addAll(prices);
      loading = false;
    });
  }

  Future<void> _addAlert() async {
    Stock selected = sampleCatalog.first;
    String cond = 'Above';
    final priceCtrl = TextEditingController(text: '1500');

    final ok = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: card,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(18))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: EdgeInsets.only(left: 16, right: 16, top: 16, bottom: MediaQuery.viewInsetsOf(ctx).bottom + 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('New Price Alert', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: gold)),
              const SizedBox(height: 12),
              DropdownButtonFormField<Stock>(
                initialValue: selected,
                dropdownColor: card,
                decoration: const InputDecoration(labelText: 'Stock', border: OutlineInputBorder(), isDense: true),
                items: [for (final s in sampleCatalog) DropdownMenuItem(value: s, child: Text(s.name))],
                onChanged: (s) {
                  if (s != null) setSheet(() => selected = s);
                },
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: cond,
                      dropdownColor: card,
                      decoration: const InputDecoration(labelText: 'Condition', border: OutlineInputBorder(), isDense: true),
                      items: const [
                        DropdownMenuItem(value: 'Above', child: Text('Above')),
                        DropdownMenuItem(value: 'Below', child: Text('Below')),
                      ],
                      onChanged: (v) {
                        if (v != null) setSheet(() => cond = v);
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: priceCtrl,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(labelText: 'Target (₹)', border: OutlineInputBorder(), isDense: true),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: gold, foregroundColor: bg),
                  onPressed: () => Navigator.pop(ctx, true),
                  child: const Text('Save Alert', style: TextStyle(fontWeight: FontWeight.w800)),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    if (ok == true) {
      final target = double.tryParse(priceCtrl.text.trim()) ?? 0;
      if (target > 0) {
        final next = [
          ...alerts,
          PriceAlert(id: '${DateTime.now().millisecondsSinceEpoch}', stock: selected, condition: cond, targetPrice: target),
        ];
        await saveAlerts(next);
        await _load();
      }
    }
    priceCtrl.dispose();
  }

  Future<void> _delete(PriceAlert a) async {
    final next = [for (final item in alerts) if (item.id != a.id) item];
    await saveAlerts(next);
    await _load();
  }

  bool _isTriggered(PriceAlert a, double? ltp) {
    if (ltp == null) return false;
    return a.condition == 'Above' ? ltp >= a.targetPrice : ltp <= a.targetPrice;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: navBg,
        title: const Text('Price Alerts'),
        actions: [
          IconButton(tooltip: 'Add alert', icon: const Icon(Icons.add_alert), onPressed: _addAlert),
          IconButton(tooltip: 'Check alerts', icon: const Icon(Icons.refresh), onPressed: _load),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: loading
                ? const Center(child: CircularProgressIndicator())
                : ListView(
                    padding: const EdgeInsets.all(12),
                    children: [
                      const Text(
                        'Alerts are saved locally on your device and checked when prices refresh.',
                        style: TextStyle(fontSize: 12, color: gold),
                      ),
                      const SizedBox(height: 10),
                      if (alerts.isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 40),
                          child: Center(child: Text('No alerts yet. Tap + to create one.', style: TextStyle(color: soft))),
                        ),
                      for (final a in alerts) _alertCard(a),
                    ],
                  ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.small(
        backgroundColor: gold,
        foregroundColor: bg,
        tooltip: 'New alert',
        onPressed: _addAlert,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _alertCard(PriceAlert a) {
    final ltp = latestPrices[a.stock.key];
    final hit = _isTriggered(a, ltp);
    final statusColor = hit ? green : gold;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: card,
        shape: RoundedRectangleBorder(
          side: BorderSide(color: hit ? green : line),
          borderRadius: BorderRadius.circular(14),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => openStock(context, a.stock),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Icon(hit ? Icons.notifications_active : Icons.notifications_none, color: statusColor),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(a.stock.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
                      Text(
                        '${a.condition} ₹${a.targetPrice.toStringAsFixed(2)}${ltp != null ? ' • LTP ₹${ltp.toStringAsFixed(2)}' : ''}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 12, color: soft),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(hit ? 'Triggered' : 'Watching', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: statusColor)),
                ),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  tooltip: 'Delete',
                  icon: const Icon(Icons.close, size: 18, color: soft),
                  onPressed: () => _delete(a),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
