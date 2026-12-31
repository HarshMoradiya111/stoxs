import 'package:flutter/material.dart';
import '../data/upstox.dart';
import '../data/watchlist.dart';
import '../nav.dart';
import '../ui.dart';
import 'ema.dart';
import 'live.dart';
import 'settings.dart';

class _ScanResult {
  const _ScanResult({
    required this.price,
    required this.dayChangePct,
    required this.verdict,
    required this.verdictColor,
    required this.aboveFlags,
    required this.ema200Pct,
    required this.sample,
  });
  final double price, dayChangePct, ema200Pct;
  final String verdict;
  final Color verdictColor;
  final List<bool> aboveFlags; // [20, 50, 100, 200]
  final bool sample;
}

class WatchlistScreen extends StatefulWidget {
  const WatchlistScreen({super.key});
  @override
  State<WatchlistScreen> createState() => _WatchlistScreenState();
}

class _WatchlistScreenState extends State<WatchlistScreen> {
  Map<String, List<Stock>> watchlists = {};
  String activeList = 'Favourites';
  List<Stock> get stocks => watchlists[activeList] ?? const [];
  final results = <String, _ScanResult>{};
  final errors = <String, String>{};
  bool loading = true;
  bool scanning = false;
  bool hasToken = false;
  String filter = 'All';

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final token = await readToken();
    final all = await readAllWatchlists();
    if (!mounted) return;
    setState(() {
      hasToken = token.isNotEmpty;
      watchlists = all;
      if (!watchlists.containsKey(activeList)) {
        activeList = watchlists.keys.first;
      }
      loading = false;
    });
    await _scanAll();
  }

  Future<void> _createWatchlist() async {
    final ctrl = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: card,
        title: const Text('New Watchlist', style: TextStyle(color: gold)),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'e.g. Banking, Breakout', border: OutlineInputBorder(), isDense: true),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: gold, foregroundColor: bg),
            onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
            child: const Text('Create'),
          ),
        ],
      ),
    );
    ctrl.dispose();
    if (name == null || name.isEmpty || watchlists.containsKey(name)) return;
    final next = {...watchlists, name: <Stock>[]};
    await saveAllWatchlists(next);
    if (!mounted) return;
    setState(() {
      watchlists = next;
      activeList = name;
    });
  }

  Future<void> _scanAll() async {
    if (stocks.isEmpty || scanning) return;
    final token = await readToken();
    final live = token.isNotEmpty;
    if (!mounted) return;
    setState(() {
      hasToken = live;
      scanning = true;
      errors.clear();
    });

    for (final s in List.of(stocks)) {
      try {
        final candles = live ? await dailyCandles(s) : sampleCandlesFor(s);
        final closes = [for (final c in candles) c.close];
        final price = closes.last;
        final prev = closes.length > 1 ? closes[closes.length - 2] : price;
        final dayPct = prev == 0 ? 0.0 : (price - prev) / prev * 100;

        final vals = <double?>[for (final n in lengths) ema(closes, n).last];
        final ready = vals.every((v) => v != null);
        final flags = [for (final v in vals) v != null && price > v];

        var verdict = 'Short history';
        var color = soft;
        var ema200Pct = 0.0;
        if (ready) {
          final v = [for (final x in vals) x!];
          final above = v.where((e) => price > e).length;
          final up = v[0] > v[1] && v[1] > v[2] && v[2] > v[3];
          final down = v[0] < v[1] && v[1] < v[2] && v[2] < v[3];
          ema200Pct = v[3] == 0 ? 0 : (price - v[3]) / v[3] * 100;
          if (above == 4 && up) {
            verdict = 'Strong uptrend';
            color = green;
          } else if (above == 0 && down) {
            verdict = 'Strong downtrend';
            color = red;
          } else {
            verdict = 'Mixed trend';
            color = gold;
          }
        }

        if (!mounted) return;
        setState(() {
          results[s.key] = _ScanResult(
            price: price,
            dayChangePct: dayPct,
            verdict: verdict,
            verdictColor: color,
            aboveFlags: flags,
            ema200Pct: ema200Pct,
            sample: !live,
          );
        });
      } catch (e) {
        if (!mounted) return;
        setState(() => errors[s.key] = '$e');
      }
    }

    if (mounted) setState(() => scanning = false);
  }

  Future<void> _addStock() async {
    final picked = await showSearch<Stock?>(
      context: context,
      delegate: hasToken ? StockSearch() : _SampleStockSearch(),
    );
    if (picked == null) return;
    if (stocks.any((s) => s.key == picked.key)) return;
    final nextList = [...stocks, picked];
    final nextMap = {...watchlists, activeList: nextList};
    await saveAllWatchlists(nextMap);
    if (!mounted) return;
    setState(() => watchlists = nextMap);
    await _scanAll();
  }

  Future<void> _removeStock(Stock s) async {
    final nextList = [for (final item in stocks) if (item.key != s.key) item];
    final nextMap = {...watchlists, activeList: nextList};
    await saveAllWatchlists(nextMap);
    if (!mounted) return;
    setState(() {
      watchlists = nextMap;
      results.remove(s.key);
      errors.remove(s.key);
    });
  }

  @override
  Widget build(BuildContext context) {
    final filtered = stocks.where((s) {
      if (filter == 'All') return true;
      final r = results[s.key];
      if (r == null) return false;
      if (filter == 'Uptrend') return r.verdict == 'Strong uptrend';
      if (filter == 'Downtrend') return r.verdict == 'Strong downtrend';
      return r.verdict == 'Mixed trend';
    }).toList();

    final upCount = results.values.where((r) => r.verdict == 'Strong uptrend').length;
    final mixCount = results.values.where((r) => r.verdict == 'Mixed trend').length;
    final downCount = results.values.where((r) => r.verdict == 'Strong downtrend').length;
    final nav = navItems(context);

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: navBg,
        title: const Text('Watchlist & EMA Scanner'),
        actions: [
          IconButton(tooltip: 'Add stock', icon: const Icon(Icons.add), onPressed: _addStock),
          IconButton(tooltip: 'Scan all EMAs', icon: const Icon(Icons.refresh), onPressed: _scanAll),
          IconButton(
            tooltip: 'Settings',
            icon: const Icon(Icons.settings),
            onPressed: () async {
              await Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen()));
              if (mounted) _init();
            },
          ),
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
                            // Multiple named watchlists bar
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: [
                                  for (final name in watchlists.keys)
                                    Padding(
                                      padding: const EdgeInsets.only(right: 6),
                                      child: ChoiceChip(
                                        label: Text(name),
                                        selected: activeList == name,
                                        selectedColor: gold,
                                        visualDensity: VisualDensity.compact,
                                        labelStyle: TextStyle(
                                          color: activeList == name ? bg : Colors.white,
                                          fontWeight: FontWeight.w700,
                                          fontSize: 12,
                                        ),
                                        onSelected: (_) {
                                          setState(() => activeList = name);
                                          _scanAll();
                                        },
                                      ),
                                    ),
                                  ActionChip(
                                    avatar: const Icon(Icons.add, size: 16, color: gold),
                                    label: const Text('New List', style: TextStyle(fontSize: 12, color: gold)),
                                    visualDensity: VisualDensity.compact,
                                    onPressed: _createWatchlist,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 8),
                            // Status banner
                            Container(
                              padding: const EdgeInsets.all(12),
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
                                      Icon(hasToken ? Icons.cloud_done : Icons.info_outline, size: 18, color: hasToken ? green : gold),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          hasToken ? 'Live Upstox scanner' : 'Sample data · Add Upstox token in More',
                                          style: TextStyle(fontSize: 12.5, color: hasToken ? green : gold, fontWeight: FontWeight.w600),
                                        ),
                                      ),
                                      if (scanning)
                                        const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2)),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  Row(
                                    children: [
                                      _statPill('Uptrend', upCount, green),
                                      const SizedBox(width: 8),
                                      _statPill('Mixed', mixCount, gold),
                                      const SizedBox(width: 8),
                                      _statPill('Downtrend', downCount, red),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 8,
                              children: [
                                for (final f in const ['All', 'Uptrend', 'Mixed', 'Downtrend'])
                                  ChoiceChip(
                                    label: Text(f),
                                    selected: filter == f,
                                    selectedColor: gold,
                                    labelStyle: TextStyle(
                                      color: filter == f ? bg : Colors.white,
                                      fontWeight: FontWeight.w700,
                                    ),
                                    onSelected: (_) => setState(() => filter = f),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            if (filtered.isEmpty)
                              Padding(
                                padding: const EdgeInsets.symmetric(vertical: 40),
                                child: Center(
                                  child: Text(
                                    stocks.isEmpty ? 'No stocks saved yet. Tap + to add.' : 'No stocks match "$filter".',
                                    style: const TextStyle(color: soft),
                                  ),
                                ),
                              ),
                            for (final s in filtered) _stockCard(s, results[s.key], errors[s.key]),
                          ],
                        ),
                ),
                _ResponsiveBottomBar(nav: nav, selected: 1),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.small(
        backgroundColor: gold,
        foregroundColor: bg,
        tooltip: 'Add NSE stock',
        onPressed: _addStock,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _statPill(String label, int count, Color color) => Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: color.withValues(alpha: 0.45)),
          ),
          child: Column(
            children: [
              Text('$count', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: color)),
              Text(label, style: const TextStyle(fontSize: 11, color: soft)),
            ],
          ),
        ),
      );

  Widget _stockCard(Stock s, _ScanResult? r, String? err) => Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: card,
          border: Border.all(color: line),
          borderRadius: BorderRadius.circular(14),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () async {
            await Navigator.push(context, MaterialPageRoute(builder: (_) => LiveEma(stock: s)));
            if (mounted) _init();
          },
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(s.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                    ),
                    if (r != null) ...[
                      Text('₹${r.price.toStringAsFixed(2)}', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                      const SizedBox(width: 8),
                      Text(
                        '${r.dayChangePct >= 0 ? '+' : ''}${r.dayChangePct.toStringAsFixed(2)}%',
                        style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: r.dayChangePct >= 0 ? green : red),
                      ),
                    ],
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      tooltip: 'Remove',
                      icon: const Icon(Icons.close, size: 18, color: soft),
                      onPressed: () => _removeStock(s),
                    ),
                  ],
                ),
                if (err != null)
                  Text(err, style: const TextStyle(fontSize: 12, color: red))
                else if (r == null)
                  const Text('Scanning...', style: TextStyle(fontSize: 12, color: soft))
                else ...[
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: r.verdictColor.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: r.verdictColor.withValues(alpha: 0.5)),
                        ),
                        child: Text(
                          r.verdict,
                          style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: r.verdictColor),
                        ),
                      ),
                      for (var i = 0; i < lengths.length; i++)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                          decoration: BoxDecoration(
                            color: bg,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: (r.aboveFlags[i] ? green : red).withValues(alpha: 0.5)),
                          ),
                          child: Text(
                            '${lengths[i]}',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: r.aboveFlags[i] ? green : red,
                            ),
                          ),
                        ),
                      Text(
                        'vs 200: ${r.ema200Pct >= 0 ? '+' : ''}${r.ema200Pct.toStringAsFixed(1)}%',
                        style: TextStyle(fontSize: 11.5, color: r.ema200Pct >= 0 ? green : red),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      );
}

