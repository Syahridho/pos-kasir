import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pos_kasir/core/error/app_error.dart';
import 'package:pos_kasir/core/theme/app_tokens.dart';
import 'package:pos_kasir/core/utils/formatters.dart';
import 'package:pos_kasir/features/pos/pos_controller.dart';
import 'package:pos_kasir/shared/shared.dart';

class ProductsScreen extends ConsumerStatefulWidget {
  const ProductsScreen({super.key});

  @override
  ConsumerState<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends ConsumerState<ProductsScreen> {
  String _search = '';

  Future<void> _openAddProductDialog() async {
    final nameCtrl = TextEditingController();
    int price = 0;
    String categoryId = '';
    String? err;
    final cats = ref.read(posControllerProvider).categories;

    final created = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Tambah Produk'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppTextField(
                  label: 'Nama produk',
                  controller: nameCtrl,
                  hintText: 'Contoh: Kopi Susu',
                ),
                const SizedBox(height: AppSpacing.md),
                MoneyField(
                  label: 'Harga',
                  value: price,
                  onChanged: (v) => setDialogState(() => price = v),
                ),
                if (cats.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.md),
                  DropdownButtonFormField<String>(
                    initialValue: categoryId,
                    decoration: const InputDecoration(labelText: 'Kategori'),
                    items: [
                      const DropdownMenuItem(
                        value: '',
                        child: Text('Tanpa kategori'),
                      ),
                      ...cats.map(
                        (cat) => DropdownMenuItem(
                          value: cat.id,
                          child: Text(cat.name),
                        ),
                      ),
                    ],
                    onChanged: (v) => setDialogState(() => categoryId = v ?? ''),
                  ),
                ],
                if (err != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Text(err!, style: TextStyle(color: ctx.appColors.danger)),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogCtx).pop(false),
              child: const Text('Batal'),
            ),
            AppButton(
              label: 'Simpan',
              size: AppButtonSize.sm,
              onPressed: () async {
                if (nameCtrl.text.trim().isEmpty) {
                  setDialogState(() => err = 'Nama produk wajib diisi.');
                  return;
                }
                if (price <= 0) {
                  setDialogState(() => err = 'Harga harus lebih dari 0.');
                  return;
                }
                try {
                  await ref
                      .read(posControllerProvider.notifier)
                      .createProduct(
                        name: nameCtrl.text.trim(),
                        price: price,
                        categoryId: categoryId,
                      );
                  if (dialogCtx.mounted) Navigator.of(dialogCtx).pop(true);
                } on AppError catch (e) {
                  setDialogState(() => err = e.message);
                } catch (_) {
                  setDialogState(() => err = 'Gagal menyimpan produk.');
                }
              },
            ),
          ],
        ),
      ),
    );

    nameCtrl.dispose();
    if (created == true && mounted) {
      AppToast.show(
        context,
        'Produk berhasil ditambahkan.',
        type: AppToastType.success,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final pos = ref.watch(posControllerProvider);
    final ctrl = ref.read(posControllerProvider.notifier);
    final c = context.appColors;
    final list = _search.trim().isEmpty
        ? pos.products
        : pos.products
            .where(
              (p) => p.name.toLowerCase().contains(_search.trim().toLowerCase()),
            )
            .toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(AppSpacing.base),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  decoration: const InputDecoration(
                    hintText: 'Cari produk...',
                    prefixIcon: Icon(Icons.search),
                  ),
                  onChanged: (v) => setState(() => _search = v),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              AppButton(
                label: 'Tambah',
                leftIcon: Icons.add,
                size: AppButtonSize.sm,
                onPressed: _openAddProductDialog,
              ),
            ],
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: ctrl.loadCatalog,
            child: list.isEmpty
                ? const EmptyState(
                    icon: Icons.inventory_2_outlined,
                    title: 'Belum ada produk',
                    description: 'Tekan tombol Tambah untuk membuat produk baru.',
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.base,
                      0,
                      AppSpacing.base,
                      AppSpacing.lg,
                    ),
                    itemCount: list.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppSpacing.sm),
                    itemBuilder: (_, idx) {
                      final p = list[idx];
                      final catName = pos.categories
                              .where((cat) => cat.id == p.categoryId)
                              .map((cat) => cat.name)
                              .firstOrNull ??
                          'Tanpa kategori';
                      return AppCard(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    p.name,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleSmall,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    catName,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall
                                        ?.copyWith(color: c.mutedForeground),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              AppFormat.rupiah(p.price.toInt()),
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ),
      ],
    );
  }
}
