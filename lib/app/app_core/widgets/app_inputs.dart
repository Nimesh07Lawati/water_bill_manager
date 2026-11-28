import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AppInput extends StatefulWidget {
  final String label;
  final String? hintText;
  final TextEditingController? controller;
  final bool obscureText;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final String? errorText;
  final TextInputType? keyboardType;
  final ValueChanged<String>? onChanged;
  final bool readOnly;
  final VoidCallback? onTap;
  final int maxLines;
  final int? maxLength;
  final List<TextInputFormatter>? inputFormatters;
  final double? letterSpacing;
  final TextInputAction? textInputAction;
  final FocusNode? focusNode;
  final VoidCallback? onEditingComplete;
  final TextStyle? labelStyle;
  final bool autocorrect;
  final bool enableSuggestions;
  final TextCapitalization textCapitalization;
  final bool floatingLabel;

  const AppInput({
    super.key,
    required this.label,
    this.hintText,
    this.controller,
    this.obscureText = false,
    this.prefixIcon,
    this.suffixIcon,
    this.errorText,
    this.keyboardType,
    this.onChanged,
    this.readOnly = false,
    this.onTap,
    this.maxLines = 1,
    this.maxLength,
    this.inputFormatters,
    this.letterSpacing,
    this.textInputAction,
    this.focusNode,
    this.onEditingComplete,
    this.labelStyle,
    this.autocorrect = false,
    this.enableSuggestions = true,
    this.textCapitalization = TextCapitalization.none,
    this.floatingLabel = false,
  });

  @override
  State<AppInput> createState() => _AppInputState();
}

class _AppInputState extends State<AppInput> {
  FocusNode? _internalFocusNode;
  bool _isFocused = false;

  FocusNode get _focusNode => widget.focusNode ?? _internalFocusNode!;

  @override
  void initState() {
    super.initState();
    // Only create our own FocusNode if the caller didn't pass one.
    if (widget.focusNode == null) {
      _internalFocusNode = FocusNode();
    }
    _focusNode.addListener(_handleFocusChange);
  }

  @override
  void didUpdateWidget(covariant AppInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      // Swap listeners if the caller starts/stops passing their own node.
      (oldWidget.focusNode ?? _internalFocusNode)?.removeListener(
        _handleFocusChange,
      );
      if (widget.focusNode == null && _internalFocusNode == null) {
        _internalFocusNode = FocusNode();
      }
      _focusNode.addListener(_handleFocusChange);
    }
  }

  void _handleFocusChange() {
    if (_isFocused != _focusNode.hasFocus) {
      setState(() => _isFocused = _focusNode.hasFocus);
    }
  }

  @override
  void dispose() {
    _focusNode.removeListener(_handleFocusChange);
    _internalFocusNode?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasError = widget.errorText != null && widget.errorText!.isNotEmpty;
    final borderRadius = BorderRadius.circular(18);

    // The color the input field itself uses for its border/outline.
    // Non-floating labels reuse this so the label matches the field styling.
    final fieldColor = hasError
        ? theme.colorScheme.error
        : theme.colorScheme.outline;

    final defaultLabelStyle = theme.textTheme.labelMedium?.copyWith(
      fontWeight: FontWeight.w500,
      color: fieldColor,
    );

    // Icon follows the same state as the border: error > focused > default.
    final iconColor = hasError
        ? theme.colorScheme.error
        : _isFocused
        ? theme.colorScheme.primary
        : theme.colorScheme.onSurface.withValues(alpha: 0.45);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!widget.floatingLabel) ...[
          Text(widget.label, style: widget.labelStyle ?? defaultLabelStyle),
          const SizedBox(height: 8),
        ],
        GestureDetector(
          onTap: widget.readOnly ? widget.onTap : null,
          child: AbsorbPointer(
            absorbing: widget.readOnly && widget.onTap != null,
            child: TextField(
              controller: widget.controller,
              focusNode: _focusNode,
              onEditingComplete: widget.onEditingComplete,
              textCapitalization: widget.textCapitalization,
              onTapOutside: (_) =>
                  FocusManager.instance.primaryFocus?.unfocus(),
              obscureText: widget.obscureText,
              keyboardType: widget.keyboardType,
              textInputAction: widget.textInputAction,
              onChanged: widget.onChanged,
              readOnly: widget.readOnly,
              maxLines: widget.maxLines,
              maxLength: widget.maxLength,
              inputFormatters: widget.inputFormatters,
              autocorrect: widget.autocorrect,
              enableSuggestions: widget.enableSuggestions,
              cursorColor: theme.colorScheme.primary,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurface,
                letterSpacing: widget.letterSpacing,
              ),
              decoration: InputDecoration(
                label: widget.floatingLabel ? Text(widget.label) : null,
                // At rest a floating label sits inside the field, reading as
                // the hint — so it takes the prefix icon's colour rather than
                // the heavier `outline` the labels drawn above a field use.
                // Both then move together: muted, primary on focus, error on
                // error.
                labelStyle: widget.floatingLabel
                    ? (widget.labelStyle ??
                          defaultLabelStyle?.copyWith(color: iconColor))
                    : null,
                floatingLabelStyle: widget.floatingLabel
                    ? (widget.labelStyle ?? defaultLabelStyle)?.copyWith(
                        color: hasError
                            ? theme.colorScheme.error
                            : theme.colorScheme.primary,
                      )
                    : null,
                hintText: widget.floatingLabel ? null : widget.hintText,
                hintStyle: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.35),
                ),
                counterText: widget.maxLength != null ? '' : null,
                prefixIcon: widget.prefixIcon != null
                    ? IconTheme(
                        data: IconThemeData(color: iconColor, size: 20),
                        child: widget.prefixIcon!,
                      )
                    : null,
                suffixIcon: widget.suffixIcon,
                filled: true,
                fillColor: hasError
                    ? theme.colorScheme.error.withValues(alpha: 0.06)
                    : theme.colorScheme.surfaceContainerLow,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 16,
                ),
                border: OutlineInputBorder(
                  borderRadius: borderRadius,
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: borderRadius,
                  borderSide: BorderSide(
                    color: hasError
                        ? theme.colorScheme.error
                        : theme.colorScheme.outline.withValues(alpha: 0.18),
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: borderRadius,
                  borderSide: BorderSide(
                    color: hasError
                        ? theme.colorScheme.error
                        : theme.colorScheme.primary,
                    width: 1.5,
                  ),
                ),
                errorBorder: OutlineInputBorder(
                  borderRadius: borderRadius,
                  borderSide: BorderSide(color: theme.colorScheme.error),
                ),
                focusedErrorBorder: OutlineInputBorder(
                  borderRadius: borderRadius,
                  borderSide: BorderSide(
                    color: theme.colorScheme.error,
                    width: 1.5,
                  ),
                ),
              ),
            ),
          ),
        ),
        if (hasError) ...[
          const SizedBox(height: 6),
          Text(
            widget.errorText!,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.error,
            ),
          ),
        ],
      ],
    );
  }
}

