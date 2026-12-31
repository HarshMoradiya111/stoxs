import 'package:flutter/material.dart';
import 'screens/live.dart';
import 'screens/settings.dart';
import 'screens/overview.dart';
import 'ui.dart';

void openOverview(BuildContext c) => Navigator.push(c, MaterialPageRoute(builder: (_) => const OverviewScreen()));
void openChart(BuildContext c) => Navigator.push(c, MaterialPageRoute(builder: (_) => const LiveEma()));
void goHome(BuildContext c) => Navigator.popUntil(c, (r) => r.isFirst);

List<NavItem> navItems(BuildContext c) => [
      NavItem(Icons.home_rounded, 'Home', () => goHome(c)),
      const NavItem(Icons.star_border_rounded, 'Watchlist'),
      NavItem(Icons.bar_chart_rounded, 'Portfolio', () => openChart(c)),
      const NavItem(Icons.article_outlined, 'News'),
      NavItem(Icons.grid_view_rounded, 'More', () => Navigator.push(c, MaterialPageRoute(builder: (_) => const SettingsScreen()))),
    ];
