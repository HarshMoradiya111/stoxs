import 'package:flutter/material.dart';
import '../data/upstox.dart';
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
  late Future<(List<DateTime>, List<double>, bool)> data = _load();

  Future<(List<DateTime>, List<double>, bool)> _load() async {
    if ((await readToken()).isEmpty) {
      final closes = sampleDaily();
      final dates = <DateTime>[];
      for (var d = DateTime.now(); dates.length < closes.length; d = d.subtract(const Duration(days: 1))) {
        if (d.weekday <= 5) dates.add(d);
      }
      return (dates.reversed.toList(), closes, true);
    }
    final (dates, closes) = await dailyCloses(stock);
    return (dates, closes, false);
  }

  void _reload() => setState(() => data = _load());

  Future<void> _search() async {
    final picked = await showSearch<Stock?>(context: context, delegate: StockSearch());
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
        final (dates, closes, sample) = snap.data!;
        return EmaScreen(dates: dates, daily: closes, name: sample ? 'SAMPLE' : stock.name, sample: sample, actions: actions);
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
