import 'package:water_bill_manager/app/app_core/extension/import_extension.dart';
import 'package:water_bill_manager/app/app_core/providers/locale_notifiers.dart';

class LanguageToggle extends ConsumerWidget {
  const LanguageToggle({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider);
    final isNepali = locale.languageCode == 'ne';

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'EN',
          style: TextStyle(
            fontWeight: isNepali ? FontWeight.normal : FontWeight.bold,
            color: isNepali
                ? Colors.grey
                : Theme.of(context).colorScheme.primary,
          ),
        ),
        Switch(
          value: isNepali,
          onChanged: (_) {
            ref.read(localeProvider.notifier).state = isNepali
                ? const Locale('en')
                : const Locale('ne');
          },
        ),
        Text(
          'NP',
          style: TextStyle(
            fontWeight: isNepali ? FontWeight.bold : FontWeight.normal,
            color: isNepali
                ? Theme.of(context).colorScheme.primary
                : Colors.grey,
          ),
        ),
      ],
    );
  }
}
