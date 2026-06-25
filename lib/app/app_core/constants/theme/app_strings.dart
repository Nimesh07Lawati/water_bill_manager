// lib/app/app_core/l10n/app_strings.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:water_bill_manager/app/app_core/providers/locale_notifiers.dart';

class AppStrings {
  // ── Shared ──────────────────────────────────────────────────────────────
  final String welcomeBack;
  final String recentActivity;
  final String viewAll;
  final String readings;
  final String bills;
  final String collection;
  final String pending;
  final String billsGenerated;
  final String settings;
  final String consumer;

  // ── Meter Reader ─────────────────────────────────────────────────────────
  final String meterReader;
  final String todaysOverview;
  final String readingsDone;
  final String thisWeek;
  final String pendingConsumers;
  final String Function(int) leftCount;

  // ── Admin / Committee ────────────────────────────────────────────────────
  final String administrator;
  final String dashboardOverview;
  final String totalConsumers;
  final String activeConsumers;
  final String totalBillCollection;
  final String pendingDues;
  final String quickActions;
  final String addConsumer;
  final String employees;
  final String qrGenerator;
  final String income;
  final String expense;
  final String thisMonthSummary;
  final String monthlyIncome;
  final String monthlyExpense;
  final String netBalance;
  final String billHistory;

  // ── Reports ───────────────────────────────────────────────────────────────
  final String reports;
  final String reportType;
  final String filters;
  final String dateRange;
  final String selectDateRange;
  final String allConsumers;
  final String noDateSelected;
  final String downloadPdf;
  final String printReport;
  final String billCollectionReport;
  final String incomeReport;
  final String expenseReport;
  final String annualSummaryReport;
  final String consumerReport;
  final String meterReadingsReport;

  const AppStrings({
    // Shared
    required this.welcomeBack,
    required this.recentActivity,
    required this.viewAll,
    required this.readings,
    required this.bills,
    required this.collection,
    required this.pending,
    required this.billsGenerated,
    required this.settings,
    required this.consumer,
    // Meter Reader
    required this.meterReader,
    required this.todaysOverview,
    required this.readingsDone,
    required this.thisWeek,
    required this.pendingConsumers,
    required this.leftCount,
    // Admin
    required this.administrator,
    required this.dashboardOverview,
    required this.totalConsumers,
    required this.activeConsumers,
    required this.totalBillCollection,
    required this.pendingDues,
    required this.quickActions,
    required this.addConsumer,
    required this.employees,
    required this.qrGenerator,
    required this.income,
    required this.expense,
    required this.thisMonthSummary,
    required this.monthlyIncome,
    required this.monthlyExpense,
    required this.netBalance,
    required this.billHistory,
    // Reports
    required this.reports,
    required this.reportType,
    required this.filters,
    required this.dateRange,
    required this.selectDateRange,
    required this.allConsumers,
    required this.noDateSelected,
    required this.downloadPdf,
    required this.printReport,
    required this.billCollectionReport,
    required this.incomeReport,
    required this.expenseReport,
    required this.annualSummaryReport,
    required this.consumerReport,
    required this.meterReadingsReport,
  });

