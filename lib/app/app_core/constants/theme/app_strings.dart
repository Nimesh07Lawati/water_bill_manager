import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:water_bill_manager/app/app_core/providers/locale_notifiers.dart';

class AppStrings {
  // ── Shared ──────────────────────────────────────────────────────────────
  final bool isNepali;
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
  final String all;
  final String active;
  final String inactive;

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

  // ── Admin Profile ────────────────────────────────────────────────────────
  final String adminProfile;
  final String totalEmployees;
  final String manageEmployees;
  final String viewAndManageEmployees;
  final String generateQRCodesForConsumers;
  final String viewReports;
  final String accessAllReportsAndAnalytics;
  final String languagePreference;
  final String updateSecurityCredentials;
  final String manageNotificationPreferences;
  final String getAssistanceOrContactSupport;
  final String signOutFromYourAccount;
  final String logout;
  final String notifications;
  final String helpAndSupport;
  final String editProfile;
  final String updatePersonalInfo;
  final String changePassword;
  final String employeesManagement;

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

  // ── Consumers ─────────────────────────────────────────────────────────────
  final String consumers;
  final String searchConsumers;
  final String noConsumersFound;
  final String Function(String query) noMatchesFor;
  final String tryADifferentSearch;
  final String Function(int) showingCount;

  // ── Finance ───────────────────────────────────────────────────────────────
  final String finance;
  final String summary;
  final String addIncome;
  final String addExpense;

  // ── Add Consumer Form ─────────────────────────────────────────────────────
  final String fillInConsumerDetails;
  final String personalInformation;
  final String fullName;
  final String phoneNumber;
  final String consumerDetails;
  final String consumerId;
  final String meterNumber;
  final String email;
  final String familyMembers;
  final String registered;
  final String address;
  final String initialMeterReading;
  final String accountStatus;
  final String connectionStatus;
  final String saveConsumer;
  final String fieldRequired;
  final String enterValidNumber;

  // ── Bills, payments and the consumer list ────────────────────────────────
  final String waterBilling;
  final String waterPayments;
  final String consumerName;
  final String billNumber;
  final String billDate;
  final String status;
  final String previousReading;
  final String currentReading;
  final String consumption;
  final String ratePerUnit;
  final String totalAmount;
  final String amountDue;
  final String paymentNumber;
  final String paymentDate;
  final String amountPaid;
  final String printBill;
  final String printReceipt;
  final String noBillsFound;
  final String billsAppearOnceGenerated;
  final String noPaymentsFound;
  final String paymentsAppearOnceRecorded;
  final String consumersAppearOnceAdded;
  final String location;
  final String contact;
  final String showOnMap;
  final String noLocationSaved;
  final String Function(String) noLocationFor;
  final String Function(String ward, String tole) wardAndTole;
  final String unitKiloLitre;
  final String retry;
  final String somethingWentWrong;

  // ── Bill status ───────────────────────────────────────────────────────────
  final String statusDraft;
  final String statusGenerated;
  final String statusPartiallyPaid;
  final String statusPaid;
  final String statusOverdue;
  final String statusCancelled;

  // ── Dashboards ────────────────────────────────────────────────────────────
  final String households;
  final String thisMonth;
  final String payment;
  final String payments;
  final String oldDues;
  final String overdue;
  final String receipts;
  final String actionChat;
  final String actionAddIncome;
  final String actionAddExpense;
  final String actionAddPayment;
  final String actionAddReading;
  final String actionAddHousehold;
  final String consumersSubtitle;
  final String financeSubtitle;
  final String reportsSubtitle;
  final String householdsSubtitle;
  final String billsSubtitle;
  final String paymentsSubtitle;
  final String receiptsSubtitle;

