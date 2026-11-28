// lib/app/app_core/widgets/app_dropdown.dart

import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// A select field styled to sit beside [AppInput].
///
/// Wraps `DropdownButtonFormField2` rather than the Material original, which
/// drops a flat, full-width, square-cornered menu over the page and ignores
/// the rounded, tinted language the rest of these forms use. This one opens a
/// rounded card under the field, scrolls at a sensible height, and marks the
/// selected row.
///
/// Callers keep their own selection in state and pass it down. The package
/// drives selection through a [ValueListenable], so the notifier is held here
/// and kept in step with [value] — a detail worth hiding, since every caller
/// would otherwise have to own a notifier and dispose it.
class AppDropdown<T> extends StatefulWidget {
  const AppDropdown({
    super.key,
    required this.value,
    required this.items,
    required this.itemLabel,
    required this.onChanged,
    required this.hintText,
    this.label,
    this.errorText,
    this.prefixIcon,
    this.searchMatch,
    this.searchHintText = 'Search',
  });

  final T? value;
  final List<T> items;

  /// What to show for an item. Kept as a callback so models need no shared
  /// interface just to appear in a list.
  final String Function(T item) itemLabel;

  /// Null disables the field.
  final ValueChanged<T?>? onChanged;

  final String hintText;

  /// Drawn above the field, the way [AppInput] draws its own non-floating
  /// label — so a form that mixes inputs and selects reads as one column.
  /// Omit it where the hint alone is enough.
  final String? label;

  final String? errorText;
  final Widget? prefixIcon;

  /// Adds a search bar at the top of the open menu, filtering the items as
  /// you type. Supply the matcher — only the caller knows which of a model's
  /// fields someone would search by.
  ///
  /// `query` arrives trimmed and lowercased, so a matcher compares against
  /// `field.toLowerCase()` and never has to normalise the input itself.
  ///
  /// Leave null for short fixed lists (a province, a tariff plan), where
  /// scanning beats typing. Set it for lists long enough that a reader could
  /// not find a row by eye — households, staff.
  final bool Function(T item, String query)? searchMatch;

  /// Hint inside the menu's search bar. Ignored unless [searchMatch] is set.
  final String searchHintText;

  @override
  State<AppDropdown<T>> createState() => _AppDropdownState<T>();
}

class _AppDropdownState<T> extends State<AppDropdown<T>> {
  late final ValueNotifier<T?> _selected = ValueNotifier<T?>(widget.value);

  /// Only created for a searchable dropdown — the package treats a null
  /// controller as "this menu has no search bar".
  TextEditingController? _searchCtrl;

  @override
  void initState() {
    super.initState();
    if (widget.searchMatch != null) _searchCtrl = TextEditingController();
  }

  @override
  void didUpdateWidget(covariant AppDropdown<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    // The caller owns the selection; this only mirrors it. Reassigning on
    // every build would also be correct but would notify needlessly.
    if (widget.value != oldWidget.value) _selected.value = widget.value;
  }

