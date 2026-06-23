import 'package:flutter/material.dart';
import 'package:water_bill_manager/app/employee/core/constants/app_colors.dart';

class ShareSheet extends StatelessWidget {
  final VoidCallback onShareImage;
  final VoidCallback onShareText;
  final VoidCallback onCopy;

  const ShareSheet({
    super.key,
    required this.onShareImage,
    required this.onShareText,
    required this.onCopy,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: theme.colorScheme.onSurface.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Share Bill',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Choose how you want to share this bill',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.textTheme.bodySmall?.color?.withOpacity(0.55),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                _ShareOption(
                  icon: Icons.image_outlined,
                  label: 'Share QR\nImage',
                  color: theme.colorScheme.primary,
                  onTap: () {
                    Navigator.pop(context);
                    onShareImage();
                  },
                ),
                const SizedBox(width: 12),
                _ShareOption(
                  icon: Icons.message_outlined,
                  label: 'Share as\nText',
                  color: AppColors.success,
                  onTap: () {
                    Navigator.pop(context);
                    onShareText();
                  },
                ),
                const SizedBox(width: 12),
                _ShareOption(
                  icon: Icons.copy_outlined,
                  label: 'Copy\nDetails',
                  color: AppColors.warning,
                  onTap: () {
                    Navigator.pop(context);
                    onCopy();
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ShareOption extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ShareOption({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: color.withOpacity(0.08),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: color.withOpacity(0.2)),
          ),
          child: Column(
            children: [
              Icon(icon, color: color, size: 28),
              const SizedBox(height: 8),
              Text(
                label,
                textAlign: TextAlign.center,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w600,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Helper function to show the share sheet
void showShareSheet({
  required BuildContext context,
  required VoidCallback onShareImage,
  required VoidCallback onShareText,
  required VoidCallback onCopy,
}) {
  showModalBottomSheet(
    context: context,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => ShareSheet(
      onShareImage: onShareImage,
      onShareText: onShareText,
      onCopy: onCopy,
    ),
  );
}