  const AppStrings({
    // Meta
    required this.isNepali,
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
    required this.all,
    required this.active,
    required this.inactive,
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
    // Admin Profile
    required this.adminProfile,
    required this.totalEmployees,
    required this.manageEmployees,
    required this.viewAndManageEmployees,
    required this.generateQRCodesForConsumers,
    required this.viewReports,
    required this.accessAllReportsAndAnalytics,
    required this.languagePreference,
    required this.updateSecurityCredentials,
    required this.manageNotificationPreferences,
    required this.getAssistanceOrContactSupport,
    required this.signOutFromYourAccount,
    required this.logout,
    required this.notifications,
    required this.helpAndSupport,
    required this.editProfile,
    required this.updatePersonalInfo,
    required this.changePassword,
    required this.employeesManagement,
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
    // Consumers
    required this.consumers,
    required this.searchConsumers,
    required this.noConsumersFound,
    required this.noMatchesFor,
    required this.tryADifferentSearch,
    required this.showingCount,
    // Finance
    required this.finance,
    required this.summary,
    required this.addIncome,
    required this.addExpense,
    // Add Consumer Form
    required this.fillInConsumerDetails,
    required this.personalInformation,
    required this.fullName,
    required this.phoneNumber,
    required this.consumerDetails,
    required this.consumerId,
    required this.meterNumber,
    required this.email,
    required this.familyMembers,
    required this.registered,
    required this.address,
    required this.initialMeterReading,
    required this.accountStatus,
    required this.connectionStatus,
    required this.saveConsumer,
    required this.fieldRequired,
    required this.enterValidNumber,
    // Bills, payments and the consumer list
    required this.waterBilling,
    required this.waterPayments,
    required this.consumerName,
    required this.billNumber,
    required this.billDate,
    required this.status,
    required this.previousReading,
    required this.currentReading,
    required this.consumption,
    required this.ratePerUnit,
    required this.totalAmount,
    required this.amountDue,
    required this.paymentNumber,
    required this.paymentDate,
    required this.amountPaid,
    required this.printBill,
    required this.printReceipt,
    required this.noBillsFound,
    required this.billsAppearOnceGenerated,
    required this.noPaymentsFound,
    required this.paymentsAppearOnceRecorded,
    required this.consumersAppearOnceAdded,
    required this.location,
    required this.contact,
    required this.showOnMap,
    required this.noLocationSaved,
    required this.noLocationFor,
    required this.wardAndTole,
    required this.unitKiloLitre,
    required this.retry,
    required this.somethingWentWrong,
    // Bill status
    required this.statusDraft,
    required this.statusGenerated,
    required this.statusPartiallyPaid,
    required this.statusPaid,
    required this.statusOverdue,
    required this.statusCancelled,
    // Dashboards
    required this.households,
    required this.thisMonth,
    required this.payment,
    required this.payments,
    required this.oldDues,
    required this.overdue,
    required this.receipts,
    required this.actionChat,
    required this.actionAddIncome,
    required this.actionAddExpense,
    required this.actionAddPayment,
    required this.actionAddReading,
    required this.actionAddHousehold,
    required this.consumersSubtitle,
    required this.financeSubtitle,
    required this.reportsSubtitle,
    required this.householdsSubtitle,
    required this.billsSubtitle,
    required this.paymentsSubtitle,
    required this.receiptsSubtitle,
  });

  // ── Number formatting ─────────────────────────────────────────────────────

  static const _nepaliDigits = [
    '०',
    '१',
    '२',
    '३',
    '४',
    '५',
    '६',
    '७',
    '८',
    '९',
  ];

  String _toNepaliDigits(String input) {
    return input.split('').map((ch) {
      final digit = int.tryParse(ch);
      return digit != null ? _nepaliDigits[digit] : ch;
    }).join();
  }

  /// Formats an integer or whole number — e.g. 648 → '६४८'
  String formatNumber(num value) {
    final str = value.toStringAsFixed(0);
    return isNepali ? _toNepaliDigits(str) : str;
  }

  /// Formats a decimal number — e.g. 3.5 → '३.५'
  String formatDecimal(num value, {int decimals = 2}) {
    final str = value.toStringAsFixed(decimals);
    return isNepali ? _toNepaliDigits(str) : str;
  }

  /// Formats a currency amount — e.g. 1200 → 'Rs. १,२००'
  /// Formats a currency amount using Nepali-style grouping (lakh/crore)
  /// e.g. 124500 → 'Rs. १,२४,५००', 10000000 → 'Rs. १,००,००,०००'
  String formatAmount(num value) {
    final str = value.toStringAsFixed(0);
    final isNegative = str.startsWith('-');
    final digits = isNegative ? str.substring(1) : str;

    String withCommas;
    if (digits.length <= 3) {
      withCommas = digits;
    } else {
      final lastThree = digits.substring(digits.length - 3);
      var rest = digits.substring(0, digits.length - 3);
      // Insert a comma every 2 digits from the right on the remaining part
      rest = rest.replaceAllMapped(
        RegExp(r'(\d)(?=(\d{2})+(?!\d))'),
        (m) => '${m[1]},',
      );
      withCommas = '$rest,$lastThree';
    }

    final result = isNegative ? '-$withCommas' : withCommas;
    return isNepali ? 'Rs. ${_toNepaliDigits(result)}' : 'Rs. $result';
  }