  @override
  void dispose() {
    _selected.dispose();
    _searchCtrl?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasError = widget.errorText != null && widget.errorText!.isNotEmpty;

    OutlineInputBorder border(Color color, [double width = 1]) {
      return OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: color, width: width),
      );
    }

    final idle = theme.colorScheme.outline.withValues(alpha: 0.12);

    final searchMatch = widget.searchMatch;
    final searchCtrl = _searchCtrl;
    final DropdownSearchData<T>? searchData =
        (searchMatch == null || searchCtrl == null)
        ? null
        : DropdownSearchData<T>(
            searchController: searchCtrl,
            // Must match what the bar below actually occupies, or the menu
            // mis-measures its own height and scrolls to the wrong offset.
            searchBarWidgetHeight: 56,
            searchBarWidget: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
              child: SizedBox(
                height: 40,
                child: TextField(
                  controller: searchCtrl,
                  autofocus: true,
                  style: theme.textTheme.bodyMedium,
                  decoration: InputDecoration(
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                    hintText: widget.searchHintText,
                    hintStyle: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.4),
                    ),
                    prefixIcon: Icon(
                      Icons.search_rounded,
                      size: 18,
                      color: theme.colorScheme.onSurface.withValues(
                        alpha: 0.45,
                      ),
                    ),
                    prefixIconConstraints: const BoxConstraints(minWidth: 36),
                    filled: true,
                    fillColor: theme.colorScheme.surfaceContainerLow,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
            ),
            noResultsWidget: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              child: Text(
                'No matches',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            // The package lowercases the query only for its own default
            // matcher, so a custom one has to be handed a normalised string
            // or an uppercase keystroke would match nothing.
            //
            // DropdownItem exposes its value as nullable, but these items are
            // built from a non-null List<T> below, so the cast holds.
            searchMatchFn: (item, query) =>
                searchMatch(item.value as T, query.trim().toLowerCase()),
          );

    // The menu anchors to the dropdown button, and a prefix icon shrinks
    // that button to the space right of itself — which left the open menu
    // inset by the icon's width and narrower than the field it belongs to.
    // Pinning the icon to a known width is what makes the correction below
    // computable instead of guesswork.
    final hasPrefix = widget.prefixIcon != null;
    const prefixWidth = 44.0;

    final field = LayoutBuilder(
      builder: (context, constraints) => DropdownButtonFormField2<T>(
        valueListenable: _selected,
        isExpanded: true,
        onChanged: widget.onChanged,
        dropdownSearchData: searchData,
        // A query left behind would silently filter the list the next time the
        // menu opens, which reads as rows having gone missing.
        onMenuStateChange: (isOpen) {
          if (!isOpen) searchCtrl?.clear();
        },
        hint: Text(
          widget.hintText,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
          ),
        ),
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurface,
        ),
        decoration: InputDecoration(
          filled: true,
          fillColor: theme.colorScheme.surfaceContainerLow,
          errorText: widget.errorText,
          prefixIcon: widget.prefixIcon,
          prefixIconConstraints: hasPrefix
              ? const BoxConstraints(
                  minWidth: prefixWidth,
                  maxWidth: prefixWidth,
                )
              : null,
          // The field draws its own padding through buttonStyleData, so the
          // decoration contributes none of its own.
          contentPadding: EdgeInsets.zero,
          border: border(idle),
          enabledBorder: border(hasError ? theme.colorScheme.error : idle),
          focusedBorder: border(
            hasError ? theme.colorScheme.error : theme.colorScheme.primary,
            1.5,
          ),
          errorBorder: border(theme.colorScheme.error),
          focusedErrorBorder: border(theme.colorScheme.error, 1.5),
        ),
        buttonStyleData: const FormFieldButtonStyleData(
          height: 52,
          padding: EdgeInsets.only(left: 16, right: 10),
        ),
        iconStyleData: IconStyleData(
          icon: const Icon(Icons.keyboard_arrow_down_rounded),
          iconSize: 24,
          iconEnabledColor: theme.colorScheme.onSurfaceVariant,
          iconDisabledColor: theme.colorScheme.onSurfaceVariant.withValues(
            alpha: 0.4,
          ),
        ),
        dropdownStyleData: DropdownStyleData(
          // Push the menu back over the prefix icon and widen it to the
          // field's own box, so the two share an edge.
          width: constraints.hasBoundedWidth ? constraints.maxWidth : null,
          // Tall enough for a useful list, short enough to leave the field and
          // its label visible behind the menu.
          maxHeight: 280,
          padding: const EdgeInsets.symmetric(vertical: 6),
          offset: Offset(hasPrefix ? -prefixWidth : 0, -6),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: theme.colorScheme.outline.withValues(alpha: 0.15),
            ),
          ),
          elevation: 3,
          scrollbarTheme: ScrollbarThemeData(
            radius: const Radius.circular(20),
            thickness: WidgetStateProperty.all(4),
            thumbVisibility: WidgetStateProperty.all(true),
          ),
        ),
        menuItemStyleData: MenuItemStyleData(
          // A flat 16 either side, even when the field carries a prefix
          // icon. Indenting rows to line up with the field's own text looked
          // tidy on short labels but spent ~44px of every row on whitespace,
          // which is what pushed names like "Chandra Chamling Rai • Meter
          // MTR-JAL-…" into an ellipsis. Readable rows beat a shared edge.
          padding: const EdgeInsets.symmetric(horizontal: 16),
          overlayColor: WidgetStateProperty.all(
            theme.colorScheme.primary.withValues(alpha: 0.08),
          ),
          selectedMenuItemBuilder: (context, child) => Container(
            color: theme.colorScheme.primary.withValues(alpha: 0.1),
            child: child,
          ),
        ),
        items: [
          for (final item in widget.items)
            DropdownItem<T>(
              value: item,
              // Row height belongs to the item, not the menu, in this package.
              height: 48,
              child: Text(
                widget.itemLabel(item),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium,
              ),
            ),
        ],
      ),
    );

    if (widget.label == null) return field;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label!,
          style: theme.textTheme.labelMedium?.copyWith(
            fontWeight: FontWeight.w500,
            color: hasError
                ? theme.colorScheme.error
                : theme.colorScheme.outline,
          ),
        ),
        const SizedBox(height: 8),
        field,
      ],
    );
  }
}

