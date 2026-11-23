// lib/app/comitee/features/admin_profile/screens/help_support_page.dart

import 'package:flutter/services.dart';
import 'package:water_bill_manager/app/app_core/constants/organisation.dart';
import 'package:water_bill_manager/app/app_core/extension/core_route_extension.dart';
import 'package:water_bill_manager/app/app_core/widgets/dashboard_widgets.dart'
    show committeeAddress, committeePhone;
import 'package:water_bill_manager/app/app_core/widgets/form_app_bar.dart';

/// Contact details and common questions.
///
/// The only one of the profile sub-pages that is finished rather than
/// pending: everything here is already known to the app, so it needs no API
/// and carries no "cannot save yet" notice. The committee's own contact
/// details come from the same constants the dashboard shows.
class HelpSupportPage extends ConsumerWidget {
  const HelpSupportPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final s = ref.watch(stringsProvider);
    final bottomPadding = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: FormAppBar(s.helpAndSupport),
      body: ListView(
        padding: EdgeInsets.fromLTRB(20, 16, 20, 20 + bottomPadding),
        children: [
          _SectionTitle(text: 'Contact the committee', theme: theme),
          const SizedBox(height: 12),

          _ContactRow(
            theme: theme,
            icon: Icons.apartment_rounded,
            label: 'Office',
            value: kOrganisationName,
          ),
          const SizedBox(height: 10),
          _ContactRow(
            theme: theme,
            icon: Icons.location_on_outlined,
            label: 'Address',
            value: committeeAddress,
          ),
          const SizedBox(height: 10),
          _ContactRow(
            theme: theme,
            icon: Icons.call_outlined,
            label: 'Phone',
            value: committeePhone,
            // No dialler: url_launcher is not a dependency, and copying is
            // the one action that works everywhere without adding one.
            onCopy: () async {
              await Clipboard.setData(
                const ClipboardData(text: committeePhone),
              );
              if (!context.mounted) return;
              SnackbarService.showTop(
                context,
                'Phone number copied',
                icon: Icons.copy_rounded,
              );
            },
          ),

          const SizedBox(height: 28),
          _SectionTitle(text: 'Common questions', theme: theme),
          const SizedBox(height: 12),

          ..._faqs.map(
            (faq) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _FaqTile(theme: theme, question: faq.$1, answer: faq.$2),
            ),
          ),

          const SizedBox(height: 24),
          Center(
            child: Text(
              'Developed by EliteSpace',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Answers to what the committee actually asks, drawn from how the app
/// behaves rather than invented — each one matches something implemented.
const List<(String, String)> _faqs = [
  (
    'The printer feeds paper but prints nothing',
    'Check it is the 58 mm Bluetooth printer and that it is paired in '
        'Android Bluetooth settings. Use the test page button beside the '
        'printer in the print sheet to confirm it responds.',
  ),
  (
    'Why do some amounts look lower than expected?',
    'Totals on the dashboard add up the page of records currently loaded, '
        'not the whole year. Open the matching list to see the full figures.',
  ),
  (
    'How do I switch the app to Nepali?',
    'Tap the EN / ने pill at the top of any screen. Dates and figures switch '
        'to Bikram Sambat and Devanagari digits along with the labels.',
  ),
  (
    'A consumer does not appear on the map',
    'That household has no coordinates saved. Open it from the consumer '
        'list and set the location, or add it when registering the house.',
  ),
  (
    'How do I add a new staff member?',
    'Profile → Manage Employees → the add button. Accounts are created by '
        'the committee; staff cannot sign themselves up.',
  ),
];

// ── Pieces ────────────────────────────────────────────────────────────────────

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.text, required this.theme});

  final String text;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 16,
          decoration: BoxDecoration(
            color: theme.colorScheme.primary,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          text,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}

class _ContactRow extends StatelessWidget {
  const _ContactRow({
    required this.theme,
    required this.icon,
    required this.label,
    required this.value,
    this.onCopy,
  });

  final ThemeData theme;
  final IconData icon;
  final String label;
  final String value;
  final VoidCallback? onCopy;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(14, 12, onCopy == null ? 14 : 6, 12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.1),
        ),
      ),
      child: Row(
        children: [
          Icon(icon, size: 20, color: theme.colorScheme.primary),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          if (onCopy != null)
            IconButton(
              tooltip: 'Copy',
              onPressed: onCopy,
              icon: const Icon(Icons.copy_rounded, size: 18),
            ),
        ],
      ),
    );
  }
}

class _FaqTile extends StatelessWidget {
  const _FaqTile({
    required this.theme,
    required this.question,
    required this.answer,
  });

  final ThemeData theme;
  final String question;
  final String answer;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.1),
        ),
      ),
      child: Theme(
        // The default ExpansionTile draws a divider above and below when
        // open, which fights the card border it sits inside.
        data: theme.copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          shape: const Border(),
          collapsedShape: const Border(),
          tilePadding: const EdgeInsets.symmetric(horizontal: 14),
          childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
          expandedCrossAxisAlignment: CrossAxisAlignment.start,
          title: Text(
            question,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          children: [
            Text(
              answer,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                height: 1.45,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
