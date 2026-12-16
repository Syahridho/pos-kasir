import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pos_kasir/core/l10n/app_strings.dart';
import 'package:pos_kasir/core/theme/app_theme.dart';
import 'package:pos_kasir/core/theme/theme_controller.dart';
import 'package:pos_kasir/features/auth/auth_controller.dart';
import 'package:pos_kasir/features/auth/login_screen.dart';
import 'package:pos_kasir/features/pos/pos_screen.dart';
import 'package:pos_kasir/features/products/products_screen.dart';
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
      home: const _AuthGate(),
    );
  }
}

class _AuthGate extends ConsumerWidget {
  const _AuthGate();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider);
    return switch (auth.status) {
      AuthStatus.loading => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      AuthStatus.unauthenticated => const LoginScreen(),
      AuthStatus.authenticated => const _MainShell(),
    };
  }
}

class _MainShell extends ConsumerStatefulWidget {
  const _MainShell();

  @override
  ConsumerState<_MainShell> createState() => _MainShellState();
}

class _MainShellState extends ConsumerState<_MainShell> {
  String _selectedId = 'kasir';

  @override
  Widget build(BuildContext context) {
    final employee = ref.watch(authControllerProvider).employee;
    final isOwner = employee?.isOwner ?? false;
    final destinations = <NavDestinationItem>[
      const NavDestinationItem(
        id: 'kasir',
        label: AppStrings.navKasir,
        icon: Icons.storefront_outlined,
      ),
      if (isOwner)
        const NavDestinationItem(
          id: 'produk',
          label: AppStrings.navProduk,
          icon: Icons.inventory_2_outlined,
        ),
    ];

    final effectiveSelected = destinations.any((d) => d.id == _selectedId)
        ? _selectedId
        : 'kasir';

    return ResponsiveScaffold(
      destinations: destinations,
      selectedId: effectiveSelected,
      onSelectDestination: (id) => setState(() => _selectedId = id),
      trailingActions: [
        IconButton(
          tooltip: 'Keluar',
          icon: const Icon(Icons.logout),
          onPressed: () => ref.read(authControllerProvider.notifier).logout(),
        ),
      ],
      body: effectiveSelected == 'produk'
          ? const ProductsScreen()
          : const PosScreen(),
    );
  }
}
