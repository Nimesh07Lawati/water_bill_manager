import 'package:dropdown_button2/dropdown_button2.dart';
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

/// Picks which report the page is showing.
///
/// Built on `DropdownButtonFormField2`, matching the consumer filter beside
/// it: a rounded menu card tinted with the active report's colour rather
/// than Material's flat full-width sheet.
class ReportTypeSelector extends StatefulWidget {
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
  State<ReportTypeSelector> createState() => _ReportTypeSelectorState();
}

class _ReportTypeSelectorState extends State<ReportTypeSelector> {
  /// The package drives selection through a [ValueListenable]; the page
  /// still owns the choice, so this only mirrors it.
  late final ValueNotifier<ReportType?> _selected = ValueNotifier<ReportType?>(
    widget.selected,
  );

  @override
  void didUpdateWidget(covariant ReportTypeSelector oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selected != oldWidget.selected) {
      _selected.value = widget.selected;
    }
  }

  @override
  void dispose() {
    _selected.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final types = widget.types;
    final activeColor = reportTypeConfigFor(types, widget.selected).color;

    OutlineInputBorder border(Color color, [double width = 1]) {
      return OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: color, width: width),
      );
    }

    return DropdownButtonFormField2<ReportType>(
      valueListenable: _selected,
      isExpanded: true,
      decoration: InputDecoration(
        filled: true,
        fillColor: activeColor.withValues(alpha: 0.06),
        // The field draws its own padding through buttonStyleData.
        contentPadding: EdgeInsets.zero,
        border: border(theme.colorScheme.outline.withValues(alpha: 0.15)),
        enabledBorder: border(activeColor.withValues(alpha: 0.4)),
        focusedBorder: border(activeColor, 1.5),
      ),
      buttonStyleData: const FormFieldButtonStyleData(
        height: 52,
        padding: EdgeInsets.only(left: 14, right: 10),
      ),
      iconStyleData: IconStyleData(
        icon: Icon(Icons.expand_more_rounded, color: activeColor),
        openMenuIcon: Icon(Icons.expand_less_rounded, color: activeColor),
        iconSize: 24,
      ),
      dropdownStyleData: DropdownStyleData(
        maxHeight: 320,
        padding: const EdgeInsets.symmetric(vertical: 6),
        offset: const Offset(0, -6),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: activeColor.withValues(alpha: 0.2)),
        ),
        elevation: 3,
        scrollbarTheme: ScrollbarThemeData(
          radius: const Radius.circular(20),
          thickness: WidgetStateProperty.all(4),
          thumbVisibility: WidgetStateProperty.all(true),
        ),
      ),
      menuItemStyleData: MenuItemStyleData(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        overlayColor: WidgetStateProperty.all(
          activeColor.withValues(alpha: 0.08),
        ),
        selectedMenuItemBuilder: (context, child) =>
            Container(color: activeColor.withValues(alpha: 0.1), child: child),
      ),
      // Closed, the field carries the report's own colour at full strength;
      // in the menu each row keeps its colour on the icon alone so the list
      // does not read as six competing labels.
      selectedItemBuilder: (context) => types
          .map(
            (r) => _TypeRow(
              config: r,
              iconSize: 20,
              textStyle: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: r.color,
              ),
            ),
          )
          .toList(),
      items: types
          .map(
            (r) => DropdownItem<ReportType>(
              value: r.type,
              height: 48,
              child: _TypeRow(
                config: r,
                iconSize: 18,
                textStyle: theme.textTheme.bodyMedium,
              ),
            ),
          )
          .toList(),
      onChanged: (value) {
        if (value != null) widget.onChanged(value);
      },
    );
  }
}

/// One report type — its icon in its own colour, then the label.
class _TypeRow extends StatelessWidget {
  const _TypeRow({
    required this.config,
    required this.iconSize,
    required this.textStyle,
  });

  final ReportTypeConfig config;
  final double iconSize;
  final TextStyle? textStyle;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(config.icon, size: iconSize, color: config.color),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            config.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textStyle,
          ),
        ),
      ],
    );
  }
}