  /// Formats a percentage — e.g. 0.75 → '७५%'
  String formatPercent(double value) {
    final str = '${(value * 100).toStringAsFixed(0)}%';
    return isNepali ? _toNepaliDigits(str) : str;
  }

  // ── Factories ─────────────────────────────────────────────────────────────

  factory AppStrings.en() => const AppStrings(
    isNepali: false,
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
    all: 'All',
    active: 'Active',
    inactive: 'Inactive',
    // Meter Reader
    meterReader: 'Meter Reader',
    todaysOverview: "Today's Overview",
    readingsDone: 'Readings Done',
    thisWeek: 'This Week',
    pendingConsumers: 'Pending Consumers',
    leftCount: _enLeftCount,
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
    monthlyIncome: 'Monthly Income',
    monthlyExpense: 'Monthly Expense',
    netBalance: 'Net Balance',
    billHistory: 'Bill History',
    // Admin Profile
    adminProfile: 'Admin Profile',
    totalEmployees: 'Total Employees',
    manageEmployees: 'Manage Employees',
    viewAndManageEmployees: 'View and manage all employees',
    generateQRCodesForConsumers: 'Generate QR codes for consumers',
    viewReports: 'View Reports',
    accessAllReportsAndAnalytics: 'Access all reports and analytics',
    languagePreference: 'Language Preference',
    updateSecurityCredentials: 'Update your security credentials',
    manageNotificationPreferences: 'Manage notification preferences',
    getAssistanceOrContactSupport: 'Get assistance or contact support',
    signOutFromYourAccount: 'Sign out from your account',
    logout: 'Logout',
    notifications: 'Notifications',
    helpAndSupport: 'Help & Support',
    editProfile: 'Edit Profile',
    updatePersonalInfo: 'Update your personal information',
    changePassword: 'Change Password',
    employeesManagement: 'Employees Management',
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
    billCollectionReport: 'Bill Collection Report',
    incomeReport: 'Income Report',
    expenseReport: 'Expense Report',
    annualSummaryReport: 'Annual Summary Report',
    consumerReport: 'Consumer Report',
    meterReadingsReport: 'Meter Readings Report',
    // Consumers
    consumers: 'Consumers',
    searchConsumers: 'Search by name, ID, meter or address…',
    noConsumersFound: 'No consumers found',
    noMatchesFor: _enNoMatchesFor,
    tryADifferentSearch: 'Try a different name, ID or meter number',
    showingCount: _enShowingCount,
    // Finance
    finance: 'Finance',
    summary: 'Summary',
    addIncome: 'Add Income',
    addExpense: 'Add Expense',
    // Add Consumer Form
    fillInConsumerDetails:
        'Fill in the details below to register a new consumer',
    personalInformation: 'Personal Information',
    fullName: 'Full Name',
    phoneNumber: 'Phone Number',
    consumerDetails: 'Consumer Details',
    consumerId: 'Consumer ID',
    meterNumber: 'Meter Number',
    email: 'Email',
    familyMembers: 'Family Members',
    registered: 'Registered',
    address: 'Address',
    initialMeterReading: 'Initial Meter Reading',
    accountStatus: 'Account Status',
    connectionStatus: 'Connection Status',
    saveConsumer: 'Save Consumer',
    fieldRequired: 'This field is required',
    enterValidNumber: 'Enter a valid number',
    // Bills, payments and the consumer list
    waterBilling: 'Water Billing',
    waterPayments: 'Water Payments',
    consumerName: 'Consumer Name',
    billNumber: 'Bill Number',
    billDate: 'Bill Date',
    status: 'Status',
    previousReading: 'Previous Reading',
    currentReading: 'Current Reading',
    consumption: 'Consumption',
    ratePerUnit: 'Rate / kL',
    totalAmount: 'Total Amount',
    amountDue: 'Amount Due',
    paymentNumber: 'Payment Number',
    paymentDate: 'Payment Date',
    amountPaid: 'Amount Paid',
    printBill: 'Print bill',
    printReceipt: 'Print receipt',
    noBillsFound: 'No bills found',
    billsAppearOnceGenerated: 'Bills will appear here once generated',
    noPaymentsFound: 'No payments found',
    paymentsAppearOnceRecorded: 'Payments will appear here once recorded',
    consumersAppearOnceAdded: 'Consumers will appear here once added',
    location: 'Location',
    contact: 'Contact',
    showOnMap: 'Show on map',
    noLocationSaved: 'No location saved',
    noLocationFor: _enNoLocationFor,
    wardAndTole: _enWardAndTole,
    unitKiloLitre: 'kL',
    retry: 'Retry',
    somethingWentWrong: 'Something went wrong. Please try again.',
    // Bill status
    statusDraft: 'Draft',
    statusGenerated: 'Generated',
    statusPartiallyPaid: 'Partially Paid',
    statusPaid: 'Paid',
    statusOverdue: 'Overdue',
    statusCancelled: 'Cancelled',
    // Dashboards
    households: 'Households',
    thisMonth: 'This Month',
    payment: 'Payment',
    payments: 'Payments',
    oldDues: 'Old Dues',
    overdue: 'Overdue',
    receipts: 'Receipts',
    actionChat: 'Chat',
    actionAddIncome: 'Add\nIncome',
    actionAddExpense: 'Add\nExpense',
    actionAddPayment: 'Add\nPayment',
    actionAddReading: 'Add\nReading',
    actionAddHousehold: 'Add\nHousehold',
    consumersSubtitle: 'View and manage all household customers',
    financeSubtitle: 'Track income, expenses and net balance',
    reportsSubtitle: 'Bills, collections and due reports',
    householdsSubtitle: 'View and manage registered households',
    billsSubtitle: 'Generate and review water bills',
    paymentsSubtitle: 'Record and track collections',
    receiptsSubtitle: 'View receipts issued to households',
  );