  static final en = AppStrings(
    // Shared
    welcomeBack: 'Welcome back!',
    recentActivity: 'Recent Activity',
    viewAll: 'View all',
    readings: 'Readings',
    bills: 'Bills',
    collection: 'Collection',
    pending: 'Pending',
    billsGenerated: 'Bills Generated',
    settings: 'Settings',
    consumer: 'Consumer',
    // Meter Reader
    meterReader: 'Meter Reader',
    todaysOverview: "Today's Overview",
    readingsDone: 'Readings Done',
    thisWeek: 'This Week',
    pendingConsumers: 'Pending Consumers',
    leftCount: (n) => '$n left',
    // Admin
    administrator: 'Administrator',
    dashboardOverview: 'Dashboard Overview',
    totalConsumers: 'Total Consumers',
    activeConsumers: 'Active Consumers',
    totalBillCollection: 'Bill Collection',
    pendingDues: 'Pending Dues',
    quickActions: 'Quick Actions',
    addConsumer: 'Add Consumer',
    employees: 'Employees',
    qrGenerator: 'QR Generator',
    income: 'Income',
    expense: 'Expense',
    thisMonthSummary: 'This Month',
    monthlyIncome: 'Income',
    monthlyExpense: 'Expense',
    netBalance: 'Net Balance',
    billHistory: 'Bill History',
    // Reports
    reports: 'Reports',
    reportType: 'Report Type',
    filters: 'Filters',
    dateRange: 'Date Range',
    selectDateRange: 'Select date range',
    allConsumers: 'All Consumers',
    noDateSelected: 'No date selected',
    downloadPdf: 'Download PDF',
    printReport: 'Print Report',
    billCollectionReport: 'Bill Collection',
    incomeReport: 'Income',
    expenseReport: 'Expense',
    annualSummaryReport: 'Annual Summary',
    consumerReport: 'Consumer',
    meterReadingsReport: 'Meter Readings',
  );

  static final ne = AppStrings(
    // Shared
    welcomeBack: 'फिर्ता स्वागत छ!',
    recentActivity: 'हालैका गतिविधि',
    viewAll: 'सबै हेर्नुस्',
    readings: 'रिडिङ',
    bills: 'बिलहरू',
    collection: 'संकलन',
    pending: 'बाँकी',
    billsGenerated: 'बिल बनाइएको',
    settings: 'सेटिङ',
    consumer: 'उपभोक्ता',
    // Meter Reader
    meterReader: 'मिटर रिडर',
    todaysOverview: 'आजको सारांश',
    readingsDone: 'रिडिङ सकिएको',
    thisWeek: 'यो हप्ता',
    pendingConsumers: 'बाँकी उपभोक्ता',
    leftCount: (n) => '$n बाँकी',
    // Admin
    administrator: 'प्रशासक',
    dashboardOverview: 'ड्यासबोर्ड सारांश',
    totalConsumers: 'जम्मा उपभोक्ता',
    activeConsumers: 'सक्रिय उपभोक्ता',
    totalBillCollection: 'बिल संकलन',
    pendingDues: 'बाँकी रकम',
    quickActions: 'छिटो कार्यहरू',
    addConsumer: 'उपभोक्ता थप्नुस्',
    employees: 'कर्मचारी',
    qrGenerator: 'QR जनरेटर',
    income: 'आम्दानी',
    expense: 'खर्च',
    thisMonthSummary: 'यो महिना',
    monthlyIncome: 'आम्दानी',
    monthlyExpense: 'खर्च',
    netBalance: 'खुद मौज्दात',
    billHistory: 'बिल इतिहास',
    // Reports
    reports: 'प्रतिवेदन',
    reportType: 'प्रतिवेदन प्रकार',
    filters: 'फिल्टर',
    dateRange: 'मिति दायरा',
    selectDateRange: 'मिति दायरा छान्नुस्',
    allConsumers: 'सबै उपभोक्ता',
    noDateSelected: 'मिति छानिएको छैन',
    downloadPdf: 'PDF डाउनलोड',
    printReport: 'प्रतिवेदन प्रिन्ट',
    billCollectionReport: 'बिल संकलन',
    incomeReport: 'आम्दानी',
    expenseReport: 'खर्च',
    annualSummaryReport: 'वार्षिक सारांश',
    consumerReport: 'उपभोक्ता',
    meterReadingsReport: 'मिटर रिडिङ',
  );
}

// lib/app/app_core/l10n/strings_provider.dart
final stringsProvider = Provider<AppStrings>((ref) {
  final locale = ref.watch(localeProvider);
  return locale.languageCode == 'ne' ? AppStrings.ne : AppStrings.en;
});
