import 'package:water_bill_manager/app/app_core/extension/page_route_extension.dart';
import 'package:water_bill_manager/app/employee/features/meter_reading/data/meter_reading_list_model.dart';
import 'package:water_bill_manager/app/employee/features/home/data/household_repo.dart';
import 'package:water_bill_manager/app/employee/presentation/widgets/home_page_stat_card.dart';

class RecentActivityTile extends ConsumerWidget {
  const RecentActivityTile({
    super.key,
    required this.reading,
    this.isLast = false,
  });

  final MeterReadingItem reading;
  final bool isLast;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final householdAsync = ref.watch(
      householdByIdProvider(reading.householdId),
    );

    return ActivityTile(
      name: householdAsync.when(
        data: (household) => household?.consumerName ?? reading.householdId,
        loading: () => 'Loading...',
        error: (_, _) => reading.householdId,
      ),
      consumerId: reading.householdId,
      reading: '${reading.consumptions.toStringAsFixed(0)} L',
      time: reading.readingDate,
      status: reading.isPaid
          ? ActivityStatus.billed
          : ActivityStatus.readingOnly,
      isLast: isLast,
    );
  }
}
