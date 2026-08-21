import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AppInput extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasError = errorText != null && errorText!.isNotEmpty;
    final borderRadius = BorderRadius.circular(24);

    // The color the input field itself uses for its border/outline.
    // Non-floating labels reuse this so the label matches the field styling.
    final fieldColor = hasError
        ? theme.colorScheme.error
        : theme.colorScheme.outline;

    final defaultLabelStyle = theme.textTheme.labelMedium?.copyWith(
      fontWeight: FontWeight.w500,
      color: fieldColor,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!floatingLabel) ...[
          Text(label, style: labelStyle ?? defaultLabelStyle),
          const SizedBox(height: 8),
        ],
        GestureDetector(
          onTap: readOnly ? onTap : null,
          child: AbsorbPointer(
            absorbing: readOnly && onTap != null,
            child: TextField(
              controller: controller,
              focusNode: focusNode,
              onEditingComplete: onEditingComplete,
              textCapitalization: textCapitalization,
              onTapOutside: (_) =>
                  FocusManager.instance.primaryFocus?.unfocus(),
              obscureText: obscureText,
              keyboardType: keyboardType,
              textInputAction: textInputAction,
              onChanged: onChanged,
              readOnly: readOnly,
              maxLines: maxLines,
              maxLength: maxLength,
              inputFormatters: inputFormatters,
              autocorrect: autocorrect,
              enableSuggestions: enableSuggestions,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurface,
                letterSpacing: letterSpacing,
              ),
              decoration: InputDecoration(
                label: floatingLabel ? Text(label) : null,
                labelStyle: floatingLabel
                    ? (labelStyle ?? defaultLabelStyle)
                    : null,
                floatingLabelStyle: floatingLabel
                    ? (labelStyle ?? defaultLabelStyle)?.copyWith(
                        color: hasError
                            ? theme.colorScheme.error
                            : theme.colorScheme.primary,
                      )
                    : null,
                hintText: floatingLabel ? null : hintText,
                hintStyle: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.4),
                ),
                counterText: maxLength != null ? '' : null,
                prefixIcon: prefixIcon != null
                    ? IconTheme(
                        data: IconThemeData(
                          color: hasError
                              ? theme.colorScheme.error
                              : theme.colorScheme.onSurface.withValues(
                                  alpha: 0.45,
                                ),
                          size: 20,
                        ),
                        child: prefixIcon!,
                      )
                    : null,
                suffixIcon: suffixIcon,
                filled: true,
                fillColor: hasError
                    ? theme.colorScheme.error.withValues(alpha: 0.06)
                    : Colors.transparent,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 16,
                ),
                border: OutlineInputBorder(
                  borderRadius: borderRadius,
                  borderSide: BorderSide(
                    color: theme.colorScheme.outline.withValues(alpha: 0.4),
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: borderRadius,
                  borderSide: BorderSide(
                    color: hasError
                        ? theme.colorScheme.error
                        : theme.colorScheme.outline.withValues(alpha: 0.4),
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
            errorText!,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.error,
            ),
          ),
        ],
      ],
    );
  }
}
