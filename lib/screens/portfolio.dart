import 'package:flutter/material.dart';
import '../data/fundamentals.dart';
import '../data/portfolio.dart';
import '../data/upstox.dart';
import '../data/watchlist.dart';
import '../nav.dart';
import '../ui.dart';

class _ValuedHolding {
  const _ValuedHolding(this.holding, this.currentPrice, this.dayChangePct, this.sector);
  final Holding holding;
  final double currentPrice;
  final double dayChangePct;
  final String sector;

  double get currentValue => holding.qty * currentPrice;
  double get pnl => currentValue - holding.invested;
  double get pnlPct => holding.invested == 0 ? 0 : pnl / holding.invested * 100;
  double get dayPnl => currentValue * (dayChangePct / 100);
}

class PortfolioScreen extends StatefulWidget {
  const PortfolioScreen({super.key});
  @override
  State<PortfolioScreen> createState() => _PortfolioScreenState();
}

class _PortfolioScreenState extends State<PortfolioScreen> {
  List<Holding> holdings = [];
  List<_ValuedHolding> valued = [];
  bool loading = true;
  bool liveMode = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final token = await readToken();
    final list = await readHoldings();
    final live = token.isNotEmpty;
    final out = <_ValuedHolding>[];

    for (final h in list) {
      double price = h.avgBuyPrice;
      double dayPct = 0;
      try {
        final candles = live ? await dailyCandles(h.stock) : sampleCandlesFor(h.stock);
        price = candles.last.close;
        final prev = candles.length > 1 ? candles[candles.length - 2].close : price;
        dayPct = prev == 0 ? 0 : (price - prev) / prev * 100;
      } catch (_) {}
      out.add(_ValuedHolding(h, price, dayPct, fundamentalsFor(h.stock).sector));
    }

