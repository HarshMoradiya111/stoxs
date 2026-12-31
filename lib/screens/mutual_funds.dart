import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../ui.dart';

class _FundScheme {
  const _FundScheme(this.code, this.name, {this.nav, this.date});
  final String code;
  final String name;
  final String? nav;
  final String? date;
}

const _popularFunds = <_FundScheme>[
  _FundScheme('122639', 'Parag Parikh Flexi Cap Fund - Direct Plan - Growth', nav: '88.42', date: 'Sample'),
  _FundScheme('118989', 'HDFC Mid-Cap Opportunities Fund - Direct Plan - Growth', nav: '204.15', date: 'Sample'),
  _FundScheme('119598', 'SBI Bluechip Fund - Direct Plan - Growth', nav: '96.70', date: 'Sample'),
  _FundScheme('118778', 'Nippon India Small Cap Fund - Direct Plan - Growth', nav: '182.34', date: 'Sample'),
  _FundScheme('120503', 'Axis Nifty 50 Index Fund - Direct Plan - Growth', nav: '15.88', date: 'Sample'),
];

class MutualFundsScreen extends StatefulWidget {
  const MutualFundsScreen({super.key});
  @override
  State<MutualFundsScreen> createState() => _MutualFundsScreenState();
}

class _MutualFundsScreenState extends State<MutualFundsScreen> {
  final searchCtrl = TextEditingController();
  List<_FundScheme> funds = List.of(_popularFunds);
  bool loading = false;
  String? note = 'Tap a fund to load latest live NAV from mfapi.in';

  @override
  void dispose() {
    searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _search(String q) async {
    final query = q.trim();
    if (query.isEmpty) {
      setState(() {
        funds = List.of(_popularFunds);
        note = 'Showing popular funds';
      });
      return;
    }
    setState(() {
      loading = true;
      note = null;
    });
    try {
      final res = await http
          .get(Uri.https('api.mfapi.in', '/mf/search', {'q': query}))
          .timeout(const Duration(seconds: 12));
      if (res.statusCode != 200) throw 'HTTP ${res.statusCode}';
      final list = jsonDecode(res.body) as List;
      if (!mounted) return;
      setState(() {
        funds = [
          for (final item in list.take(25))
            _FundScheme('${item['schemeCode']}', '${item['schemeName']}'),
        ];
        note = funds.isEmpty ? 'No mutual funds matched "$query"' : '${funds.length} results from mfapi.in';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        note = 'Live lookup unavailable ($e). Showing matching sample funds.';
        funds = _popularFunds
            .where((f) => f.name.toLowerCase().contains(query.toLowerCase()))
            .toList();
      });
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> _showFundDetail(_FundScheme fund) async {
    showModalBottomSheet(
      context: context,
      backgroundColor: card,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(18))),
      builder: (_) => _FundDetailSheet(fund: fund),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(backgroundColor: navBg, title: const Text('Mutual Funds')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.all(12),
              children: [
                TextField(
                  controller: searchCtrl,
                  textInputAction: TextInputAction.search,
                  onSubmitted: _search,
                  decoration: InputDecoration(
                    hintText: 'Search funds (e.g. Parag Parikh, Nifty 50)',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.arrow_forward),
                      onPressed: () => _search(searchCtrl.text),
                    ),
                    border: const OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 8),
                if (loading) const LinearProgressIndicator(),
                if (note != null) ...[
                  const SizedBox(height: 4),
                  Text(note!, style: const TextStyle(fontSize: 12, color: gold)),
                ],
                const SizedBox(height: 10),
                for (final f in funds)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Material(
                      color: card,
                      shape: RoundedRectangleBorder(
                        side: const BorderSide(color: line),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: ListTile(
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        title: Text(f.name, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                        subtitle: Text(
                          f.nav != null ? 'NAV ₹${f.nav} (${f.date}) • Code ${f.code}' : 'Scheme code: ${f.code}',
                          style: const TextStyle(fontSize: 12, color: soft),
                        ),
                        trailing: const Icon(Icons.chevron_right, color: gold),
                        onTap: () => _showFundDetail(f),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FundDetailSheet extends StatefulWidget {
  const _FundDetailSheet({required this.fund});
  final _FundScheme fund;
  @override
  State<_FundDetailSheet> createState() => _FundDetailSheetState();
}

class _FundDetailSheetState extends State<_FundDetailSheet> {
  String? nav;
  String? date;
  String? house;
  String? category;
  String? error;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  Future<void> _fetch() async {
    try {
      final res = await http
          .get(Uri.parse('https://api.mfapi.in/mf/${widget.fund.code}/latest'))
          .timeout(const Duration(seconds: 12));
      if (res.statusCode != 200) throw 'HTTP ${res.statusCode}';
      final json = jsonDecode(res.body) as Map<String, dynamic>;
      final meta = json['meta'] as Map<String, dynamic>?;
      final data = json['data'] as List?;
      final first = (data != null && data.isNotEmpty) ? data.first as Map<String, dynamic> : null;
      if (!mounted) return;
      setState(() {
        house = meta?['fund_house'] as String?;
        category = meta?['scheme_category'] as String?;
        nav = first?['nav'] as String?;
        date = first?['date'] as String?;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        error = 'Could not fetch live NAV ($e)';
        loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(widget.fund.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
          const SizedBox(height: 12),
          if (loading)
            const Center(child: Padding(padding: EdgeInsets.all(16), child: CircularProgressIndicator()))
          else if (error != null)
            Text(error!, style: const TextStyle(color: red))
          else ...[
            Text('Latest NAV: ₹${nav ?? '-'}', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: green)),
            const SizedBox(height: 4),
            Text('As of: ${date ?? '-'}', style: const TextStyle(color: soft)),
            if (house != null) Text('Fund House: $house', style: const TextStyle(color: soft)),
            if (category != null) Text('Category: $category', style: const TextStyle(color: soft)),
          ],
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}
