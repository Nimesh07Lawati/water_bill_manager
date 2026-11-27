// lib/app/app_core/widgets/app_dropdown.dart

import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';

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

  @override
  State<AppDropdown<T>> createState() => _AppDropdownState<T>();
}

class _AppDropdownState<T> extends State<AppDropdown<T>> {
  late final ValueNotifier<T?> _selected = ValueNotifier<T?>(widget.value);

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

    final field = DropdownButtonFormField2<T>(
      valueListenable: _selected,
      isExpanded: true,
      onChanged: widget.onChanged,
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
        // Tall enough for a useful list, short enough to leave the field and
        // its label visible behind the menu.
        maxHeight: 280,
        padding: const EdgeInsets.symmetric(vertical: 6),
        offset: const Offset(0, -6),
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
