import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stoxs/screens/alerts.dart';
import 'package:stoxs/screens/calculators.dart';
import 'package:stoxs/screens/chart.dart';
import 'package:stoxs/screens/ipo.dart';
import 'package:stoxs/screens/live.dart';
import 'package:stoxs/screens/home.dart';
import 'package:stoxs/screens/mutual_funds.dart';
import 'package:stoxs/screens/news.dart';
import 'package:stoxs/screens/overview.dart';
import 'package:stoxs/screens/portfolio.dart';
import 'package:stoxs/screens/research.dart';
import 'package:stoxs/screens/screener.dart';
import 'package:stoxs/screens/settings.dart';
import 'package:stoxs/screens/watchlist.dart';

void main() {
  const screens = <String, Widget>{
    'home': HomeScreen(),
    'chart': ChartScreen(),
    'overview': OverviewScreen(),
    'ema': LiveEma(),
    'watchlist': WatchlistScreen(),
    'news': NewsScreen(),
    'settings': SettingsScreen(),
    'mutual_funds': MutualFundsScreen(),
    'portfolio': PortfolioScreen(),
    'screener': ScreenerScreen(),
    'research': ResearchScreen(),
    'calculators': CalculatorsScreen(),
    'ipo': IpoScreen(),
    'alerts': AlertsScreen(),
  };
  const sizes = <String, (Size, double)>{
    'small phone 320x568': (Size(640, 1136), 2),
    'android phone 360x800': (Size(1080, 2400), 3),
    'iphone 390x844': (Size(1170, 2532), 3),
    'large phone 430x932': (Size(1290, 2796), 3),
    'tablet 768x1024': (Size(1536, 2048), 2),
    'landscape 844x390': (Size(2532, 1170), 3),
  };

  for (final e in screens.entries) {
    for (final s in sizes.entries) {
      testWidgets('${e.key} builds on ${s.key}', (t) async {
        t.view.physicalSize = s.value.$1;
        t.view.devicePixelRatio = s.value.$2;
        addTearDown(t.view.reset);
        await t.pumpWidget(MaterialApp(theme: ThemeData.dark(), home: e.value));
        await t.pump();
        expect(t.takeException(), isNull);
      });
    }
  }
}
