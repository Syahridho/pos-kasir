import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos_kasir/core/l10n/app_strings.dart';
import 'package:pos_kasir/core/network/connection_provider.dart';
import 'package:pos_kasir/core/theme/app_tokens.dart';
import 'package:pos_kasir/core/theme/theme_controller.dart';
import 'package:pos_kasir/shared/widgets/app_badge.dart';

class NavDestinationItem {
  const NavDestinationItem({
    required this.id,
    required this.label,
    required this.icon,
  });

  final String id;
  final String label;
  final IconData icon;
}

/// Shell responsif: BottomNavigationBar di HP (<600dp), NavigationRail di tablet (>=600dp).
class ResponsiveScaffold extends ConsumerWidget {
  const ResponsiveScaffold({
    super.key,
    required this.destinations,
    required this.selectedId,
    required this.onSelectDestination,
    required this.body,
    this.trailingActions = const [],
  });

  final List<NavDestinationItem> destinations;
  final String selectedId;
  final ValueChanged<String> onSelectDestination;
  final Widget body;
  final List<Widget> trailingActions;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final width = MediaQuery.sizeOf(context).width;
    final isCompact = AppBreakpoints.isCompact(width);
    final isExpanded = AppBreakpoints.isExpanded(width);
    final conn = ref.watch(connectionStatusProvider);
    final themeMode = ref.watch(themeControllerProvider);
    final c = context.appColors;

    final selectedIndex = destinations.indexWhere((d) => d.id == selectedId);
    final safeIndex = selectedIndex < 0 ? 0 : selectedIndex;

    final appBar = AppBar(
      title: Text(
        AppStrings.appName,
        style: Theme.of(context).textTheme.titleMedium,
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: AppSpacing.sm),
          child: Center(
            child: AppBadge(
              label: conn == ConnectionStateStatus.online
                  ? AppStrings.statusOnline
                  : AppStrings.statusOffline,
              variant: conn == ConnectionStateStatus.online
                  ? AppBadgeVariant.success
                  : AppBadgeVariant.warning,
              icon: conn == ConnectionStateStatus.online
                  ? Icons.wifi
                  : Icons.wifi_off,
            ),
          ),
        ),
        PopupMenuButton<ThemeMode>(
          tooltip: AppStrings.themeToggleTooltip,
          icon: Icon(
            themeMode == ThemeMode.dark
                ? Icons.dark_mode_outlined
                : Icons.light_mode_outlined,
          ),
          onSelected: (mode) =>
              ref.read(themeControllerProvider.notifier).setThemeMode(mode),
          itemBuilder: (_) => const [
            PopupMenuItem(
              value: ThemeMode.light,
              child: Text(AppStrings.themeLight),
            ),
            PopupMenuItem(
              value: ThemeMode.dark,
              child: Text(AppStrings.themeDark),
            ),
            PopupMenuItem(
              value: ThemeMode.system,
              child: Text(AppStrings.themeSystem),
            ),
          ],
        ),
        ...trailingActions,
        const SizedBox(width: AppSpacing.sm),
      ],
    );

    if (isCompact) {
      final primaryDests = destinations.take(4).toList();
      final overflowDests = destinations.skip(4).toList();
      return Scaffold(
        appBar: appBar,
        drawer: overflowDests.isEmpty
            ? null
            : Drawer(
                backgroundColor: c.surface,
                child: SafeArea(
                  child: ListView(
                    padding: const EdgeInsets.all(AppSpacing.base),
                    children: [
                      Text(
                        AppStrings.navLainnya,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      ...destinations.map(
                        (d) => ListTile(
                          leading: Icon(d.icon),
                          title: Text(d.label),
                          selected: d.id == selectedId,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppRadius.md),
                          ),
                          onTap: () {
                            Navigator.of(context).pop();
                            onSelectDestination(d.id);
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
        body: SafeArea(child: body),
        bottomNavigationBar: primaryDests.length >= 2
            ? NavigationBar(
                selectedIndex:
                    safeIndex < primaryDests.length ? safeIndex : 0,
                onDestinationSelected: (idx) =>
                    onSelectDestination(primaryDests[idx].id),
                destinations: primaryDests
                    .map(
                      (d) => NavigationDestination(
                        icon: Icon(d.icon),
                        label: d.label,
                      ),
                    )
                    .toList(),
              )
            : null,
      );
    }

    return Scaffold(
      appBar: appBar,
      body: SafeArea(
        child: Row(
          children: [
            NavigationRail(
              extended: isExpanded,
              selectedIndex: safeIndex,
              backgroundColor: c.surface,
              onDestinationSelected: (idx) =>
                  onSelectDestination(destinations[idx].id),
              destinations: destinations
                  .map(
                    (d) => NavigationRailDestination(
                      icon: Icon(d.icon),
                      label: Text(d.label),
                    ),
                  )
                  .toList(),
            ),
            VerticalDivider(width: 1, thickness: 1.5, color: c.border),
            Expanded(child: body),
          ],
        ),
      ),
    );
  }
}
