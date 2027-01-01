import 'package:flutter/material.dart';
import '../data/i18n.dart';
import '../data/upstox.dart';
import 'screens/academy.dart';
import 'screens/alerts.dart';
import 'screens/calculators.dart';
import 'screens/ipo.dart';
import 'screens/live.dart';
import 'screens/mutual_funds.dart';
import 'screens/news.dart';
import 'screens/overview.dart';
import 'screens/portfolio.dart';
import 'screens/research.dart';
import 'screens/screener.dart';
import 'screens/settings.dart';
import 'screens/tradingview_chart.dart';
import 'screens/watchlist.dart';
import 'ui.dart';

void openOverview(BuildContext c) => Navigator.push(c, MaterialPageRoute(builder: (_) => const OverviewScreen()));
void openChart(BuildContext c) => Navigator.push(c, MaterialPageRoute(builder: (_) => const LiveEma()));
void openStock(BuildContext c, Stock s) => Navigator.push(c, MaterialPageRoute(builder: (_) => LiveEma(stock: s)));
void openResearch(BuildContext c, Stock s) => Navigator.push(c, MaterialPageRoute(builder: (_) => ResearchScreen(stock: s)));
void openTradingView(BuildContext c, Stock s) => Navigator.push(c, MaterialPageRoute(builder: (_) => TradingViewChartScreen(stock: s)));
void openAcademy(BuildContext c) => Navigator.push(c, MaterialPageRoute(builder: (_) => const AcademyScreen()));
void openWatchlist(BuildContext c) => Navigator.push(c, MaterialPageRoute(builder: (_) => const WatchlistScreen()));
void openPortfolio(BuildContext c) => Navigator.push(c, MaterialPageRoute(builder: (_) => const PortfolioScreen()));
void openScreener(BuildContext c) => Navigator.push(c, MaterialPageRoute(builder: (_) => const ScreenerScreen()));
void openAlerts(BuildContext c) => Navigator.push(c, MaterialPageRoute(builder: (_) => const AlertsScreen()));
void openCalculators(BuildContext c) => Navigator.push(c, MaterialPageRoute(builder: (_) => const CalculatorsScreen()));
void openIpo(BuildContext c) => Navigator.push(c, MaterialPageRoute(builder: (_) => const IpoScreen()));
void openNews(BuildContext c) => Navigator.push(c, MaterialPageRoute(builder: (_) => const NewsScreen()));
void openSettings(BuildContext c) => Navigator.push(c, MaterialPageRoute(builder: (_) => const SettingsScreen()));
void openMutualFunds(BuildContext c) => Navigator.push(c, MaterialPageRoute(builder: (_) => const MutualFundsScreen()));
void goHome(BuildContext c) => Navigator.popUntil(c, (r) => r.isFirst);

List<NavItem> navItems(BuildContext c) {
  final lang = appLanguage.value;
  return [
    NavItem(Icons.home_rounded, tr(lang, 'home'), () => goHome(c)),
    NavItem(Icons.star_border_rounded, tr(lang, 'watchlist'), () => openWatchlist(c)),
    NavItem(Icons.account_balance_wallet_outlined, tr(lang, 'portfolio'), () => openPortfolio(c)),
    NavItem(Icons.article_outlined, tr(lang, 'news'), () => openNews(c)),
    NavItem(Icons.grid_view_rounded, tr(lang, 'more'), () => openSettings(c)),
  ];
}