  factory AppStrings.ne() => const AppStrings(
    isNepali: true,
    // Shared
    welcomeBack: 'फिर्ता स्वागत छ!',
    recentActivity: 'हालैका गतिविधिहरू',
    viewAll: 'सबै हेर्नुहोस्',
    readings: 'रिडिङहरू',
    bills: 'बिलहरू',
    collection: 'संकलन',
    pending: 'बाँकी',
    billsGenerated: 'बिलहरू बनाइएको',
    settings: 'सेटिङहरू',
    consumer: 'उपभोक्ता',
    all: 'सबै',
    active: 'सक्रिय',
    inactive: 'निष्क्रिय',
    // Meter Reader
    meterReader: 'मिटर रिडर',
    todaysOverview: 'आजको सारांश',
    readingsDone: 'रिडिङ सकिएको',
    thisWeek: 'यो हप्ता',
    pendingConsumers: 'बाँकी उपभोक्ताहरू',
    leftCount: _neLeftCount,
    // Admin
    administrator: 'प्रशासक',
    dashboardOverview: 'ड्यासबोर्ड सारांश',
    totalConsumers: 'कुल उपभोक्ताहरू',
    activeConsumers: 'सक्रिय उपभोक्ताहरू',
    totalBillCollection: 'बिल संकलन',
    pendingDues: 'बाँकी रकम',
    quickActions: 'द्रुत कार्यहरू',
    addConsumer: 'उपभोक्ता थप्नुहोस्',
    employees: 'कर्मचारीहरू',
    qrGenerator: 'QR जेनरेटर',
    income: 'आम्दानी',
    expense: 'खर्च',
    thisMonthSummary: 'यो महिना',
    monthlyIncome: 'मासिक आम्दानी',
    monthlyExpense: 'मासिक खर्च',
    netBalance: 'खुद मौज्दात',
    billHistory: 'बिल इतिहास',
    // Admin Profile
    adminProfile: 'प्रशासक प्रोफाइल',
    totalEmployees: 'कुल कर्मचारीहरू',
    manageEmployees: 'कर्मचारी व्यवस्थापन',
    viewAndManageEmployees: 'सबै कर्मचारीहरू हेर्नुहोस् र व्यवस्थापन गर्नुहोस्',
    generateQRCodesForConsumers: 'उपभोक्ताहरूको लागि QR कोड जेनरेट गर्नुहोस्',
    viewReports: 'प्रतिवेदन हेर्नुहोस्',
    accessAllReportsAndAnalytics: 'सबै प्रतिवेदन र विश्लेषणहरू पहुँच गर्नुहोस्',
    languagePreference: 'भाषा प्राथमिकता',
    updateSecurityCredentials: 'तपाईंको सुरक्षा प्रमाणहरू अपडेट गर्नुहोस्',
    manageNotificationPreferences: 'सूचना प्राथमिकताहरू व्यवस्थापन गर्नुहोस्',
    getAssistanceOrContactSupport:
        'सहायता प्राप्त गर्नुहोस् वा समर्थन सम्पर्क गर्नुहोस्',
    signOutFromYourAccount: 'तपाईंको खाताबाट साइन आउट गर्नुहोस्',
    logout: 'लगआउट',
    notifications: 'सूचनाहरू',
    helpAndSupport: 'सहायता र समर्थन',
    editProfile: 'प्रोफाइल सम्पादन',
    updatePersonalInfo: 'तपाईंको व्यक्तिगत जानकारी अपडेट गर्नुहोस्',
    changePassword: 'पासवर्ड परिवर्तन',
    employeesManagement: 'कर्मचारी व्यवस्थापन',
    // Reports
    reports: 'प्रतिवेदनहरू',
    reportType: 'प्रतिवेदन प्रकार',
    filters: 'फिल्टरहरू',
    dateRange: 'मिति दायरा',
    selectDateRange: 'मिति दायरा चयन गर्नुहोस्',
    allConsumers: 'सबै उपभोक्ताहरू',
    noDateSelected: 'कुनै मिति चयन गरिएको छैन',
    downloadPdf: 'PDF डाउनलोड गर्नुहोस्',
    printReport: 'प्रतिवेदन प्रिन्ट गर्नुहोस्',
    billCollectionReport: 'बिल संकलन प्रतिवेदन',
    incomeReport: 'आम्दानी प्रतिवेदन',
    expenseReport: 'खर्च प्रतिवेदन',
    annualSummaryReport: 'वार्षिक सारांश प्रतिवेदन',
    consumerReport: 'उपभोक्ता प्रतिवेदन',
    meterReadingsReport: 'मिटर रिडिङ प्रतिवेदन',
    // Consumers
    consumers: 'उपभोक्ताहरू',
    searchConsumers: 'नाम, ID, मिटर वा ठेगानाले खोज्नुहोस्…',
    noConsumersFound: 'कुनै उपभोक्ता फेला परेन',
    noMatchesFor: _neNoMatchesFor,
    tryADifferentSearch: 'अर्को नाम, ID वा मिटर नम्बर प्रयास गर्नुहोस्',
    showingCount: _neShowingCount,
    // Finance
    finance: 'वित्त',
    summary: 'सारांश',
    addIncome: 'आम्दानी थप्नुहोस्',
    addExpense: 'खर्च थप्नुहोस्',
    // Add Consumer Form
    fillInConsumerDetails: 'नयाँ उपभोक्ता दर्ता गर्न तलको विवरण भर्नुहोस्',
    personalInformation: 'व्यक्तिगत जानकारी',
    fullName: 'पूरा नाम',
    phoneNumber: 'फोन नम्बर',
    consumerDetails: 'उपभोक्ता विवरण',
    consumerId: 'उपभोक्ता ID',
    meterNumber: 'मिटर नम्बर',
    email: 'इमेल',
    familyMembers: 'परिवार सदस्य',
    registered: 'दर्ता मिति',
    address: 'ठेगाना',
    initialMeterReading: 'प्रारम्भिक मिटर रिडिङ',
    accountStatus: 'खाता स्थिति',
    connectionStatus: 'जडान स्थिति',
    saveConsumer: 'उपभोक्ता सुरक्षित गर्नुहोस्',
    fieldRequired: 'यो फिल्ड आवश्यक छ',
    enterValidNumber: 'मान्य नम्बर प्रविष्ट गर्नुहोस्',
    // Bills, payments and the consumer list
    waterBilling: 'पानी बिलिङ',
    waterPayments: 'पानी भुक्तानी',
    consumerName: 'उपभोक्ताको नाम',
    billNumber: 'बिल नम्बर',
    billDate: 'बिल मिति',
    status: 'स्थिति',
    previousReading: 'अघिल्लो रिडिङ',
    currentReading: 'हालको रिडिङ',
    consumption: 'खपत',
    ratePerUnit: 'दर / कि.ली.',
    totalAmount: 'कुल रकम',
    amountDue: 'बाँकी रकम',
    paymentNumber: 'भुक्तानी नम्बर',
    paymentDate: 'भुक्तानी मिति',
    amountPaid: 'भुक्तानी रकम',
    printBill: 'बिल प्रिन्ट गर्नुहोस्',
    printReceipt: 'रसिद प्रिन्ट गर्नुहोस्',
    noBillsFound: 'कुनै बिल फेला परेन',
    billsAppearOnceGenerated: 'बिल जारी भएपछि यहाँ देखिनेछ',
    noPaymentsFound: 'कुनै भुक्तानी फेला परेन',
    paymentsAppearOnceRecorded: 'भुक्तानी दर्ता भएपछि यहाँ देखिनेछ',
    consumersAppearOnceAdded: 'उपभोक्ता थपिएपछि यहाँ देखिनेछ',
    location: 'स्थान',
    contact: 'सम्पर्क',
    showOnMap: 'नक्सामा हेर्नुहोस्',
    noLocationSaved: 'स्थान सुरक्षित छैन',
    noLocationFor: _neNoLocationFor,
    wardAndTole: _neWardAndTole,
    unitKiloLitre: 'कि.ली.',
    retry: 'पुन: प्रयास',
    somethingWentWrong: 'केही गडबड भयो। कृपया पुन: प्रयास गर्नुहोस्।',
    // Bill status
    statusDraft: 'मस्यौदा',
    statusGenerated: 'जारी',
    statusPartiallyPaid: 'आंशिक भुक्तानी',
    statusPaid: 'भुक्तानी भयो',
    statusOverdue: 'म्याद नाघेको',
    statusCancelled: 'रद्द',
    // Dashboards
    households: 'घरधुरी',
    thisMonth: 'यो महिना',
    payment: 'भुक्तानी',
    payments: 'भुक्तानीहरू',
    oldDues: 'पुरानो बाँकी',
    overdue: 'म्याद नाघेको',
    receipts: 'रसिदहरू',
    actionChat: 'कुराकानी',
    actionAddIncome: 'आम्दानी\nथप्नुहोस्',
    actionAddExpense: 'खर्च\nथप्नुहोस्',
    actionAddPayment: 'भुक्तानी\nथप्नुहोस्',
    actionAddReading: 'रिडिङ\nथप्नुहोस्',
    actionAddHousehold: 'घरधुरी\nथप्नुहोस्',
    consumersSubtitle: 'सबै घरधुरी उपभोक्ता हेर्नुहोस् र व्यवस्थापन गर्नुहोस्',
    financeSubtitle: 'आम्दानी, खर्च र बाँकी रकम हेर्नुहोस्',
    reportsSubtitle: 'बिल, संकलन र बाँकी प्रतिवेदन',
    householdsSubtitle: 'दर्ता भएका घरधुरी हेर्नुहोस् र व्यवस्थापन गर्नुहोस्',
    billsSubtitle: 'पानी बिल जारी र समीक्षा गर्नुहोस्',
    paymentsSubtitle: 'संकलन दर्ता र अनुगमन गर्नुहोस्',
    receiptsSubtitle: 'घरधुरीलाई जारी रसिद हेर्नुहोस्',
  );
}

// ── Top-level functions for const factory compatibility ───────────────────────
// (lambdas inside const constructors must be top-level or static functions)

String _enLeftCount(int n) => '$n left';
String _neLeftCount(int n) => '$n बाँकी';
String _enShowingCount(int n) => 'Showing $n consumers';
String _enNoMatchesFor(String query) => 'Nothing matches "$query"';
String _neNoMatchesFor(String query) => '"$query" सँग मिल्दो केही छैन';
String _enNoLocationFor(String name) => 'No location saved for $name.';
String _neNoLocationFor(String name) => '$name को स्थान सुरक्षित छैन।';
String _enWardAndTole(String ward, String tole) => 'Ward $ward, $tole';
String _neWardAndTole(String ward, String tole) => 'वडा $ward, $tole';
String _neShowingCount(int n) => '$n उपभोक्ताहरू देखाइँदै';

// ── Provider ──────────────────────────────────────────────────────────────────

final stringsProvider = Provider<AppStrings>((ref) {
  final locale = ref.watch(localeProvider);
  return locale.languageCode == 'ne' ? AppStrings.ne() : AppStrings.en();
});
