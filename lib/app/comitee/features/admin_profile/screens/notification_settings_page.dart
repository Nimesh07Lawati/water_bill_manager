// lib/app/comitee/features/admin_profile/screens/notification_settings_page.dart

import 'package:water_bill_manager/app/app_core/extension/core_route_extension.dart';
import 'package:water_bill_manager/app/app_core/widgets/feature_pending_notice.dart';
import 'package:water_bill_manager/app/app_core/widgets/form_app_bar.dart';

/// Which push notifications the admin wants.
///
/// The switches move, so the screen is reviewable, but nothing reads them.
/// Firebase Messaging is wired up and delivering — see NotificationService —
/// what is missing is anywhere to store a per-user preference, so the app
/// still receives everything the server sends regardless of these.
class NotificationSettingsPage extends ConsumerStatefulWidget {
  const NotificationSettingsPage({super.key});

  @override
  ConsumerState<NotificationSettingsPage> createState() =>
      _NotificationSettingsPageState();
}

class _NotificationSettingsPageState
    extends ConsumerState<NotificationSettingsPage> {
  // Defaults are "everything on", matching what actually happens today.
  final Map<String, bool> _enabled = {
    'bills': true,
    'payments': true,
    'overdue': true,
    'chat': true,
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = ref.watch(stringsProvider);
    final bottomPadding = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: FormAppBar(s.notifications),
      body: ListView(
        padding: EdgeInsets.fromLTRB(20, 16, 20, 20 + bottomPadding),
        children: [
          const FeaturePendingNotice(
            message:
                'There is nowhere to store these preferences yet, so they '
                'reset when you leave and every notification still arrives.',
          ),
          const SizedBox(height: 20),

          _NotificationToggle(
            theme: theme,
            icon: Icons.receipt_long_rounded,
            title: 'Bills generated',
            subtitle: 'When a new water bill is issued',
            value: _enabled['bills']!,
            onChanged: (v) => setState(() => _enabled['bills'] = v),
          ),
          const SizedBox(height: 12),
          _NotificationToggle(
            theme: theme,
            icon: Icons.payments_rounded,
            title: 'Payments received',
            subtitle: 'When a consumer pays a bill',
            value: _enabled['payments']!,
            onChanged: (v) => setState(() => _enabled['payments'] = v),
          ),
          const SizedBox(height: 12),
          _NotificationToggle(
            theme: theme,
            icon: Icons.assignment_late_rounded,
            title: 'Overdue reminders',
            subtitle: 'When a bill passes its due date',
            value: _enabled['overdue']!,
            onChanged: (v) => setState(() => _enabled['overdue'] = v),
          ),
          const SizedBox(height: 12),
          _NotificationToggle(
            theme: theme,
            icon: Icons.chat_bubble_outline_rounded,
            title: 'Chat messages',
            subtitle: 'When someone messages you',
            value: _enabled['chat']!,
            onChanged: (v) => setState(() => _enabled['chat'] = v),
          ),
        ],
      ),
    );
  }
}

class _NotificationToggle extends StatelessWidget {
  const _NotificationToggle({
    required this.theme,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final ThemeData theme;
  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 8, 10),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.1),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: theme.colorScheme.primary.withValues(alpha: 0.1),
            ),
            child: Icon(icon, color: theme.colorScheme.primary, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                  ),
                ),
              ],
            ),
          ),
          Switch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}