/// An [AppDropdown] whose items come from a provider, for the lists a form
/// has to fetch before it can offer them — households, staff.
///
/// The field is present in every state rather than being swapped for a
/// spinner: a form that reflows as each list lands moves the control the
/// reader was reaching for. While the fetch is in flight the field shows
/// [loadingText] and does not open; if it fails it shows [failureText] in
/// the error slot and stays closed.
///
/// [locked] short-circuits all of that. A form arriving with its value
/// already decided — a household resolved from a QR scan — renders just that
/// one item and never watches the provider, so it neither waits for a fetch
/// of 200 rows nor depends on its value appearing in them.
class AppOptionsDropdown<T> extends ConsumerWidget {
  const AppOptionsDropdown({
    super.key,
    required this.optionsProvider,
    required this.value,
    required this.itemLabel,
    required this.onChanged,
    required this.hintText,
    required this.failureText,
    this.label,
    this.errorText,
    this.prefixIcon,
    this.searchMatch,
    this.searchHintText = 'Search',
    this.loadingText = 'Loading…',
    this.locked = false,
    this.lockedItem,
  });

  final FutureProvider<List<T>> optionsProvider;
  final T? value;
  final String Function(T item) itemLabel;
  final ValueChanged<T?> onChanged;

  final String hintText;

  /// Shown in the error slot when the options could not be fetched. Distinct
  /// from [errorText], which is the form's own validation message.
  final String failureText;

  final String? label;
  final String? errorText;
  final Widget? prefixIcon;

  final bool Function(T item, String query)? searchMatch;
  final String searchHintText;
  final String loadingText;

  /// Renders [lockedItem] alone and disables selection.
  final bool locked;
  final T? lockedItem;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (locked) {
      return AppDropdown<T>(
        label: label,
        hintText: hintText,
        errorText: errorText,
        prefixIcon: prefixIcon,
        value: value,
        items: [?lockedItem],
        itemLabel: itemLabel,
        onChanged: null,
      );
    }

    final options = ref.watch(optionsProvider);

    return AppDropdown<T>(
      label: label,
      hintText: options.isLoading ? loadingText : hintText,
      errorText: options.hasError ? failureText : errorText,
      prefixIcon: prefixIcon,
      value: value,
      items: options.value ?? <T>[],
      itemLabel: itemLabel,
      // Search only once there is something to search.
      searchMatch: options.hasValue ? searchMatch : null,
      searchHintText: searchHintText,
      // null disables the field, which is what both a pending fetch and a
      // failed one should do.
      onChanged: options.hasValue ? onChanged : null,
    );
  }
}
