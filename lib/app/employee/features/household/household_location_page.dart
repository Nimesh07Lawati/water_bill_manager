// lib/app/employee/features/household/household_location_page.dart

import 'package:water_bill_manager/app/app_core/extension/core_route_extension.dart';
import 'package:water_bill_manager/app/employee/core/widgets/house_hold_map_view.dart';
import 'package:water_bill_manager/app/employee/features/home/data/house_hold_model.dart';
import 'package:water_bill_manager/app/employee/features/household/house_hold_list_provider.dart';

/// One consumer's location on the map, opened from a consumer row.
///
/// Shows the whole loaded household list rather than a lone pin — the
/// neighbouring houses are the context that makes a location useful to a
/// meter reader, and it keeps the map's search and 'Fit all households'
/// controls meaningful. [HouseholdMapView.focusedHouseholdId] is what makes
/// the camera open on this one.
class HouseholdLocationPage extends ConsumerWidget {
  const HouseholdLocationPage({super.key, required this.household});

  final HouseholdItem household;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    // Already in memory: whoever navigated here was looking at this list.
    // If it somehow isn't — a deep link, a provider disposed in between —
    // fall back to the household that was handed over, so the map still
    // shows the pin the user asked for.
    final loaded = ref.watch(householdListProvider).value?.items;
    final items = (loaded != null && loaded.any((i) => i.id == household.id))
        ? loaded
        : [household];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          household.consumerName.isNotEmpty
              ? household.consumerName
              : 'Location',
        ),
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SafeArea(
        child: HouseholdMapView(items: items, focusedHouseholdId: household.id),
      ),
    );
  }
}