/// Compact search bar for the list pages — consumers, bills, payments.
///
/// Owns its controller and its clear button, so a page only has to keep the
/// query string and filter its own list in [onChanged]. Filtering is the
/// caller's job on purpose: the three pages search different fields.
///
/// Deliberately not an [AppInput]. That one is form furniture — a label
/// stacked above it, 18px corners and the taller tap target a form row
/// wants. This sits directly above a list and has to stay out of its way.
class AppSearchField extends StatefulWidget {
  const AppSearchField({
    super.key,
    required this.hintText,
    required this.onChanged,
  });

  final String hintText;

  /// Fires on every keystroke and on clear. No debounce: these pages filter
  /// a list already in memory, so the work is a single pass over a few dozen
  /// records and a timer would only add lag to something already instant.
  final ValueChanged<String> onChanged;

  @override
  State<AppSearchField> createState() => _AppSearchFieldState();
}

class _AppSearchFieldState extends State<AppSearchField> {
  final _controller = TextEditingController();
  bool _hasText = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleChanged(String value) {
    final hasText = value.isNotEmpty;
    // Rebuild only when the clear button has to appear or disappear. Every
    // other keystroke is the page's business, not this widget's.
    if (hasText != _hasText) {
      setState(() => _hasText = hasText);
    }
    widget.onChanged(value);
  }

  void _clear() {
    _controller.clear();
    _handleChanged('');
    FocusManager.instance.primaryFocus?.unfocus();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // Matches the chat list's search pill: fully rounded, hairline outline,
    // vertical-only content padding with the prefix icon supplying the left
    // inset. Keep the two in step — they are the app's only search bars.
    final borderRadius = BorderRadius.circular(24);

    return TextField(
      controller: _controller,
      onChanged: _handleChanged,
      textInputAction: TextInputAction.search,
      onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
      autocorrect: false,
      cursorColor: theme.colorScheme.primary,
      style: theme.textTheme.bodyMedium?.copyWith(
        color: theme.colorScheme.onSurface,
      ),
      decoration: InputDecoration(
        isDense: true,
        hintText: widget.hintText,
        hintStyle: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurface.withValues(alpha: 0.4),
        ),
        prefixIcon: Icon(
          Icons.search_rounded,
          size: 20,
          color: theme.colorScheme.onSurface.withValues(alpha: 0.45),
        ),
        // Occupies no space until there is something to clear, so the hint
        // keeps the full width of the field.
        suffixIcon: _hasText
            ? IconButton(
                icon: const Icon(Icons.close_rounded, size: 18),
                color: theme.colorScheme.onSurfaceVariant,
                onPressed: _clear,
                tooltip: 'Clear',
                visualDensity: VisualDensity.compact,
              )
            : null,
        filled: true,
        fillColor: theme.colorScheme.surfaceContainerLow,
        contentPadding: const EdgeInsets.symmetric(vertical: 12),
        border: OutlineInputBorder(
          borderRadius: borderRadius,
          borderSide: BorderSide(
            color: theme.colorScheme.outline.withValues(alpha: 0.15),
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: borderRadius,
          borderSide: BorderSide(
            color: theme.colorScheme.outline.withValues(alpha: 0.15),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: borderRadius,
          borderSide: BorderSide(color: theme.colorScheme.primary),
        ),
      ),
    );
  }
}
