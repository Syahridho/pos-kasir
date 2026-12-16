import 'package:fixnum/fixnum.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos_kasir/core/error/app_error.dart';
import 'package:pos_kasir/core/network/connect_client.dart';
import 'package:pos_kasir/gen/pos/v1/product.pb.dart';
import 'package:pos_kasir/gen/pos/v1/sale.pb.dart';

class CartLine {
  const CartLine({required this.product, required this.qty});

  final Product product;
  final int qty;

  int get price => product.price.toInt();
  int get subtotal => price * qty;
}

class PosState {
  const PosState({
    this.products = const [],
    this.categories = const [],
    this.selectedCategoryId = '',
    this.cart = const {},
    this.isLoading = true,
    this.error,
    this.isPaying = false,
  });

  final List<Product> products;
  final List<ProductCategory> categories;
  final String selectedCategoryId;
  final Map<String, CartLine> cart;
  final bool isLoading;
  final String? error;
  final bool isPaying;

  List<Product> get filteredProducts {
    if (selectedCategoryId.isEmpty) return products;
    return products.where((p) => p.categoryId == selectedCategoryId).toList();
  }

  int get cartItemCount => cart.values.fold(0, (sum, l) => sum + l.qty);
  int get cartTotal => cart.values.fold(0, (sum, l) => sum + l.subtotal);

  PosState copyWith({
    List<Product>? products,
    List<ProductCategory>? categories,
    String? selectedCategoryId,
    Map<String, CartLine>? cart,
    bool? isLoading,
    String? error,
    bool clearError = false,
    bool? isPaying,
  }) {
    return PosState(
      products: products ?? this.products,
      categories: categories ?? this.categories,
      selectedCategoryId: selectedCategoryId ?? this.selectedCategoryId,
      cart: cart ?? this.cart,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
      isPaying: isPaying ?? this.isPaying,
    );
  }
}

final posControllerProvider = StateNotifierProvider<PosController, PosState>((
  ref,
) {
  return PosController(ref.watch(connectClientProvider));
});

class PosController extends StateNotifier<PosState> {
  PosController(this._client) : super(const PosState()) {
    loadCatalog();
  }

  final ConnectClient _client;

  Future<void> loadCatalog() async {
    state = state.copyWith(isLoading: state.products.isEmpty, clearError: true);
    try {
      final prodRes = await _client.callUnary(
        '/pos.v1.ProductService/ListProducts',
        ListProductsRequest(),
        ListProductsResponse(),
      );
      List<ProductCategory> cats = state.categories;
      try {
        final catRes = await _client.callUnary(
          '/pos.v1.ProductService/ListProductCategories',
          ListProductCategoriesRequest(),
          ListProductCategoriesResponse(),
        );
        cats = catRes.categories;
      } catch (_) {
        // Kategori opsional jika gagal.
      }
      state = state.copyWith(
        products: prodRes.products,
        categories: cats,
        isLoading: false,
        clearError: true,
      );
    } on AppError catch (e) {
      state = state.copyWith(isLoading: false, error: e.message);
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        error: 'Gagal memuat daftar produk.',
      );
    }
  }

  void selectCategory(String categoryId) {
    state = state.copyWith(selectedCategoryId: categoryId);
  }

  void addToCart(Product product) {
    final next = Map<String, CartLine>.from(state.cart);
    final existing = next[product.id];
    next[product.id] = CartLine(
      product: product,
      qty: (existing?.qty ?? 0) + 1,
    );
    state = state.copyWith(cart: next);
  }

  void decrementCart(String productId) {
    final next = Map<String, CartLine>.from(state.cart);
    final existing = next[productId];
    if (existing == null) return;
    if (existing.qty <= 1) {
      next.remove(productId);
    } else {
      next[productId] = CartLine(
        product: existing.product,
        qty: existing.qty - 1,
      );
    }
    state = state.copyWith(cart: next);
  }

  void clearCart() {
    state = state.copyWith(cart: const {});
  }

  Future<CreateSaleResponse> checkoutCash(int cashReceived) async {
    state = state.copyWith(isPaying: true);
    try {
      final items = state.cart.values
          .map(
            (l) => SaleItemInput(
              productId: l.product.id,
              qty: Int64(l.qty),
            ),
          )
          .toList();
      final res = await _client.callUnary(
        '/pos.v1.SaleService/CreateSale',
        CreateSaleRequest(
          items: items,
          cashReceived: Int64(cashReceived),
          paymentMethod: PaymentMethod.CASH,
        ),
        CreateSaleResponse(),
      );
      state = state.copyWith(cart: const {}, isPaying: false);
      return res;
    } finally {
      state = state.copyWith(isPaying: false);
    }
  }

  Future<void> createProduct({
    required String name,
    required int price,
    required String categoryId,
  }) async {
    await _client.callUnary(
      '/pos.v1.ProductService/CreateProduct',
      CreateProductRequest(
        name: name.trim(),
        price: Int64(price),
        categoryId: categoryId,
      ),
      CreateProductResponse(),
    );
    await loadCatalog();
  }
}
