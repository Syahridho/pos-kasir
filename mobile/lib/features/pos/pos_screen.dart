import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pos_kasir/core/config/app_config.dart';
import 'package:pos_kasir/core/error/app_error.dart';
import 'package:pos_kasir/core/theme/app_tokens.dart';
import 'package:pos_kasir/core/utils/formatters.dart';
import 'package:pos_kasir/features/pos/pos_controller.dart';
import 'package:pos_kasir/gen/pos/v1/product.pb.dart';
import 'package:pos_kasir/shared/shared.dart';

class PosScreen extends ConsumerWidget {
  const PosScreen({super.key});

  String _imageUrl(String raw) {
    if (raw.isEmpty) return '';
    if (raw.startsWith('http://') || raw.startsWith('https://')) return raw;
    return '${AppConfig.baseUrl}$raw';
  }

  void _openCartSheet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const _CartSheet(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pos = ref.watch(posControllerProvider);
    final ctrl = ref.read(posControllerProvider.notifier);
    final c = context.appColors;
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= 840;

    final catalog = RefreshIndicator(
      onRefresh: ctrl.loadCatalog,
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.base,
                AppSpacing.base,
                AppSpacing.base,
                AppSpacing.sm,
              ),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    AppChip(
                      label: 'Semua (${pos.products.length})',
                      selected: pos.selectedCategoryId.isEmpty,
                      onTap: () => ctrl.selectCategory(''),
                    ),
                    ...pos.categories.map((cat) {
                      final count = pos.products
                          .where((p) => p.categoryId == cat.id)
                          .length;
                      return Padding(
                        padding: const EdgeInsets.only(left: AppSpacing.sm),
                        child: AppChip(
                          label: '${cat.name} ($count)',
                          selected: pos.selectedCategoryId == cat.id,
                          onTap: () => ctrl.selectCategory(cat.id),
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),
          ),
          if (pos.isLoading)
            const SliverFillRemaining(
              child: Center(child: CircularProgressIndicator()),
            )
          else if (pos.error != null)
            SliverFillRemaining(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        pos.error!,
                        textAlign: TextAlign.center,
                        style: TextStyle(color: c.danger),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      AppButton(
                        label: 'Coba lagi',
                        variant: AppButtonVariant.outline,
                        onPressed: ctrl.loadCatalog,
                      ),
                    ],
                  ),
                ),
              ),
            )
          else if (pos.filteredProducts.isEmpty)
            const SliverFillRemaining(
              child: EmptyState(
                icon: Icons.inventory_2_outlined,
                title: 'Belum ada produk',
                description: 'Tambahkan produk di menu Produk untuk mulai berjualan.',
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.base,
                AppSpacing.sm,
                AppSpacing.base,
                96,
              ),
              sliver: SliverGrid(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: width >= 1100
                      ? 4
                      : width >= 600
                          ? 3
                          : 2,
                  mainAxisSpacing: AppSpacing.md,
                  crossAxisSpacing: AppSpacing.md,
                  childAspectRatio: 0.82,
                ),
                delegate: SliverChildBuilderDelegate((context, idx) {
                  final p = pos.filteredProducts[idx];
                  final inCartQty = pos.cart[p.id]?.qty ?? 0;
                  return _ProductCard(
                    product: p,
                    imageUrl: _imageUrl(p.imageUrl),
                    qtyInCart: inCartQty,
                    onTap: () => ctrl.addToCart(p),
                  );
                }, childCount: pos.filteredProducts.length),
              ),
            ),
        ],
      ),
    );

    if (isWide) {
      return Row(
        children: [
          Expanded(child: catalog),
          Container(
            width: 360,
            decoration: BoxDecoration(
              color: c.surface,
              border: Border(left: BorderSide(color: c.border, width: 2)),
            ),
            child: const _CartPanelBody(),
          ),
        ],
      );
    }

    return Stack(
      children: [
        catalog,
        Positioned(
          right: AppSpacing.base,
          bottom: AppSpacing.base,
          child: FloatingActionButton.extended(
            onPressed: () => _openCartSheet(context, ref),
            backgroundColor: c.primary,
            foregroundColor: c.primaryForeground,
            icon: const Icon(Icons.shopping_cart_outlined),
            label: Text(
              pos.cartItemCount > 0
                  ? '${pos.cartItemCount} · ${AppFormat.rupiah(pos.cartTotal)}'
                  : 'Keranjang',
            ),
          ),
        ),
      ],
    );
  }
}

class _ProductCard extends StatelessWidget {
  const _ProductCard({
    required this.product,
    required this.imageUrl,
    required this.qtyInCart,
    required this.onTap,
  });

