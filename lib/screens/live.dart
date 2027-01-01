import 'package:flutter/material.dart';
import '../data/profile.dart';
import '../data/upstox.dart';
import '../data/watchlist.dart';
import '../nav.dart';
import 'ema.dart';
import 'settings.dart';

/// Loads real candles when a token is saved, otherwise sample data.
class LiveEma extends StatefulWidget {
  const LiveEma({super.key, this.stock = reliance});
  final Stock stock;
  @override
  State<LiveEma> createState() => _LiveEmaState();
}

class _LiveEmaState extends State<LiveEma> {
  late Stock stock = widget.stock;
  bool saved = false;
  late Future<(List<Candle>, bool, UserProfile)> data = _load();

  @override
  void initState() {
    super.initState();
    _syncWatchlist();
  }

  Future<void> _syncWatchlist() async {
    final yes = await isInWatchlist(stock);
    if (mounted) setState(() => saved = yes);
  }

  Future<(List<Candle>, bool, UserProfile)> _load() async {
    final profile = await readProfile();
    if ((await readToken()).isEmpty) {
      return (sampleCandlesFor(stock), true, profile);
    }
    final candles = await dailyCandles(stock);
    return (candles, false, profile);
  }

  void _reload() {
    _syncWatchlist();
    setState(() => data = _load());
  }

  Future<void> _toggleWatchlist() async {
    final nowSaved = await toggleWatchlist(stock);
    if (!mounted) return;
    setState(() => saved = nowSaved);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(nowSaved ? '${stock.name} added to Watchlist' : '${stock.name} removed from Watchlist')),
    );
  }

  Future<void> _search() async {
    final token = await readToken();
    if (!mounted) return;
    final picked = await showSearch<Stock?>(
      context: context,
      delegate: token.isNotEmpty ? StockSearch() : _DemoStockSearch(),
    );
    if (picked != null) {
      stock = picked;
      _reload();
    }
  }

  Future<void> _settings() async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen()));
    if (mounted) _reload();
  }

  @override
  Widget build(BuildContext context) {
    final actions = [
      IconButton(
        tooltip: 'TradingView Chart',
        icon: const Icon(Icons.public, size: 20),
        onPressed: () => openTradingView(context, stock),
      ),
      IconButton(
        tooltip: 'Fundamentals & Research',
        icon: const Icon(Icons.analytics_outlined),
        onPressed: () => openResearch(context, stock),
      ),
      IconButton(
        tooltip: saved ? 'Remove from Watchlist' : 'Add to Watchlist',
        icon: Icon(saved ? Icons.star : Icons.star_border, color: saved ? Colors.amber : null),
        onPressed: _toggleWatchlist,
      ),
      IconButton(icon: const Icon(Icons.search), onPressed: _search),
      IconButton(icon: const Icon(Icons.refresh), onPressed: _reload),
      IconButton(icon: const Icon(Icons.settings), onPressed: _settings),
    ];
    return FutureBuilder(
      future: data,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        if (snap.hasError) {
          return Scaffold(
            appBar: AppBar(title: Text(stock.name), actions: actions),
            body: Center(child: Padding(padding: const EdgeInsets.all(24), child: Text('${snap.error}', textAlign: TextAlign.center))),
          );
        }
        final (candles, sample, profile) = snap.data!;
        final dates = [for (final c in candles) c.date];
        final closes = [for (final c in candles) c.close];
        return EmaScreen(
          dates: dates,
          daily: closes,
          candles: candles,
          stock: stock,
          name: sample ? '${stock.name} (SAMPLE)' : stock.name,
          sample: sample,
          actions: actions,
          initialWeekly: profile.defaultWeekly,
          initialCandle: profile.defaultCandle,
        );
      },
    );
  }
}

class StockSearch extends SearchDelegate<Stock?> {
  @override
  List<Widget> buildActions(BuildContext context) => [IconButton(icon: const Icon(Icons.clear), onPressed: () => query = '')];
  @override
  Widget buildLeading(BuildContext context) => BackButton(onPressed: () => close(context, null));
  @override
  Widget buildSuggestions(BuildContext context) => const Center(child: Text('Type a company name and press search'));
  @override
  Widget buildResults(BuildContext context) => FutureBuilder<List<Stock>>(
        future: searchStocks(query),
        builder: (context, snap) {
          if (snap.hasError) return Center(child: Text('${snap.error}'));
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          return ListView(children: [for (final s in snap.data!) ListTile(title: Text(s.name), onTap: () => close(context, s))]);
        },
      );
}

class _DemoStockSearch extends SearchDelegate<Stock?> {
  @override
  List<Widget> buildActions(BuildContext context) => [IconButton(icon: const Icon(Icons.clear), onPressed: () => query = '')];
  @override
  Widget buildLeading(BuildContext context) => BackButton(onPressed: () => close(context, null));
  @override
  Widget buildSuggestions(BuildContext context) => _list(context);
  @override
  Widget buildResults(BuildContext context) => _list(context);

  Widget _list(BuildContext context) {
    final q = query.trim().toUpperCase();
    final hits = q.isEmpty ? sampleCatalog : sampleCatalog.where((s) => s.name.contains(q)).toList();
    return ListView(children: [
      for (final s in hits) ListTile(title: Text(s.name), onTap: () => close(context, s)),
    ]);
  }
}
