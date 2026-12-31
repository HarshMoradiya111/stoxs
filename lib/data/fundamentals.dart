import 'upstox.dart';

class YearMetric {
  const YearMetric(this.year, this.revenueCr, this.profitCr, this.eps);
  final String year;
  final double revenueCr;
  final double profitCr;
  final double eps;
}

class StockFundamentals {
  const StockFundamentals({
    required this.stock,
    required this.companyName,
    required this.sector,
    required this.marketCapCr,
    required this.pe,
    required this.pb,
    required this.roe,
    required this.roce,
    required this.debtToEquity,
    required this.dividendYield,
    required this.eps,
    required this.salesGrowthPct,
    required this.profitGrowthPct,
    required this.promoterHolding,
    required this.fiiHolding,
    required this.diiHolding,
    required this.healthScore,
    required this.history,
  });

  final Stock stock;
  final String companyName;
  final String sector;
  final double marketCapCr; // in ₹ Crore
  final double pe;
  final double pb;
  final double roe; // %
  final double roce; // %
  final double debtToEquity;
  final double dividendYield; // %
  final double eps;
  final double salesGrowthPct; // YoY %
  final double profitGrowthPct; // YoY %
  final double promoterHolding; // %
  final double fiiHolding; // %
  final double diiHolding; // %
  final int healthScore; // 0-100
  final List<YearMetric> history;

  double get publicHolding => (100 - promoterHolding - fiiHolding - diiHolding).clamp(0, 100);

  String get marketCapLabel {
    if (marketCapCr >= 100000) {
      return '₹${(marketCapCr / 100000).toStringAsFixed(2)} L Cr';
    }
    return '₹${marketCapCr.toStringAsFixed(0)} Cr';
  }
}