  final Product product;
  final String imageUrl;
  final int qtyInCart;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return InkWell(
      borderRadius: BorderRadius.circular(AppRadius.lg),
      onTap: onTap,
      child: AppCard(
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    child: imageUrl.isNotEmpty
                        ? Image.network(
                            imageUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => Container(
                              color: c.surfaceMuted,
                              child: Icon(
                                Icons.fastfood_outlined,
                                color: c.mutedForeground,
                              ),
                            ),
                          )
                        : Container(
                            color: c.surfaceMuted,
                            child: Icon(
                              Icons.fastfood_outlined,
                              color: c.mutedForeground,
                            ),
                          ),
                  ),
                  if (qtyInCart > 0)
                    Positioned(
                      top: 6,
                      right: 6,
                      child: AppBadge(
                        label: 'x$qtyInCart',
                        variant: AppBadgeVariant.success,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              product.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 2),
            Text(
              AppFormat.rupiah(product.price.toInt()),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: c.mutedForeground,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CartSheet extends StatelessWidget {
  const _CartSheet();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.82,
      child: const _CartPanelBody(isSheet: true),
    );
  }
}

class _CartPanelBody extends ConsumerWidget {
  const _CartPanelBody({this.isSheet = false});

  final bool isSheet;

  Future<void> _openPayDialog(BuildContext context, WidgetRef ref) async {
    final pos = ref.read(posControllerProvider);
    if (pos.cart.isEmpty) return;

    int cash = pos.cartTotal;
    String? err;
    final paid = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          final change = cash - pos.cartTotal;
          return AlertDialog(
            title: const Text('Pembayaran Tunai'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Total: ${AppFormat.rupiah(pos.cartTotal)}',
                  style: Theme.of(ctx).textTheme.titleMedium,
                ),
                const SizedBox(height: AppSpacing.md),
                MoneyField(
                  label: 'Uang diterima',
                  value: cash,
                  onChanged: (v) => setDialogState(() {
                    cash = v;
                    err = null;
                  }),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  change >= 0
                      ? 'Kembalian: ${AppFormat.rupiah(change)}'
                      : 'Kurang: ${AppFormat.rupiah(change.abs())}',
                  style: Theme.of(ctx).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (err != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Text(err!, style: TextStyle(color: ctx.appColors.danger)),
                ],
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogCtx).pop(false),
                child: const Text('Batal'),
              ),
              AppButton(
                label: 'Konfirmasi Bayar',
                size: AppButtonSize.sm,
                onPressed: change < 0
                    ? null
                    : () async {
                        try {
                          await ref
                              .read(posControllerProvider.notifier)
                              .checkoutCash(cash);
                          if (dialogCtx.mounted) {
                            Navigator.of(dialogCtx).pop(true);
                          }
                        } on AppError catch (e) {
                          setDialogState(() => err = e.message);
                        } catch (_) {
                          setDialogState(
                            () => err = 'Gagal menyimpan transaksi.',
                          );
                        }
                      },
              ),
            ],
          );
        },
      ),
    );

    if (paid == true && context.mounted) {
      if (isSheet) Navigator.of(context).pop();
      AppToast.show(
        context,
        'Pembayaran berhasil dicatat.',
        type: AppToastType.success,
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pos = ref.watch(posControllerProvider);
    final ctrl = ref.read(posControllerProvider.notifier);
    final c = context.appColors;
    final lines = pos.cart.values.toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(AppSpacing.base),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Keranjang (${pos.cartItemCount})',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              if (lines.isNotEmpty)
                TextButton(
                  onPressed: ctrl.clearCart,
                  child: const Text('Kosongkan'),
                ),
            ],
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: lines.isEmpty
              ? const EmptyState(
                  icon: Icons.shopping_cart_outlined,
                  title: 'Keranjang kosong',
                  description: 'Ketuk produk untuk menambahkan ke keranjang.',
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(AppSpacing.base),
                  itemCount: lines.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppSpacing.sm),
                  itemBuilder: (_, idx) {
                    final line = lines[idx];
                    return Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                line.product.name,
                                style: Theme.of(context).textTheme.titleSmall,
                              ),
                              Text(
                                AppFormat.rupiah(line.price),
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(color: c.mutedForeground),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.remove_circle_outline),
                          onPressed: () => ctrl.decrementCart(line.product.id),
                        ),
                        Text('${line.qty}'),
                        IconButton(
                          icon: const Icon(Icons.add_circle_outline),
                          onPressed: () => ctrl.addToCart(line.product),
                        ),
                      ],
                    );
                  },
                ),
        ),
        const Divider(height: 1),
        Padding(
          padding: const EdgeInsets.all(AppSpacing.base),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Total', style: Theme.of(context).textTheme.titleMedium),
                  Text(
                    AppFormat.rupiah(pos.cartTotal),
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              AppButton(
                label: 'Bayar',
                expand: true,
                isLoading: pos.isPaying,
                onPressed: lines.isEmpty
                    ? null
                    : () => _openPayDialog(context, ref),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