class _SampleStockSearch extends SearchDelegate<Stock?> {
  @override
  List<Widget> buildActions(BuildContext context) => [IconButton(icon: const Icon(Icons.clear), onPressed: () => query = '')];
  @override
  Widget buildLeading(BuildContext context) => BackButton(onPressed: () => close(context, null));
  @override
  Widget buildSuggestions(BuildContext context) => _buildList(context);
  @override
  Widget buildResults(BuildContext context) => _buildList(context);

  Widget _buildList(BuildContext context) {
    final q = query.trim().toUpperCase();
    final hits = q.isEmpty ? sampleCatalog : sampleCatalog.where((s) => s.name.contains(q)).toList();
    return ListView(
      children: [
        const ListTile(
          dense: true,
          title: Text('Sample NSE stocks (add Upstox token in More for full search)', style: TextStyle(color: gold, fontSize: 12)),
        ),
        for (final s in hits)
          ListTile(
            title: Text(s.name),
            subtitle: Text(s.key, style: const TextStyle(fontSize: 11, color: soft)),
            onTap: () => close(context, s),
          ),
      ],
    );
  }
}

class _ResponsiveBottomBar extends StatelessWidget {
  const _ResponsiveBottomBar({required this.nav, required this.selected});
  final List<NavItem> nav;
  final int selected;

  @override
  Widget build(BuildContext context) => Material(
        color: navBg,
        child: SizedBox(
          height: 62,
          child: Row(
            children: [
              for (var i = 0; i < nav.length; i++)
                Expanded(
                  child: InkWell(
                    onTap: i == selected ? null : nav[i].onTap,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(nav[i].icon, size: 24, color: i == selected ? gold : soft),
                            const SizedBox(height: 3),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                nav[i].label,
                                maxLines: 1,
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: i == selected ? FontWeight.w700 : FontWeight.w500,
                                  color: i == selected ? gold : soft,
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (i == selected)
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
      );
}
