import 'package:water_bill_manager/app/app_core/extension/core_route_extension.dart';
import 'package:water_bill_manager/app/app_core/providers/theme_mode_providers.dart';

class ThemeModeToggle extends ConsumerWidget {
  const ThemeModeToggle({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final isDark = themeMode == ThemeMode.dark;

    return SwitchListTile(
      title: const Text('Dark mode'),
      value: isDark,
      onChanged: (_) => ref.read(themeModeProvider.notifier).toggle(),
      secondary: Icon(isDark ? Icons.dark_mode : Icons.light_mode),
    );
  }
}
