import 'package:flutter/material.dart';

enum ReportType {
  consumer,
  billCollection,
  income,
  expense,
  annualSummary,
  meterReadings,
}

/// Fully-resolved config for one report type — label is already
/// localized by the caller, so this widget needs no AppStrings import.
class ReportTypeConfig {
  const ReportTypeConfig({
    required this.type,
    required this.label,
    required this.icon,
    required this.color,
  });

  final ReportType type;
  final String label;
  final IconData icon;
  final Color color;
}

bool reportTypeNeedsConsumerFilter(ReportType type) =>
    type == ReportType.consumer ||
    type == ReportType.billCollection ||
    type == ReportType.meterReadings;

ReportTypeConfig reportTypeConfigFor(
  List<ReportTypeConfig> types,
  ReportType type,
) => types.firstWhere((r) => r.type == type);

class ReportTypeSelector extends StatelessWidget {
  const ReportTypeSelector({
    super.key,
    required this.types,
    required this.selected,
    required this.onChanged,
  });

  final List<ReportTypeConfig> types;
  final ReportType selected;
  final ValueChanged<ReportType> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final activeColor = reportTypeConfigFor(types, selected).color;

    return DropdownButtonFormField<ReportType>(
      initialValue: selected,
      isExpanded: true,
      icon: Icon(Icons.expand_more_rounded, color: activeColor),
      decoration: InputDecoration(
        filled: true,
        fillColor: activeColor.withValues(alpha: 0.06),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(
            color: theme.colorScheme.outline.withValues(alpha: 0.15),
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: activeColor.withValues(alpha: 0.4)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: activeColor, width: 1.5),
        ),
      ),
      selectedItemBuilder: (context) => types.map((r) {
        return Row(
          children: [
            Icon(r.icon, size: 20, color: r.color),
            const SizedBox(width: 10),
            Text(
              r.label,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: r.color,
              ),
            ),
          ],
        );
      }).toList(),
      items: types.map((r) {
        return DropdownMenuItem(
          value: r.type,
          child: Row(
            children: [
              Icon(r.icon, size: 18, color: r.color),
              const SizedBox(width: 10),
              Text(r.label),
            ],
          ),
        );
      }).toList(),
      onChanged: (value) {
        if (value != null) onChanged(value);
      },
    );
  }
}
