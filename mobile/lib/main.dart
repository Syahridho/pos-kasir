import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pos_kasir/core/l10n/app_strings.dart';
import 'package:pos_kasir/core/theme/app_theme.dart';
import 'package:pos_kasir/core/theme/app_tokens.dart';
import 'package:pos_kasir/core/theme/theme_controller.dart';
import 'package:pos_kasir/shared/shared.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  runApp(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: const PosKasirApp(),
    ),
  );
}

class PosKasirApp extends ConsumerWidget {
  const PosKasirApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeControllerProvider);
    return MaterialApp(
      title: AppStrings.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
      home: const _FoundationHome(),
    );
  }
}

class _FoundationHome extends StatelessWidget {
  const _FoundationHome();

  @override
  Widget build(BuildContext context) {
    return ResponsiveScaffold(
      destinations: const [
        NavDestinationItem(
          id: 'kasir',
          label: AppStrings.navKasir,
          icon: Icons.storefront_outlined,
        ),
        NavDestinationItem(
          id: 'produk',
          label: AppStrings.navProduk,
          icon: Icons.inventory_2_outlined,
        ),
      ],
      selectedId: 'kasir',
      onSelectDestination: (_) {},
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.base),
        child: AppCard(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppStrings.appName,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: AppSpacing.sm),
              const AppBadge(
                label: 'Fondasi Fase 1 Siap',
                variant: AppBadgeVariant.success,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
