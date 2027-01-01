import 'package:flutter/material.dart';
import '../data/upstox.dart';
import '../nav.dart';
import '../ui.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int moverTab = 0; // 0 = Top Gainers, 1 = Top Losers, 2 = Most Active

  List<Widget> _index(double x, String name, String value, String change) => [
        box(x, 265, 478, 156),
        tx(x + 33, 280, 220, name, 27, color: soft, weight: FontWeight.w600),
        tx(x + 33, 315, 270, value, 46, weight: FontWeight.w800),
        ic(x + 30, 378, 32, Icons.arrow_drop_up, green),
        tx(x + 68, 378, 280, change, 26, color: green, weight: FontWeight.w700),
        spark(x + 308, 288, 148, 82),
      ];

  List<Widget> _metal(double x, String asset, String name, String price, String unit, String change, Color tint) => [
        box(x, 444, 480, 133, border: tint.withOpacity(.6), gradient: LinearGradient(colors: [tint.withOpacity(.18), card])),
        img(x + 9, 458, 188, 110, asset),
        tx(x + 228, 455, 220, name, 26, color: tint, weight: FontWeight.w700),
        tx(x + 228, 489, 180, price, 34, weight: FontWeight.w800),
        tx(x + 228 + (unit == '/10g' ? 150 : 180), 500, 60, unit, 22, color: soft),
        ic(x + 222, 537, 32, Icons.arrow_drop_up, green),
        tx(x + 260, 538, 200, change, 23, color: green, weight: FontWeight.w700),
      ];

  Widget _pill(double x, double y, double w, String label) => at(
      x, y, w, 50,
      DecoratedBox(
        decoration: BoxDecoration(color: const Color(0xFF071228), border: Border.all(color: gold, width: 2), borderRadius: BorderRadius.circular(25)),
        child: Center(child: Text('$label  →', style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w700, color: Colors.white))),
      ));

  @override
  Widget build(BuildContext context) {
    const moverLists = [
      [
        ('TCS', '₹ 4,058.60', '+2.98%', Color(0xFF1E63C6), 'tcs', true, Stock('TCS', 'NSE_EQ|INE467B01029')),
        ('RELIANCE', '₹ 1,492.30', '+2.76%', Color(0xFFB23A30), 'RIL', true, Stock('RELIANCE', 'NSE_EQ|INE002A01018')),
        ('HDFCBANK', '₹ 1,940.20', '+2.31%', Color(0xFFD32F2F), '+', true, Stock('HDFCBANK', 'NSE_EQ|INE040A01034')),
      ],
      [
        ('WIPRO', '₹ 298.80', '-1.45%', Color(0xFF6A1B9A), 'W', false, Stock('WIPRO', 'NSE_EQ|INE075A01022')),
        ('TATAMOTORS', '₹ 792.40', '-1.12%', Color(0xFF283593), 'TM', false, Stock('TATAMOTORS', 'NSE_EQ|INE155A01022')),
        ('ITC', '₹ 478.20', '-0.68%', Color(0xFF00695C), 'ITC', false, Stock('ITC', 'NSE_EQ|INE154A01025')),
      ],
      [
        ('RELIANCE', '₹ 1,492.30', '+2.76%', Color(0xFFB23A30), 'RIL', true, Stock('RELIANCE', 'NSE_EQ|INE002A01018')),
        ('SBIN', '₹ 842.50', '+1.42%', Color(0xFF1565C0), 'SBI', true, Stock('SBIN', 'NSE_EQ|INE062A01020')),
        ('INFY', '₹ 1,875.40', '+0.94%', Color(0xFF0277BD), 'INF', true, Stock('INFY', 'NSE_EQ|INE009A01021')),
      ],
    ];
    final movers = moverLists[moverTab];
    const sectors = [
      (Icons.account_balance, 'Banking', '+1.24%', green, Color(0xFF42A5F5)),
      (Icons.computer, 'IT', '+1.67%', green, Color(0xFF42A5F5)),
      (Icons.medication, 'Pharma', '+0.89%', green, Color(0xFFFFB74D)),
      (Icons.directions_car, 'Auto', '-0.42%', red, Color(0xFF42A5F5)),
    ];
    return ScaledPage(
      width: 600,
      height: 2037,
      selected: 0,
      nav: navItems(context),
      body: homePhone([
        img(645, 85, 255, 177, 'bull'),
        ic(28, 90, 52, Icons.menu),
        hit(16, 76, 76, 80, () => openSettings(context)),
        img(105, 66, 127, 124, 'logo'),
        at(246, 93, 2, 76, const ColoredBox(color: soft)),
        at(278, 92, 370, 66, const FittedBox(
          child: Text.rich(TextSpan(style: TextStyle(fontSize: 52, fontWeight: FontWeight.w800, color: Colors.white), children: [
            TextSpan(text: 'JAN '),
            TextSpan(text: 'NIVESH', style: TextStyle(color: gold)),
          ])),
        )),
        tx(280, 157, 370, 'Invest Smart... Grow Together...', 24, italic: true),
        ic(942, 90, 52, Icons.notifications_none),
        badge(975, 85),
        hit(926, 76, 80, 80, () => openNews(context)),

        ..._index(24, 'NIFTY 50', '25,450.20', '+125.40 (+0.49%)'),
        hit(24, 265, 478, 156, () => openWatchlist(context)),
        ..._index(522, 'SENSEX', '83,320.75', '+392.10 (+0.47%)'),
        hit(522, 265, 478, 156, () => openWatchlist(context)),
        ..._metal(22, 'gold', 'GOLD (24K)', '₹ 12,248', '/10g', '+87 (+0.72%)', gold),
        hit(22, 444, 480, 133, () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Gold (24K) uses sample data in this build')))),
        ..._metal(521, 'silver', 'SILVER', '₹ 1,54,200', '/kg', '+1,320 (+0.87%)', const Color(0xFFC9CED8)),
        hit(521, 444, 480, 133, () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Silver uses sample data in this build')))),

        box(20, 596, 465, 280),
        at(
          22,
          598,
          208,
          276,
          ClipRRect(
            borderRadius: const BorderRadius.horizontal(left: Radius.circular(16)),
            child: Transform.scale(
              scale: 1.36,
              alignment: Alignment.topLeft,
              child: Image.asset('assets/building.png', fit: BoxFit.cover, alignment: Alignment.topCenter),
            ),
          ),
        ),
        box(46, 606, 62, 34, color: const Color(0xDDDDE3EC), radius: 8),
        tx(46, 606, 62, 'IPO', 24, color: bg, weight: FontWeight.w800, align: TextAlign.center),
        tx(260, 612, 200, 'IPO', 70, weight: FontWeight.w900),
        tx(261, 697, 210, 'Upcoming IPO', 25),
        tx(261, 735, 210, 'Tata Capital', 30, color: gold, weight: FontWeight.w700),
        ic(261, 783, 22, Icons.calendar_month, soft),
        tx(292, 779, 180, 'Dec 29 – 31, 2026', 21, color: soft),
        _pill(242, 815, 228, 'View Details'),
        hit(242, 815, 228, 50, () => openIpo(context)),

        box(501, 596, 504, 280, border: const Color(0xFF2F5F66)),
        img(842, 610, 143, 252, 'jar'),
        ic(540, 620, 92, Icons.bar_chart_rounded, gold),
        ic(575, 608, 58, Icons.trending_up, gold),
        tx(640, 628, 170, 'Mutual', 36, weight: FontWeight.w800, align: TextAlign.center),
        tx(640, 668, 170, 'Funds', 36, weight: FontWeight.w800, align: TextAlign.center),
        tx(547, 723, 270, 'Build Wealth', 25),
        tx(547, 755, 270, 'with SIP', 25),
        _pill(610, 814, 266, 'Explore Funds'),
        hit(610, 814, 266, 50, () => openMutualFunds(context)),

        box(20, 894, 985, 219),
        ic(46, 903, 50, Icons.newspaper),
        tx(134, 909, 300, 'Stock News', 30, weight: FontWeight.w700),
        tx(820, 911, 165, 'View All →', 23, color: gold, align: TextAlign.right),
        hit(790, 898, 200, 62, () => openNews(context)),
        img(27, 962, 222, 143, 'bse'),
        for (final (i, s) in ['Sensex ends higher for', '3rd day, Nifty closes', 'above 25,450'].indexed) tx(273, 971 + i * 31, 305, s, 24),
        ic(273, 1075, 22, Icons.access_time, soft),
        tx(305, 1073, 270, '1 hour ago • Business Today', 19, color: soft),
        at(593, 962, 2, 140, const ColoredBox(color: line)),
        img(632, 963, 136, 133, 'rbi', fit: BoxFit.contain),
        for (final (i, s) in ['RBI keeps repo', 'rate unchanged', 'at 5.50%'].indexed) tx(792, 971 + i * 31, 200, s, 24),
        ic(790, 1075, 22, Icons.access_time, soft),
        tx(820, 1073, 160, '2 hours ago • ET', 19, color: soft),

        box(20, 1130, 516, 238),
        ic(38, 1138, 44, Icons.bar_chart_rounded, gold),
        tx(103, 1143, 260, 'Market Movers', 26, weight: FontWeight.w700),
        tx(380, 1144, 138, 'View All →', 21, color: gold, align: TextAlign.right),
        hit(370, 1132, 158, 48, () => openWatchlist(context)),
        box(34, 1187, 160, 36, color: moverTab == 0 ? gold : const Color(0xFF17264A), border: moverTab == 0 ? gold : line, onTap: () => setState(() => moverTab = 0)),
        box(203, 1187, 148, 36, color: moverTab == 1 ? gold : const Color(0xFF17264A), border: moverTab == 1 ? gold : line, onTap: () => setState(() => moverTab = 1)),
        box(358, 1187, 153, 36, color: moverTab == 2 ? gold : const Color(0xFF17264A), border: moverTab == 2 ? gold : line, onTap: () => setState(() => moverTab = 2)),
        tx(34, 1191, 160, 'Top Gainers', 20, color: moverTab == 0 ? bg : Colors.white, weight: FontWeight.w700, align: TextAlign.center),
        tx(203, 1191, 148, 'Top Losers', 20, color: moverTab == 1 ? bg : Colors.white, weight: moverTab == 1 ? FontWeight.w700 : FontWeight.w500, align: TextAlign.center),
        tx(358, 1191, 153, 'Most Active', 20, color: moverTab == 2 ? bg : Colors.white, weight: moverTab == 2 ? FontWeight.w700 : FontWeight.w500, align: TextAlign.center),
        for (final (i, m) in movers.indexed) ...[
          box(36, 1237 + i * 43, 42, 34, color: m.$4, border: m.$4, radius: 9),
          tx(36, 1240 + i * 43, 42, m.$5, 17, weight: FontWeight.w900, align: TextAlign.center),
          tx(103, 1239 + i * 43, 150, m.$1, 22),
          tx(250, 1239 + i * 43, 136, m.$2, 22, align: TextAlign.right),
          ic(410, 1238 + i * 43, 28, m.$6 ? Icons.arrow_drop_up : Icons.arrow_drop_down, m.$6 ? green : red),
          tx(438, 1239 + i * 43, 80, m.$3, 22, color: m.$6 ? green : red, weight: FontWeight.w700),
          hit(34, 1233 + i * 43, 488, 43, () => openStock(context, m.$7)),
        ],

        box(552, 1130, 453, 238),
        ic(570, 1140, 42, Icons.pie_chart, gold),
        tx(636, 1145, 230, 'Sector Performance', 23, weight: FontWeight.w700),
        tx(860, 1145, 128, 'View All →', 20, color: gold, align: TextAlign.right),
        hit(848, 1134, 148, 46, () => openScreener(context)),
        for (final (i, s) in sectors.indexed) ...[
          ic(578, 1192 + i * 43, 36, s.$1, s.$5),
          tx(642, 1196 + i * 43, 120, s.$2, 21),
          tx(768, 1196 + i * 43, 100, s.$3, 22, color: s.$4, weight: FontWeight.w700),
          spark(886, 1192 + i * 43, 104, 36, s.$4),
        ],
      ]),
    );
  }
}

List<Widget> homePhone(List<Widget> a) {
  Widget p(double l, double t, double w, double h, double x, double y, double nw) => piece(a, Rect.fromLTWH(l, t, w, h), x, y, nw);
  return [
    p(0, 60, 1024, 202, 0, 0, 600),
    p(24, 265, 478, 156, 6, 124, 290), p(522, 265, 478, 156, 304, 124, 290),
    p(22, 444, 480, 133, 6, 227, 290), p(521, 444, 480, 133, 304, 227, 290),
    p(20, 596, 465, 280, 6, 318, 588), p(501, 596, 504, 280, 6, 682, 588),
    box(6, 1019, 588, 412),
    p(30, 898, 320, 62, 12, 1024, 300), p(790, 898, 200, 62, 415, 1024, 170),
    p(24, 960, 562, 150, 12, 1090, 576), p(622, 960, 372, 150, 12, 1254, 420),
    p(20, 1130, 516, 238, 6, 1441, 588), p(552, 1130, 453, 238, 6, 1722, 588),
  ];
}
