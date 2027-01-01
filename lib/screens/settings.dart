import 'package:flutter/material.dart';
import '../data/i18n.dart';
import '../data/profile.dart';
import '../data/screener_api.dart';
import '../data/upstox.dart';
import '../data/watchlist.dart';
import '../nav.dart';
import '../ui.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final token = TextEditingController();
  final screenerUrl = TextEditingController();
  final screenerKey = TextEditingController();
  final nameCtrl = TextEditingController();
  final emailCtrl = TextEditingController();
  final phoneCtrl = TextEditingController();

  UserProfile profile = const UserProfile();
  String status = '';
  String screenerStatus = '';
  bool hasToken = false;
  bool hasScreener = false;
  bool obscureToken = true;
  bool obscureScreenerKey = true;
  bool savingToken = false;
  bool savingScreener = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final t = await readToken();
    final su = await readScreenerUrl();
    final sk = await readScreenerToken();
    final p = await readProfile();
    if (!mounted) return;
    setState(() {
      token.text = t;
      hasToken = t.isNotEmpty;
      screenerUrl.text = su;
      screenerKey.text = sk;
      hasScreener = su.isNotEmpty;
      profile = p;
      nameCtrl.text = p.name;
      emailCtrl.text = p.email;
      phoneCtrl.text = p.phone;
    });
  }

  @override
  void dispose() {
    token.dispose();
    screenerUrl.dispose();
    screenerKey.dispose();
    nameCtrl.dispose();
    emailCtrl.dispose();
    phoneCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveProfile({String? msg}) async {
    final next = profile.copyWith(
      name: nameCtrl.text.trim().isEmpty ? 'Investor' : nameCtrl.text.trim(),
      email: emailCtrl.text.trim(),
      phone: phoneCtrl.text.trim(),
    );
    await saveProfile(next);
    if (!mounted) return;
    setState(() => profile = next);
    if (msg != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    }
  }

  Future<void> _saveToken() async {
    setState(() {
      savingToken = true;
      status = 'Checking Upstox connection...';
    });
    final cleaned = token.text.trim();
    await saveToken(cleaned);
    var result = 'Saved. Connection works.';
    if (cleaned.isEmpty) {
      result = 'Token removed. The app shows sample data.';
    } else {
      try {
        await dailyCloses(reliance);
      } catch (e) {
        result = 'Saved, but the test failed: $e';
      }
    }
    if (!mounted) return;
    setState(() {
      hasToken = cleaned.isNotEmpty;
      savingToken = false;
      status = result;
    });
  }

  Future<void> _clearToken() async {
    token.clear();
    await saveToken('');
    if (!mounted) return;
    setState(() {
      hasToken = false;
      status = 'Token removed. The app shows sample data.';
    });
  }

  Future<void> _saveScreener() async {
    setState(() {
      savingScreener = true;
      screenerStatus = 'Checking Screener API...';
    });
    final u = screenerUrl.text.trim();
    final k = screenerKey.text.trim();
    await saveScreenerConfig(url: u, token: k);
    var result = 'Saved. Fundamentals API connected.';
    if (u.isEmpty) {
      result = 'Screener API removed. Using sample fundamentals.';
    } else {
      try {
        await fetchFundamentals(reliance);
      } catch (e) {
        result = 'Saved, but test failed: $e';
      }
    }
    if (!mounted) return;
    setState(() {
      hasScreener = u.isNotEmpty;
      savingScreener = false;
      screenerStatus = result;
    });
  }

  Future<void> _clearScreener() async {
    screenerUrl.clear();
    screenerKey.clear();
    await saveScreenerConfig(url: '', token: '');
    if (!mounted) return;
    setState(() {
      hasScreener = false;
      screenerStatus = 'Screener API removed. Using sample fundamentals.';
    });
  }

  Future<void> _resetWatchlist() async {
    await saveWatchlist(List.of(defaultWatchlist));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Watchlist reset to default NSE stocks')),
    );
  }

  Widget _section(String title, IconData icon, List<Widget> children) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Material(
          color: card,
          shape: RoundedRectangleBorder(
            side: const BorderSide(color: line),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(icon, size: 20, color: gold),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ...children,
              ],
            ),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final nav = navItems(context);
    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(backgroundColor: navBg, title: const Text('Profile & Settings')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(12),
                    children: [
                      // Profile card
                      _section('Profile', Icons.person_outline, [
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 26,
                              backgroundColor: gold,
                              child: Text(
                                profile.initials,
                                style: const TextStyle(color: bg, fontSize: 18, fontWeight: FontWeight.w900),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(profile.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                                  Text(
                                    '${profile.investorType} investor${profile.email.isNotEmpty ? ' • ${profile.email}' : ''}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontSize: 12.5, color: soft),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: nameCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Full Name',
                            prefixIcon: Icon(Icons.badge_outlined),
                            border: OutlineInputBorder(),
                            isDense: true,
                          ),
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: emailCtrl,
                          keyboardType: TextInputType.emailAddress,
                          decoration: const InputDecoration(
                            labelText: 'Email',
                            prefixIcon: Icon(Icons.email_outlined),
                            border: OutlineInputBorder(),
                            isDense: true,
                          ),
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: phoneCtrl,
                          keyboardType: TextInputType.phone,
                          decoration: const InputDecoration(
                            labelText: 'Phone',
                            prefixIcon: Icon(Icons.phone_outlined),
                            border: OutlineInputBorder(),
                            isDense: true,
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Text('Investor Style', style: TextStyle(fontSize: 12.5, color: soft)),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 8,
                          children: [
                            for (final type in const ['Beginner', 'Swing', 'Long-term'])
                              ChoiceChip(
                                label: Text(type),
                                selected: profile.investorType == type,
                                selectedColor: gold,
                                labelStyle: TextStyle(
                                  color: profile.investorType == type ? bg : Colors.white,
                                  fontWeight: FontWeight.w700,
                                ),
                                onSelected: (_) {
                                  setState(() => profile = profile.copyWith(investorType: type));
                                  _saveProfile();
                                },
                              ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            style: FilledButton.styleFrom(backgroundColor: gold, foregroundColor: bg),
                            onPressed: () => _saveProfile(msg: 'Profile saved'),
                            icon: const Icon(Icons.save_outlined),
                            label: const Text('Save Profile', style: TextStyle(fontWeight: FontWeight.w800)),
                          ),
                        ),
                      ]),

                      // Upstox API Token
                      _section('Upstox Live Data API', Icons.vpn_key_outlined, [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: (hasToken ? green : gold).withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: (hasToken ? green : gold).withValues(alpha: 0.5)),
                              ),
                              child: Text(
                                hasToken ? 'Token saved' : 'Sample mode',
                                style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: hasToken ? green : gold),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: token,
                          obscureText: obscureToken,
                          decoration: InputDecoration(
                            labelText: 'Upstox Analytics Token',
                            border: const OutlineInputBorder(),
                            isDense: true,
                            suffixIcon: IconButton(
                              icon: Icon(obscureToken ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                              onPressed: () => setState(() => obscureToken = !obscureToken),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: FilledButton(
                                onPressed: savingToken ? null : _saveToken,
                                child: Text(savingToken ? 'Testing...' : 'Save and test'),
                              ),
                            ),
                            const SizedBox(width: 8),
                            OutlinedButton(
                              onPressed: hasToken ? _clearToken : null,
                              child: const Text('Clear'),
                            ),
                          ],
                        ),
                        if (status.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text(status, style: const TextStyle(fontSize: 12.5, color: soft)),
                        ],
                      ]),

                      // Screener / Fundamentals API
                      _section('Screener / Fundamentals API', Icons.analytics_outlined, [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: (hasScreener ? green : gold).withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: (hasScreener ? green : gold).withValues(alpha: 0.5)),
                              ),
                              child: Text(
                                hasScreener ? 'API configured' : 'Sample mode',
                                style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: hasScreener ? green : gold),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: screenerUrl,
                          keyboardType: TextInputType.url,
                          decoration: const InputDecoration(
                            labelText: 'Fundamentals API URL',
                            hintText: 'https://your-api.com/fundamentals',
                            border: OutlineInputBorder(),
                            isDense: true,
                          ),
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: screenerKey,
                          obscureText: obscureScreenerKey,
                          decoration: InputDecoration(
                            labelText: 'API Key / Bearer Token (optional)',
                            border: const OutlineInputBorder(),
                            isDense: true,
                            suffixIcon: IconButton(
                              icon: Icon(obscureScreenerKey ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                              onPressed: () => setState(() => obscureScreenerKey = !obscureScreenerKey),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: FilledButton(
                                onPressed: savingScreener ? null : _saveScreener,
                                child: Text(savingScreener ? 'Testing...' : 'Save and test'),
                              ),
                            ),
                            const SizedBox(width: 8),
                            OutlinedButton(
                              onPressed: hasScreener ? _clearScreener : null,
                              child: const Text('Clear'),
                            ),
                          ],
                        ),
                        if (screenerStatus.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text(screenerStatus, style: const TextStyle(fontSize: 12.5, color: soft)),
                        ],
                      ]),

                      // Preferences
                      _section('Preferences', Icons.tune_outlined, [
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Default Weekly chart'),
                          subtitle: const Text('Turn off to open on Daily chart', style: TextStyle(fontSize: 12, color: soft)),
                          value: profile.defaultWeekly,
                          onChanged: (v) {
                            setState(() => profile = profile.copyWith(defaultWeekly: v));
                            _saveProfile();
                          },
                        ),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Default Candlestick mode'),
                          subtitle: const Text('Turn off to open on Line chart', style: TextStyle(fontSize: 12, color: soft)),
                          value: profile.defaultCandle,
                          onChanged: (v) {
                            setState(() => profile = profile.copyWith(defaultCandle: v));
                            _saveProfile();
                          },
                        ),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Price & EMA alerts'),
                          subtitle: const Text('Notify on key trend shifts', style: TextStyle(fontSize: 12, color: soft)),
                          value: profile.alertsEnabled,
                          onChanged: (v) {
                            setState(() => profile = profile.copyWith(alertsEnabled: v));
                            _saveProfile();
                          },
                        ),
                        const SizedBox(height: 8),
                        DropdownButtonFormField<String>(
                          isExpanded: true,
                          initialValue: profile.language,
                          dropdownColor: card,
                          decoration: const InputDecoration(
                            labelText: 'App Language',
                            prefixIcon: Icon(Icons.language_outlined),
                            border: OutlineInputBorder(),
                            isDense: true,
                          ),
                          items: [
                            for (final lang in supportedLanguages)
                              DropdownMenuItem(
                                value: lang.$2,
                                child: Text('${lang.$1} (${lang.$2})', maxLines: 1, overflow: TextOverflow.ellipsis),
                              ),
                          ],
                          onChanged: (v) {
                            if (v == null) return;
                            appLanguage.value = v;
                            setState(() => profile = profile.copyWith(language: v));
                            _saveProfile(msg: 'Language saved: $v');
                          },
                        ),
                      ]),

                      // Quick links & data
                      _section('Tools & Data', Icons.apps_outlined, [
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.school_outlined, color: gold),
                          title: const Text('Jan Nivesh Academy (5 Levels)'),
                          trailing: const Icon(Icons.chevron_right, color: soft),
                          onTap: () => openAcademy(context),
                        ),
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.filter_alt_outlined, color: gold),
                          title: const Text('Stock Screener (Tech & Fund.)'),
                          trailing: const Icon(Icons.chevron_right, color: soft),
                          onTap: () => openScreener(context),
                        ),
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.account_balance_wallet_outlined, color: gold),
                          title: const Text('Portfolio Tracker'),
                          trailing: const Icon(Icons.chevron_right, color: soft),
                          onTap: () => openPortfolio(context),
                        ),
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.star_outline, color: gold),
                          title: const Text('Watchlist & EMA Scanner'),
                          trailing: const Icon(Icons.chevron_right, color: soft),
                          onTap: () => openWatchlist(context),
                        ),
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.notifications_active_outlined, color: gold),
                          title: const Text('Price Alerts'),
                          trailing: const Icon(Icons.chevron_right, color: soft),
                          onTap: () => openAlerts(context),
                        ),
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.calculate_outlined, color: gold),
                          title: const Text('Calculators (SIP / Lumpsum / CAGR)'),
                          trailing: const Icon(Icons.chevron_right, color: soft),
                          onTap: () => openCalculators(context),
                        ),
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.rocket_launch_outlined, color: gold),
                          title: const Text('IPO Tracker (View-Only)'),
                          trailing: const Icon(Icons.chevron_right, color: soft),
                          onTap: () => openIpo(context),
                        ),
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.savings_outlined, color: gold),
                          title: const Text('Mutual Funds (mfapi.in)'),
                          trailing: const Icon(Icons.chevron_right, color: soft),
                          onTap: () => openMutualFunds(context),
                        ),
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.article_outlined, color: gold),
                          title: const Text('Market News'),
                          trailing: const Icon(Icons.chevron_right, color: soft),
                          onTap: () => openNews(context),
                        ),
                        const Divider(color: line),
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.restore, color: soft),
                          title: const Text('Reset Watchlist to defaults'),
                          onTap: _resetWatchlist,
                        ),
                        const ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: Icon(Icons.info_outline, color: soft),
                          title: Text('Jan Nivesh App'),
                          subtitle: Text('Version 1.0.0 • Built with Flutter', style: TextStyle(fontSize: 12, color: soft)),
                        ),
                      ]),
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
                              onTap: i == 4 ? null : nav[i].onTap,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(nav[i].icon, size: 24, color: i == 4 ? gold : soft),
                                      const SizedBox(height: 3),
                                      FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: Text(
                                          nav[i].label,
                                          maxLines: 1,
                                          style: TextStyle(
                                            fontSize: 11.5,
                                            fontWeight: i == 4 ? FontWeight.w700 : FontWeight.w500,
                                            color: i == 4 ? gold : soft,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (i == 4)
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
    );
  }
}