    if (!mounted) return;
    setState(() {
      holdings = list;
      valued = out;
      liveMode = live;
      loading = false;
    });
  }

  Future<void> _openEditor({Holding? existing}) async {
    Stock selectedStock = existing?.stock ?? sampleCatalog.first;
    final qtyCtrl = TextEditingController(text: existing?.qty.toStringAsFixed(0) ?? '10');
    final avgCtrl = TextEditingController(text: existing?.avgBuyPrice.toStringAsFixed(2) ?? '1000');
    final noteCtrl = TextEditingController(text: existing?.notes ?? '');

    final saved = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: card,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(18))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 16,
            bottom: MediaQuery.viewInsetsOf(ctx).bottom + 16,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  existing == null ? 'Add Holding (Track-Only)' : 'Edit ${existing.stock.name}',
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: gold),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<Stock>(
                  initialValue: sampleCatalog.contains(selectedStock) ? selectedStock : sampleCatalog.first,
                  dropdownColor: card,
                  decoration: const InputDecoration(labelText: 'NSE Stock', border: OutlineInputBorder(), isDense: true),
                  items: [
                    for (final s in sampleCatalog)
                      DropdownMenuItem(value: s, child: Text(s.name)),
                  ],
                  onChanged: existing == null
                      ? (s) {
                          if (s != null) setSheet(() => selectedStock = s);
                        }
                      : null,
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: qtyCtrl,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: const InputDecoration(labelText: 'Quantity', border: OutlineInputBorder(), isDense: true),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: avgCtrl,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: const InputDecoration(labelText: 'Avg Buy (₹)', border: OutlineInputBorder(), isDense: true),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: noteCtrl,
                  decoration: const InputDecoration(labelText: 'Notes (optional)', border: OutlineInputBorder(), isDense: true),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    style: FilledButton.styleFrom(backgroundColor: gold, foregroundColor: bg),
                    onPressed: () => Navigator.pop(ctx, true),
                    child: Text(existing == null ? 'Add to Portfolio' : 'Save Changes', style: const TextStyle(fontWeight: FontWeight.w800)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (saved == true) {
      final q = double.tryParse(qtyCtrl.text.trim()) ?? 0;
      final avg = double.tryParse(avgCtrl.text.trim()) ?? 0;
      if (q > 0 && avg > 0) {
        final next = List<Holding>.of(holdings);
        final item = Holding(
          stock: selectedStock,
          qty: q,
          avgBuyPrice: avg,
          buyDate: existing?.buyDate ?? DateTime.now().toIso8601String().substring(0, 10),
          notes: noteCtrl.text.trim(),
        );
        final idx = next.indexWhere((h) => h.stock.key == selectedStock.key);
        if (idx >= 0) {
          next[idx] = item;
        } else {
          next.add(item);
        }
        await saveHoldings(next);
        await _load();
      }
    }
    qtyCtrl.dispose();
    avgCtrl.dispose();
    noteCtrl.dispose();
  }

  Future<void> _deleteHolding(Holding h) async {
    final next = [for (final item in holdings) if (item.stock.key != h.stock.key) item];
    await saveHoldings(next);
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final totalInvested = valued.fold<double>(0, (a, v) => a + v.holding.invested);
    final totalCurrent = valued.fold<double>(0, (a, v) => a + v.currentValue);
    final totalPnl = totalCurrent - totalInvested;
    final totalPnlPct = totalInvested == 0 ? 0.0 : totalPnl / totalInvested * 100;
    final totalDayPnl = valued.fold<double>(0, (a, v) => a + v.dayPnl);

    // Sector allocation map
    final sectorTotals = <String, double>{};
    for (final v in valued) {
      sectorTotals[v.sector] = (sectorTotals[v.sector] ?? 0) + v.currentValue;
    }
    final sectorEntries = sectorTotals.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    const sectorColors = [gold, Color(0xFF3B9BFF), green, Color(0xFFBA68C8), Color(0xFFFF7043)];

    final nav = navItems(context);

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: navBg,
        title: const Text('Portfolio Tracker'),
        actions: [
          IconButton(tooltip: 'Add holding', icon: const Icon(Icons.add), onPressed: () => _openEditor()),
          IconButton(tooltip: 'Refresh prices', icon: const Icon(Icons.refresh), onPressed: _load),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Column(
              children: [
                Expanded(
                  child: loading
                      ? const Center(child: CircularProgressIndicator())
                      : ListView(
                          padding: const EdgeInsets.all(12),
                          children: [
                            // Summary card
                            Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: card,
                                border: Border.all(color: line),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Text(
                                        liveMode ? 'LIVE VALUATION' : 'TRACK-ONLY · SAMPLE PRICES',
                                        style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: liveMode ? green : gold),
                                      ),
                                      const Spacer(),
                                      Text('${valued.length} holdings', style: const TextStyle(fontSize: 11.5, color: soft)),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    '₹${totalCurrent.toStringAsFixed(2)}',
                                    style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900),
                                  ),
                                  const SizedBox(height: 10),
                                  Row(
                                    children: [
                                      _metric('Invested', '₹${totalInvested.toStringAsFixed(0)}', Colors.white),
                                      _metric(
                                        'Total P&L',
                                        '${totalPnl >= 0 ? '+' : ''}₹${totalPnl.toStringAsFixed(0)} (${totalPnlPct.toStringAsFixed(1)}%)',
                                        totalPnl >= 0 ? green : red,
                                      ),
                                      _metric(
                                        'Day P&L',
                                        '${totalDayPnl >= 0 ? '+' : ''}₹${totalDayPnl.toStringAsFixed(0)}',
                                        totalDayPnl >= 0 ? green : red,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 12),

                            // Sector Allocation bar
                            if (sectorEntries.isNotEmpty && totalCurrent > 0) ...[
                              Container(
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: card,
                                  border: Border.all(color: line),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('Sector Allocation', style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800, color: gold)),
                                    const SizedBox(height: 10),
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(6),
                                      child: SizedBox(
                                        height: 12,
                                        child: Row(
                                          children: [
                                            for (var i = 0; i < sectorEntries.length; i++)
                                              Expanded(
                                                flex: ((sectorEntries[i].value / totalCurrent) * 1000).round().clamp(1, 1000),
                                                child: ColoredBox(color: sectorColors[i % sectorColors.length]),
                                              ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    Wrap(
                                      spacing: 12,
                                      runSpacing: 6,
                                      children: [
                                        for (var i = 0; i < sectorEntries.length; i++)
                                          Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              CircleAvatar(radius: 4.5, backgroundColor: sectorColors[i % sectorColors.length]),
                                              const SizedBox(width: 5),
                                              Text(
                                                '${sectorEntries[i].key} ${(sectorEntries[i].value / totalCurrent * 100).toStringAsFixed(1)}%',
                                                style: const TextStyle(fontSize: 11.5, color: soft),
                                              ),
                                            ],
                                          ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 12),
                            ],

                            // Holdings list
                            if (valued.isEmpty)
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 40),
                                child: Center(child: Text('No holdings added yet. Tap + to track a stock.', style: TextStyle(color: soft))),
                              ),
                            for (final v in valued) _holdingCard(v),
                          ],
                        ),
                ),
                Material(
                  color: navBg,
                  child: SizedBox(
                    height: 62,
                    child: Row(
                      children: [
                        for (var i = 0; i < nav.length; i++)
                          Expanded(
                            child: InkWell(
                              onTap: i == 2 ? null : nav[i].onTap,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(nav[i].icon, size: 24, color: i == 2 ? gold : soft),
                                      const SizedBox(height: 3),
                                      FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: Text(
                                          nav[i].label,
                                          maxLines: 1,
                                          style: TextStyle(
                                            fontSize: 11.5,
                                            fontWeight: i == 2 ? FontWeight.w700 : FontWeight.w500,
                                            color: i == 2 ? gold : soft,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (i == 2)
                                    const Positioned(
                                      bottom: 4,
                                      left: 14,
                                      right: 14,
                                      child: SizedBox(height: 2.5, child: ColoredBox(color: gold)),
                                    ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.small(
        backgroundColor: gold,
        foregroundColor: bg,
        tooltip: 'Add holding',
        onPressed: () => _openEditor(),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _metric(String label, String value, Color color) => Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(fontSize: 11, color: soft)),
            const SizedBox(height: 2),
            Text(value, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: color)),
          ],
        ),
      );

  Widget _holdingCard(_ValuedHolding v) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Material(
          color: card,
          shape: RoundedRectangleBorder(
            side: const BorderSide(color: line),
            borderRadius: BorderRadius.circular(14),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () => openStock(context, v.holding.stock),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(v.holding.stock.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                      ),
                      Text(
                        '${v.pnl >= 0 ? '+' : ''}₹${v.pnl.toStringAsFixed(0)} (${v.pnlPct.toStringAsFixed(1)}%)',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: v.pnl >= 0 ? green : red),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${v.holding.qty.toStringAsFixed(0)} qty • Avg ₹${v.holding.avgBuyPrice.toStringAsFixed(2)} • LTP ₹${v.currentPrice.toStringAsFixed(2)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 11.5, color: soft),
                        ),
                      ),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        tooltip: 'Edit',
                        icon: const Icon(Icons.edit_outlined, size: 17, color: soft),
                        onPressed: () => _openEditor(existing: v.holding),
                      ),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        tooltip: 'Delete',
                        icon: const Icon(Icons.delete_outline, size: 17, color: red),
                        onPressed: () => _deleteHolding(v.holding),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      );
}
