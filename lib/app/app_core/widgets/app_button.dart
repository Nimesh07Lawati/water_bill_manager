import 'package:flutter/material.dart';
import 'package:water_bill_manager/app/app_core/constants/theme/app_text_style.dart';

enum AppButtonVariant { filled, outlined }

class AppButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final AppButtonVariant variant;
  final Widget? icon;
  final double verticalPadding;
  final Color? color; // NEW

  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.variant = AppButtonVariant.filled,
    this.icon,
    this.verticalPadding = 16,
    this.color, // NEW
  });

  const AppButton.outlined({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.icon,
    this.verticalPadding = 14,
    this.color, // NEW
  }) : variant = AppButtonVariant.outlined;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final effectiveColor = color ?? theme.colorScheme.primary;

    final buttonStyle = variant == AppButtonVariant.filled
        ? ElevatedButton.styleFrom(
            backgroundColor: color != null ? effectiveColor : null,
            foregroundColor: color != null ? theme.colorScheme.onPrimary : null,
            padding: EdgeInsets.symmetric(vertical: verticalPadding),
            textStyle: AppTypography.apply(
              const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
            ),
          )
        : OutlinedButton.styleFrom(
            foregroundColor: color != null ? effectiveColor : null,
            padding: EdgeInsets.symmetric(vertical: verticalPadding),
            side: BorderSide(
              color: color != null
                  ? effectiveColor
                  : theme.colorScheme.outline.withValues(alpha: 0.3),
            ),
            textStyle: AppTypography.apply(
              const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
            ),
          );

    final child = isLoading
        ? SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              valueColor: AlwaysStoppedAnimation<Color>(
                variant == AppButtonVariant.filled
                    ? (color != null
                          ? theme.colorScheme.onPrimary
                          : theme.colorScheme.onPrimary)
                    : effectiveColor,
              ),
            ),
          )
        : icon != null
        ? Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [icon!, const SizedBox(width: 10), Text(label)],
          )
        : Text(label);

    return SizedBox(
      width: double.infinity,
      child: variant == AppButtonVariant.filled
          ? ElevatedButton(
              onPressed: isLoading ? null : onPressed,
              style: buttonStyle,
              child: child,
            )
          : OutlinedButton(
              onPressed: isLoading ? null : onPressed,
              style: buttonStyle,
              child: child,
            ),
    );
  }
}
