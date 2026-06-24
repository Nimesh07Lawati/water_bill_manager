// lib/app/app_core/l10n/app_strings.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:water_bill_manager/app/app_core/providers/locale_notifiers.dart';

class AppStrings {
  final String welcomeBack;
  final String todaysOverview;
  final String readingsDone;
  final String billsGenerated;
  final String pending;
  final String thisWeek;
  final String readings;
  final String bills;
  final String collection;
  final String recentActivity;
  final String viewAll;
  final String pendingConsumers;
  final String meterReader;
  final String Function(int) leftCount;

  const AppStrings({
    required this.welcomeBack,
    required this.todaysOverview,
    required this.readingsDone,
    required this.billsGenerated,
    required this.pending,
    required this.thisWeek,
    required this.readings,
    required this.bills,
    required this.collection,
    required this.recentActivity,
    required this.viewAll,
    required this.pendingConsumers,
    required this.meterReader,
    required this.leftCount,
  });

  static final en = AppStrings(
    welcomeBack: 'Welcome back!',
    todaysOverview: "Today's Overview",
    readingsDone: 'Readings Done',
    billsGenerated: 'Bills Generated',
    pending: 'Pending',
    thisWeek: 'This Week',
    readings: 'Readings',
    bills: 'Bills',
    collection: 'Collection',
    recentActivity: 'Recent Activity',
    viewAll: 'View all',
    pendingConsumers: 'Pending Consumers',
    meterReader: 'Meter Reader',
    leftCount: (n) => '$n left',
  );

  static final ne = AppStrings(
    welcomeBack: 'फिर्ता स्वागत छ!',
    todaysOverview: 'आजको सारांश',
    readingsDone: 'रिडिङ सकिएको',
    billsGenerated: 'बिल बनाइएको',
    pending: 'बाँकी',
    thisWeek: 'यो हप्ता',
    readings: 'रिडिङ',
    bills: 'बिलहरू',
    collection: 'संकलन',
    recentActivity: 'हालैका गतिविधि',
    viewAll: 'सबै हेर्नुस्',
    pendingConsumers: 'बाँकी उपभोक्ता',
    meterReader: 'मिटर रिडर',
    leftCount: (n) => '$n बाँकी',
  );
}

// lib/app/app_core/l10n/strings_provider.dart
final stringsProvider = Provider<AppStrings>((ref) {
  final locale = ref.watch(localeProvider);
  return locale.languageCode == 'ne' ? AppStrings.ne : AppStrings.en;
});
