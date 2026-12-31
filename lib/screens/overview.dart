import 'package:flutter/material.dart';
import '../nav.dart';
import '../ui.dart';
import 'stock_header.dart';

const _about = {
  'Hindi': ['Reliance Industries Limited (RIL) भारत की सबसे बड़ी', 'कंपनियों में से एक है, जो पेट्रोलियम, रसायन, रिटेल, डिजिटल', 'और टेलीकॉम जैसे कई क्षेत्रों में कार्य करती है।'],
  'English': ['Reliance Industries Limited (RIL) is one of the largest', 'companies in India, working across petroleum, chemicals,', 'retail, digital services and telecom.'],
  'Gujarati': ['Reliance Industries Limited (RIL) ભારતની સૌથી મોટી', 'કંપનીઓમાંની એક છે, જે પેટ્રોલિયમ, રસાયણ, રિટેલ, ડિજિટલ', 'અને ટેલિકોમ જેવા અનેક ક્ષેત્રોમાં કાર્ય કરે છે।'],
};

const _languages = [
  ('हिन्दी', 'Hindi'), ('English', 'English'), ('ગુજરાતી', 'Gujarati'),
  ('मराठी', 'Marathi'), ('বাংলা', 'Bengali'), ('தமிழ்', 'Tamil'),
  ('తెలుగు', 'Telugu'), ('ಕನ್ನಡ', 'Kannada'), ('മലയാളം', 'Malayalam'),
  ('ਪੰਜਾਬੀ', 'Punjabi'), ('ଓଡ଼ିଆ', 'Odia'), ('اردو', 'Urdu'),
];

class OverviewScreen extends StatefulWidget {
  const OverviewScreen({super.key});
  @override
  State<OverviewScreen> createState() => _OverviewScreenState();
}

class _OverviewScreenState extends State<OverviewScreen> {
  String lang = 'Hindi';

