import 'package:flutter/material.dart';
import '../data/upstox.dart';
import '../ui.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final token = TextEditingController();
  String status = '';

  @override
  void initState() {
    super.initState();
    readToken().then((t) {
      if (mounted) token.text = t;
    });
  }

  @override
  void dispose() {
    token.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => status = 'Checking...');
    await saveToken(token.text);
    var result = 'Saved. Connection works.';
    if (token.text.trim().isEmpty) {
      result = 'Token removed. The app shows sample data.';
    } else {
      try {
        await dailyCloses(reliance);
      } catch (e) {
        result = 'Saved, but the test failed: $e';
      }
    }
    if (mounted) setState(() => status = result);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: bg,
        appBar: AppBar(backgroundColor: navBg, title: const Text('Settings')),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          TextField(
            controller: token,
            obscureText: true,
            decoration: const InputDecoration(labelText: 'Upstox Analytics Token', border: OutlineInputBorder()),
          ),
          const SizedBox(height: 12),
          FilledButton(onPressed: _save, child: const Text('Save and test')),
          const SizedBox(height: 12),
          Text(status),
        ]),
      );
}
