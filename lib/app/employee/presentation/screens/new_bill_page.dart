import 'package:flutter/material.dart';
import 'package:water_bill_manager/app/employee/presentation/screens/create_bill_page.dart';
import 'package:water_bill_manager/app/employee/presentation/screens/scan_bill_page.dart';

class NewBillPage extends StatelessWidget {
  const NewBillPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('New Bill')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'How would you like to add a bill?',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Choose an option below to get started.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.textTheme.bodySmall?.color?.withOpacity(0.6),
              ),
            ),
            const SizedBox(height: 32),
            _BillOptionCard(
              icon: Icons.edit_note_outlined,
              title: 'Generate Bill',
              subtitle: 'Manually fill in the bill details',
              variant: _OptionVariant.primary,
              onTap: () => showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                useSafeArea:
                    false, // ← SafeArea is handled inside CreateBillPage
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                ),
                builder: (_) => const CreateBillPage(),
              ),
            ),
            const SizedBox(height: 16),
            _BillOptionCard(
              icon: Icons.qr_code_scanner,
              title: 'Scan Bill QR',
              subtitle: 'Scan a QR code to auto-fill bill info',
              variant: _OptionVariant.secondary,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ScanBillPage()),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

enum _OptionVariant { primary, secondary }

class _BillOptionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final _OptionVariant variant;
  final VoidCallback onTap;

  const _BillOptionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.variant,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final Color color = variant == _OptionVariant.primary
        ? theme.colorScheme.primary
        : theme.colorScheme.secondary;

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: color, size: 26),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.textTheme.bodySmall?.color?.withOpacity(
                          0.6,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios,
                size: 16,
                color: theme.textTheme.bodySmall?.color?.withOpacity(0.4),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