  @override
  Widget build(BuildContext context) {
    const tabs = [
      (Icons.info, 'Overview', 16.0, 211.0),
      (Icons.description, 'Results', 241.0, 186.0),
      (Icons.newspaper, 'Financials', 441.0, 204.0),
      (Icons.work, 'Projects', 659.0, 183.0),
      (Icons.insights, 'News', 856.0, 157.0),
      (Icons.show_chart, 'Chart', 1027.0, 168.0),
    ];
    const results = [
      ('Revenue', '₹2,48,399 Cr', '+6.1%', true),
      ('Net Profit', '₹18,165 Cr', '+5.3%', true),
      ('EPS', '₹27.34', '+5.2%', true),
      ('Net Debt', '₹1,23,000 Cr', '-1.8%', false),
    ];
    const years = [
      ('2021', '₹6.48L Cr', '₹12.14K Cr', 72.0, 48.0),
      ('2022', '₹7.18L Cr', '₹14.73K Cr', 72.0, 54.0),
      ('2023', '₹8.36L Cr', '₹16.66K Cr', 80.0, 64.0),
      ('2024', '₹9.36L Cr', '₹17.84K Cr', 86.0, 70.0),
      ('2025', '₹10.12L Cr', '₹18.17K Cr', 92.0, 72.0),
    ];
    const health = [('Profit Growth', 'Strong'), ('Sales Growth', 'Strong'), ('Debt Position', 'Healthy'), ('Cash Flow', 'Positive'), ('Order Book', 'Growing')];

    return ScaledPage(
      width: 600,
      height: 2272,
      selected: 0,
      nav: navItems(context),
      body: overviewPhone([
        ic(28, 58, 44, Icons.menu),
        hit(12, 42, 76, 72, () => openSettings(context)),
        ...brandBar(158),
        ic(1068, 60, 42, Icons.notifications_none),
        badge(1094, 52),
        hit(1054, 42, 72, 72, () => openNews(context)),
        ic(1146, 60, 42, Icons.search),
        hit(1132, 42, 72, 72, () => openChart(context)),

        box(16, 112, 1179, 143),
        img(48, 130, 106, 108, 'reliance'),
        tx(194, 128, 250, 'Reliance', 36, weight: FontWeight.w800),
        tx(194, 171, 260, 'Industries Limited', 30, weight: FontWeight.w700),
        tx(194, 212, 195, 'NSE : RELIANCE', 23),
        ic(394, 218, 24, Icons.verified, const Color(0xFF2196F3)),
        at(473, 128, 2, 112, const ColoredBox(color: line)),
        tx(500, 128, 360, '₹1,492.30', 56, weight: FontWeight.w800, align: TextAlign.center),
        ic(520, 203, 36, Icons.arrow_drop_up, green),
        tx(564, 200, 290, '+41.15 (+2.84%)', 32, color: green, weight: FontWeight.w700),
        at(898, 128, 2, 112, const ColoredBox(color: line)),
        for (final (i, r) in const [('High', '₹1,505.20'), ('Low', '₹1,463.50'), ('Volume', '3.18 Cr')].indexed) ...[
          tx(956, 132 + i * 36, 100, r.$1, 23),
          tx(1058, 132 + i * 36, 125, r.$2, 23),
        ],

        for (final (i, t) in tabs.indexed) ...[
          box(
            t.$3,
            266,
            t.$4,
            55,
            color: i == 0 ? gold : card,
            border: i == 0 ? gold : line,
            onTap: () {
              if (i == 4) {
                openNews(context);
              } else if (i == 5) {
                openChart(context);
              } else if (i != 0) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('${t.$2} section is shown below (sample data)')),
                );
              }
            },
          ),
          at(t.$3, 266, t.$4, 55, IgnorePointer(child: FittedBox(fit: BoxFit.scaleDown, child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(t.$1, size: 28, color: i == 0 ? bg : Colors.white),
            const SizedBox(width: 12),
            Text(t.$2, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: i == 0 ? bg : Colors.white)),
          ])))),
        ],

        box(16, 336, 704, 168),
        ic(44, 350, 34, Icons.apartment),
        tx(107, 350, 300, 'Company Overview', 29, weight: FontWeight.w700),
        box(550, 346, 158, 40, radius: 20, onTap: () {
          showModalBottomSheet(
            context: context,
            backgroundColor: card,
            shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(18))),
            builder: (_) => const Padding(
              padding: EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Reliance Industries Ltd (NSE: RELIANCE)', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: gold)),
                  SizedBox(height: 8),
                  Text('Sector: Oil & Gas, Retail, Telecom & Digital Services', style: TextStyle(color: Colors.white)),
                  Text('Headquarters: Mumbai, India', style: TextStyle(color: soft)),
                  Text('Market Cap: ₹18.54 L Cr (sample)', style: TextStyle(color: soft)),
                  SizedBox(height: 8),
                  Text('Tap Open Chart to analyze live EMA trends using your Upstox token.', style: TextStyle(fontSize: 12, color: gold)),
                ],
              ),
            ),
          );
        }),
        tx(550, 353, 158, 'More Details →', 19, align: TextAlign.center),
        for (final (i, s) in (_about[lang] ?? _about['English']!).indexed) tx(53, 399 + i * 29, 655, s, 22),

        box(16, 517, 704, 185),
        ic(42, 524, 38, Icons.bar_chart_rounded, gold),
        tx(104, 526, 340, 'Latest Quarterly Results', 26, weight: FontWeight.w700),
        for (final (i, r) in results.indexed) ...[
          tx(50, 569 + i * 33, 150, r.$1, 22),
          tx(221, 569 + i * 33, 140, r.$2, 22),
          ic(366, 567 + i * 33, 30, r.$4 ? Icons.arrow_drop_up : Icons.arrow_drop_down, r.$4 ? green : red),
          tx(397, 569 + i * 33, 70, r.$3, 21, color: r.$4 ? green : red, weight: FontWeight.w700),
        ],
        at(489, 545, 2, 148, const ColoredBox(color: line)),
        box(582, 524, 124, 36, color: const Color(0xFF0F4D2C), border: const Color(0xFF1F8F4E)),
        tx(582, 528, 124, 'Q2 FY26', 22, weight: FontWeight.w800, align: TextAlign.center),
        box(517, 568, 190, 128, color: const Color(0xFF102A5C)),
        ic(594, 578, 36, Icons.calendar_month),
        tx(517, 617, 190, 'Next Result Date', 20, align: TextAlign.center),
        tx(517, 642, 190, '29 Jan 2027', 23, weight: FontWeight.w800, align: TextAlign.center),
        tx(517, 669, 190, '(Q3 FY26)', 19, align: TextAlign.center),

        box(737, 336, 458, 366),
        ic(758, 346, 34, Icons.language),
        tx(812, 347, 320, 'Select Your Language', 24, weight: FontWeight.w700),
        ic(1148, 346, 36, Icons.arrow_drop_down),
        for (final (i, l) in _languages.indexed)
          at(745 + (i % 3) * 150, 390 + (i ~/ 3) * 78, 141, 70, GestureDetector(
            onTap: () => setState(() => lang = l.$2),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(color: card, borderRadius: BorderRadius.circular(14), border: Border.all(color: lang == l.$2 ? gold : line, width: lang == l.$2 ? 3 : 2)),
              child: Row(children: [
                Text(l.$2 == 'English' ? '🇬🇧' : '🇮🇳', style: const TextStyle(fontSize: 26)),
                const SizedBox(width: 6),
                Expanded(child: FittedBox(fit: BoxFit.scaleDown, child: Column(children: [
                  Text(l.$1, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
                  Text(l.$2, style: const TextStyle(fontSize: 16)),
                ]))),
              ]),
            ),
          )),

        box(16, 715, 710, 218),
        ic(40, 724, 36, Icons.bar_chart_rounded, gold),
        tx(97, 725, 330, 'Last 5 Years Profit & Loss', 25, weight: FontWeight.w700),
        at(498, 733, 16, 16, const CircleAvatar(backgroundColor: Color(0xFF2196F3))),
        tx(522, 729, 80, 'Revenue', 19),
        at(615, 733, 16, 16, const CircleAvatar(backgroundColor: green)),
        tx(638, 729, 60, 'Profit', 19),
        for (final (i, v) in years.indexed) ...[
          tx(40 + i * 138, 870 - v.$4, 75, v.$2, 16, weight: FontWeight.w700),
          at(48 + i * 138, 896 - v.$4, 39, v.$4, const ColoredBox(color: Color(0xFF1E88E5))),
          tx(94 + i * 138, 894 - v.$5 - 22, 70, v.$3, 15, weight: FontWeight.w700),
          at(96 + i * 138, 896 - v.$5, 38, v.$5, const ColoredBox(color: Color(0xFF2ECC55))),
          tx(48 + i * 138, 902, 86, v.$1, 18, align: TextAlign.center),
        ],
        at(30, 896, 680, 2, const ColoredBox(color: line)),

        box(739, 715, 456, 218),
        ic(761, 724, 32, Icons.verified_user, green),
        tx(815, 725, 320, 'Company Health Report', 26, weight: FontWeight.w700),
        at(768, 776, 130, 130, const CircularProgressIndicator(value: .87, strokeWidth: 12, color: green, backgroundColor: line)),
        tx(768, 818, 130, '87%', 36, weight: FontWeight.w800, align: TextAlign.center),
        tx(768, 906, 130, 'Strong', 20, weight: FontWeight.w700, align: TextAlign.center),
        for (final (i, h) in health.indexed) ...[
          ic(938, 774 + i * 31, 23, Icons.check_circle, green),
          tx(975, 773 + i * 31, 125, h.$1, 19),
          tx(1100, 773 + i * 31, 82, h.$2, 19, color: green, weight: FontWeight.w700, align: TextAlign.right),
        ],

        box(16, 946, 602, 158),
        ic(36, 950, 42, Icons.handshake, gold),
        tx(111, 953, 320, 'Company Projects & Orders', 24, weight: FontWeight.w700),
        tx(490, 956, 110, 'View All →', 19, color: gold, align: TextAlign.right),
        hit(480, 948, 126, 36, () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Showing latest project update (sample data)')))),
        img(31, 992, 206, 106, 'refinery'),
        for (final (i, s) in const ['New Petrochemical Project', 'Value : ₹52,000 Cr', 'Expected Completion : 2028', 'Expected Profit : ₹8,000 Cr+'].indexed) ...[
          at(267, 1004 + i * 26, 13, 13, const CircleAvatar(backgroundColor: gold)),
          tx(297, 996 + i * 26, 310, s, 20),
        ],

        box(633, 946, 562, 158),
        ic(660, 951, 36, Icons.newspaper),
        tx(713, 953, 220, 'Important News', 24, weight: FontWeight.w700),
        tx(1064, 956, 110, 'View All →', 19, color: gold, align: TextAlign.right),
        hit(1054, 948, 126, 36, () => openNews(context)),
        img(647, 992, 203, 106, 'hq'),
        for (final (y, s) in const [(995.0, 'Reliance gets major green'), (1016.0, 'energy project'), (1043.0, 'Jio expands 5G services'), (1072.0, 'Strong Q2 results boost stock')])
          tx(894, y, 295, s, 19),
        for (final y in const [1002.0, 1049.0, 1078.0]) at(866, y, 13, 13, const CircleAvatar(backgroundColor: gold)),

        box(16, 1115, 1179, 76),
        ic(80, 1125, 56, Icons.insights),
        tx(203, 1124, 400, 'Explore Advanced Chart', 24, weight: FontWeight.w700),
        tx(203, 1154, 400, 'Technical Analysis, Indicators & More...', 20, color: soft),
        box(953, 1127, 213, 52, color: gold, border: gold, radius: 26, onTap: () => openChart(context)),
        at(953, 1127, 213, 52, const IgnorePointer(child: Center(child: Text('Open Chart  →', style: TextStyle(fontSize: 23, fontWeight: FontWeight.w800, color: bg))))),
      ]),
    );
  }
}

List<Widget> overviewPhone(List<Widget> a) {
  Widget p(double l, double t, double w, double h, double x, double y, double nw) => piece(a, Rect.fromLTWH(l, t, w, h), x, y, nw);
  return [
    p(0, 8, 620, 104, 0, 0, 460), p(1050, 8, 161, 104, 470, 0, 120),
    box(6, 106, 588, 218),
    p(30, 125, 440, 112, 12, 112, 330), p(925, 125, 265, 112, 390, 112, 195), p(480, 125, 400, 112, 90, 200, 420),
    p(16, 266, 629, 55, 6, 334, 588), p(659, 266, 536, 55, 6, 392, 588),
    p(16, 336, 704, 168, 6, 460, 588), p(737, 336, 458, 366, 6, 610, 588),
    p(16, 517, 704, 185, 6, 1090, 588), p(16, 715, 710, 218, 6, 1255, 588), p(739, 715, 456, 218, 6, 1446, 588),
    p(16, 946, 602, 158, 6, 1737, 588), p(633, 946, 562, 158, 6, 1901, 588),
    box(6, 2076, 588, 182),
    p(60, 1118, 560, 72, 20, 2084, 560), p(953, 1127, 213, 52, 150, 2172, 300),
  ];
}