/// Sample fundamental catalog for offline screening & research tabs.
/// Replace with a live fundamentals API adapter in Phase G.
const sampleFundamentals = <StockFundamentals>[
  StockFundamentals(
    stock: Stock('RELIANCE', 'NSE_EQ|INE002A01018'),
    companyName: 'Reliance Industries Ltd',
    sector: 'Oil & Gas',
    marketCapCr: 1854000,
    pe: 28.4,
    pb: 2.3,
    roe: 9.8,
    roce: 10.6,
    debtToEquity: 0.42,
    dividendYield: 0.42,
    eps: 52.5,
    salesGrowthPct: 6.1,
    profitGrowthPct: 7.4,
    promoterHolding: 50.3,
    fiiHolding: 21.8,
    diiHolding: 16.9,
    healthScore: 87,
    history: [
      YearMetric('2022', 718000, 60705, 44.8),
      YearMetric('2023', 836000, 66702, 49.3),
      YearMetric('2024', 936000, 69621, 51.4),
      YearMetric('2025', 1012000, 74800, 52.5),
    ],
  ),
  StockFundamentals(
    stock: Stock('TCS', 'NSE_EQ|INE467B01029'),
    companyName: 'Tata Consultancy Services',
    sector: 'IT',
    marketCapCr: 1468000,
    pe: 30.1,
    pb: 14.8,
    roe: 51.2,
    roce: 63.4,
    debtToEquity: 0.08,
    dividendYield: 1.54,
    eps: 134.8,
    salesGrowthPct: 6.8,
    profitGrowthPct: 9.2,
    promoterHolding: 71.8,
    fiiHolding: 12.6,
    diiHolding: 10.8,
    healthScore: 93,
    history: [
      YearMetric('2022', 191754, 38327, 103.6),
      YearMetric('2023', 225458, 42147, 115.2),
      YearMetric('2024', 240893, 45908, 125.9),
      YearMetric('2025', 257200, 49200, 134.8),
    ],
  ),
  StockFundamentals(
    stock: Stock('HDFCBANK', 'NSE_EQ|INE040A01034'),
    companyName: 'HDFC Bank Ltd',
    sector: 'Banking',
    marketCapCr: 1482000,
    pe: 21.4,
    pb: 2.9,
    roe: 16.4,
    roce: 7.9,
    debtToEquity: 0.0,
    dividendYield: 1.05,
    eps: 90.6,
    salesGrowthPct: 14.2,
    profitGrowthPct: 11.8,
    promoterHolding: 0.0,
    fiiHolding: 47.2,
    diiHolding: 34.6,
    healthScore: 86,
    history: [
      YearMetric('2022', 157263, 36961, 66.8),
      YearMetric('2023', 192800, 44108, 79.2),
      YearMetric('2024', 283649, 60812, 85.4),
      YearMetric('2025', 323900, 68900, 90.6),
    ],
  ),
  StockFundamentals(
    stock: Stock('INFY', 'NSE_EQ|INE009A01021'),
    companyName: 'Infosys Ltd',
    sector: 'IT',
    marketCapCr: 778000,
    pe: 27.6,
    pb: 8.6,
    roe: 31.4,
    roce: 39.2,
    debtToEquity: 0.09,
    dividendYield: 2.25,
    eps: 67.9,
    salesGrowthPct: 5.4,
    profitGrowthPct: 8.1,
    promoterHolding: 14.6,
    fiiHolding: 33.4,
    diiHolding: 37.8,
    healthScore: 90,
    history: [
      YearMetric('2022', 121641, 22110, 52.5),
      YearMetric('2023', 146767, 24095, 57.6),
      YearMetric('2024', 153670, 26233, 63.3),
      YearMetric('2025', 161900, 28300, 67.9),
    ],
  ),
  StockFundamentals(
    stock: Stock('ICICIBANK', 'NSE_EQ|INE090A01021'),
    companyName: 'ICICI Bank Ltd',
    sector: 'Banking',
    marketCapCr: 932000,
    pe: 19.8,
    pb: 3.4,
    roe: 18.2,
    roce: 8.4,
    debtToEquity: 0.0,
    dividendYield: 0.78,
    eps: 66.5,
    salesGrowthPct: 16.5,
    profitGrowthPct: 15.2,
    promoterHolding: 0.0,
    fiiHolding: 45.8,
    diiHolding: 44.1,
    healthScore: 91,
    history: [
      YearMetric('2022', 104892, 23339, 33.6),
      YearMetric('2023', 129063, 31896, 45.8),
      YearMetric('2024', 159516, 40888, 58.2),
      YearMetric('2025', 185800, 46900, 66.5),
    ],
  ),
  StockFundamentals(
    stock: Stock('SBIN', 'NSE_EQ|INE062A01020'),
    companyName: 'State Bank of India',
    sector: 'Banking',
    marketCapCr: 751000,
    pe: 10.6,
    pb: 1.8,
    roe: 17.9,
    roce: 6.4,
    debtToEquity: 0.0,
    dividendYield: 1.68,
    eps: 79.4,
    salesGrowthPct: 12.1,
    profitGrowthPct: 16.8,
    promoterHolding: 57.5,
    fiiHolding: 11.2,
    diiHolding: 23.6,
    healthScore: 84,
    history: [
      YearMetric('2022', 289973, 31676, 35.5),
      YearMetric('2023', 350845, 50232, 56.3),
      YearMetric('2024', 439189, 61077, 68.4),
      YearMetric('2025', 492300, 70900, 79.4),
    ],
  ),
  StockFundamentals(
    stock: Stock('LT', 'NSE_EQ|INE018A01030'),
    companyName: 'Larsen & Toubro Ltd',
    sector: 'Infra',
    marketCapCr: 506000,
    pe: 34.2,
    pb: 5.5,
    roe: 16.8,
    roce: 14.5,
    debtToEquity: 1.12,
    dividendYield: 0.76,
    eps: 107.6,
    salesGrowthPct: 15.8,
    profitGrowthPct: 19.4,
    promoterHolding: 0.0,
    fiiHolding: 23.8,
    diiHolding: 39.2,
    healthScore: 83,
    history: [
      YearMetric('2022', 156521, 8669, 61.7),
      YearMetric('2023', 183341, 10471, 74.5),
      YearMetric('2024', 221113, 13059, 95.0),
      YearMetric('2025', 256000, 15200, 107.6),
    ],
  ),
  StockFundamentals(
    stock: Stock('ITC', 'NSE_EQ|INE154A01025'),
    companyName: 'ITC Limited',
    sector: 'FMCG',
    marketCapCr: 598000,
    pe: 28.1,
    pb: 7.9,
    roe: 28.6,
    roce: 37.8,
    debtToEquity: 0.01,
    dividendYield: 2.98,
    eps: 17.0,
    salesGrowthPct: 8.2,
    profitGrowthPct: 6.4,
    promoterHolding: 0.0,
    fiiHolding: 40.9,
    diiHolding: 43.8,
    healthScore: 92,
    history: [
      YearMetric('2022', 59101, 15243, 12.2),
      YearMetric('2023', 69481, 19192, 15.1),
      YearMetric('2024', 70919, 20459, 16.4),
      YearMetric('2025', 76700, 21700, 17.0),
    ],
  ),
  StockFundamentals(
    stock: Stock('BHARTIARTL', 'NSE_EQ|INE397D01024'),
    companyName: 'Bharti Airtel Ltd',
    sector: 'Telecom',
    marketCapCr: 925000,
    pe: 42.5,
    pb: 8.4,
    roe: 19.6,
    roce: 15.8,
    debtToEquity: 1.85,
    dividendYield: 0.52,
    eps: 38.2,
    salesGrowthPct: 11.4,
    profitGrowthPct: 28.6,
    promoterHolding: 53.1,
    fiiHolding: 24.4,
    diiHolding: 19.2,
    healthScore: 81,
    history: [
      YearMetric('2022', 116547, 4255, 7.6),
      YearMetric('2023', 139145, 8346, 14.8),
      YearMetric('2024', 149982, 7467, 13.1),
      YearMetric('2025', 167000, 21500, 38.2),
    ],
  ),
  StockFundamentals(
    stock: Stock('AXISBANK', 'NSE_EQ|INE238A01034'),
    companyName: 'Axis Bank Ltd',
    sector: 'Banking',
    marketCapCr: 356000,
    pe: 13.8,
    pb: 2.1,
    roe: 16.9,
    roce: 7.5,
    debtToEquity: 0.0,
    dividendYield: 0.12,
    eps: 83.2,
    salesGrowthPct: 13.6,
    profitGrowthPct: 14.5,
    promoterHolding: 8.2,
    fiiHolding: 51.6,
    diiHolding: 32.1,
    healthScore: 82,
    history: [
      YearMetric('2022', 67377, 13025, 42.4),
      YearMetric('2023', 85164, 9580, 31.1),
      YearMetric('2024', 109368, 24861, 80.5),
      YearMetric('2025', 124200, 26100, 83.2),
    ],
  ),
  StockFundamentals(
    stock: Stock('TATAMOTORS', 'NSE_EQ|INE155A01022'),
    companyName: 'Tata Motors Ltd',
    sector: 'Auto',
    marketCapCr: 292000,
    pe: 9.8,
    pb: 3.1,
    roe: 24.5,
    roce: 18.2,
    debtToEquity: 1.04,
    dividendYield: 0.75,
    eps: 80.8,
    salesGrowthPct: 9.1,
    profitGrowthPct: 18.0,
    promoterHolding: 42.6,
    fiiHolding: 18.4,
    diiHolding: 17.5,
    healthScore: 79,
    history: [
      YearMetric('2022', 278454, -11441, -29.9),
      YearMetric('2023', 345967, 2414, 6.3),
      YearMetric('2024', 437928, 31399, 82.0),
      YearMetric('2025', 477800, 29800, 80.8),
    ],
  ),
  StockFundamentals(
    stock: Stock('WIPRO', 'NSE_EQ|INE075A01022'),
    companyName: 'Wipro Ltd',
    sector: 'IT',
    marketCapCr: 312000,
    pe: 24.3,
    pb: 4.1,
    roe: 16.5,
    roce: 20.1,
    debtToEquity: 0.21,
    dividendYield: 0.35,
    eps: 12.3,
    salesGrowthPct: 2.1,
    profitGrowthPct: 4.8,
    promoterHolding: 72.8,
    fiiHolding: 7.9,
    diiHolding: 8.6,
    healthScore: 78,
    history: [
      YearMetric('2022', 79093, 12219, 22.3),
      YearMetric('2023', 90488, 11350, 20.7),
      YearMetric('2024', 89760, 11045, 21.1),
      YearMetric('2025', 91600, 11800, 12.3),
    ],
  ),
];

StockFundamentals fundamentalsFor(Stock stock) => sampleFundamentals.firstWhere(
      (f) => f.stock.key == stock.key || f.stock.name == stock.name,
      orElse: () => sampleFundamentals.first,
    );
