import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:http/http.dart' as http;
import '../models/product_model.dart';
import '../../core/constants/app_constants.dart';

// ─── Theme Provider ────────────────────────────────────────────────────────────
class ThemeNotifier extends Notifier<bool> {
  late Box _box;

  @override
  bool build() {
    _box = Hive.box(AppConstants.settingsBox);
    return _box.get(AppConstants.themeKey, defaultValue: true) as bool;
  }

  void toggle() {
    state = !state;
    _box.put(AppConstants.themeKey, state);
  }
}

final themeProvider = NotifierProvider<ThemeNotifier, bool>(ThemeNotifier.new);

// ─── Products Provider ─────────────────────────────────────────────────────────
class ProductsNotifier extends AsyncNotifier<List<Product>> {
  @override
  Future<List<Product>> build() async {
    return await _fetchProducts();
  }

  Future<List<Product>> _fetchProducts() async {
    final response = await http
        .get(Uri.parse(
            '${AppConstants.baseUrl}${AppConstants.productsEndpoint}'))
        .timeout(const Duration(seconds: 12));

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return (data['products'] as List)
          .map((j) => Product.fromJson(j))
          .toList();
    }
    throw Exception('API hatası: ${response.statusCode}');
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_fetchProducts);
  }
}

final productsProvider = AsyncNotifierProvider<ProductsNotifier, List<Product>>(
    ProductsNotifier.new);

// ─── Filter Provider ───────────────────────────────────────────────────────────
class FilterNotifier extends Notifier<ProductFilter> {
  @override
  ProductFilter build() => const ProductFilter();

  void updateQuery(String q) => state = state.copyWith(query: q);
  void updateCategory(String cat) => state = state.copyWith(category: cat);
  void updatePriceRange(double min, double max) =>
      state = state.copyWith(minPrice: min, maxPrice: max);
  void updateMinRating(double r) => state = state.copyWith(minRating: r);
  void toggleInStock() =>
      state = state.copyWith(inStockOnly: !state.inStockOnly);
  void updateSort(SortOption s) => state = state.copyWith(sortOption: s);
  void reset() => state = const ProductFilter();
}

final filterProvider =
    NotifierProvider<FilterNotifier, ProductFilter>(FilterNotifier.new);

// ─── Filtered Products ─────────────────────────────────────────────────────────
final filteredProductsProvider = Provider<AsyncValue<List<Product>>>((ref) {
  final productsAsync = ref.watch(productsProvider);
  final filter = ref.watch(filterProvider);

  return productsAsync.whenData((products) {
    var result = products.where((p) {
      if (filter.query.isNotEmpty) {
        final q = filter.query.toLowerCase();
        if (!p.title.toLowerCase().contains(q) &&
            !p.brand.toLowerCase().contains(q) &&
            !p.category.toLowerCase().contains(q)) {
          return false;
        }
      }
      if (filter.category != 'All') {
        if (_capitalize(p.category) != filter.category) {
          return false;
        }
      }
      if (p.discountedPrice < filter.minPrice ||
          p.discountedPrice > filter.maxPrice) {
        return false;
      }
      if (p.rating < filter.minRating) {
        return false;
      }
      if (filter.inStockOnly && !p.inStock) {
        return false;
      }
      return true;
    }).toList();

    switch (filter.sortOption) {
      case SortOption.priceLow:
        result.sort((a, b) => a.discountedPrice.compareTo(b.discountedPrice));
        break;
      case SortOption.priceHigh:
        result.sort((a, b) => b.discountedPrice.compareTo(a.discountedPrice));
        break;
      case SortOption.ratingHigh:
        result.sort((a, b) => b.rating.compareTo(a.rating));
        break;
      case SortOption.discount:
        result.sort(
            (a, b) => b.discountPercentage.compareTo(a.discountPercentage));
        break;
      default:
        break;
    }

    return result;
  });
});

// ─── Categories Provider ───────────────────────────────────────────────────────
final categoriesProvider = Provider<List<String>>((ref) {
  final productsAsync = ref.watch(productsProvider);
  return productsAsync.when(
    data: (products) {
      final cats = <String>{'All'};
      for (final p in products) {
        if (p.category.isNotEmpty) cats.add(_capitalize(p.category));
      }
      return cats.toList();
    },
    loading: () => ['All'],
    error: (_, __) => ['All'],
  );
});

String _capitalize(String s) =>
    s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

// ─── Cart Provider ─────────────────────────────────────────────────────────────
class CartNotifier extends Notifier<List<CartItem>> {
  late Box<CartItem> _box;

  @override
  List<CartItem> build() {
    _box = Hive.box<CartItem>(AppConstants.cartBox);
    return _box.values.toList();
  }

  void _sync() {
    _box.clear();
    for (final item in state) {
      _box.add(item);
    }
  }

  bool isInCart(int id) => state.any((i) => i.product.id == id);

  int getQuantity(int id) {
    final idx = state.indexWhere((i) => i.product.id == id);
    return idx >= 0 ? state[idx].quantity : 0;
  }

  void addItem(Product product) {
    final idx = state.indexWhere((i) => i.product.id == product.id);
    if (idx >= 0) {
      state = [
        for (int i = 0; i < state.length; i++)
          if (i == idx)
            CartItem(product: state[i].product, quantity: state[i].quantity + 1)
          else
            state[i]
      ];
    } else {
      state = [...state, CartItem(product: product)];
    }
    _sync();
  }

  void removeItem(int productId) {
    state = state.where((i) => i.product.id != productId).toList();
    _sync();
  }

  void updateQuantity(int productId, int qty) {
    if (qty <= 0) {
      removeItem(productId);
      return;
    }
    state = [
      for (final item in state)
        if (item.product.id == productId)
          CartItem(product: item.product, quantity: qty)
        else
          item
    ];
    _sync();
  }

  void clear() {
    state = [];
    _box.clear();
  }

  int get totalCount => state.fold(0, (s, i) => s + i.quantity);
  double get totalPrice => state.fold(0.0, (s, i) => s + i.totalPrice);
}

final cartProvider =
    NotifierProvider<CartNotifier, List<CartItem>>(CartNotifier.new);

final cartCountProvider = Provider<int>((ref) {
  return ref.watch(cartProvider.notifier).totalCount;
});

// ─── Favorites Provider ────────────────────────────────────────────────────────
class FavoritesNotifier extends Notifier<Set<int>> {
  late Box<int> _box;

  @override
  Set<int> build() {
    _box = Hive.box<int>(AppConstants.favoritesBox);
    return _box.values.toSet();
  }

  bool isFavorite(int id) => state.contains(id);

  void toggle(int id) {
    if (state.contains(id)) {
      state = {...state}..remove(id);
      final key = _box.keys.firstWhere(
        (k) => _box.get(k) == id,
        orElse: () => null,
      );
      if (key != null) _box.delete(key);
    } else {
      state = {...state, id};
      _box.add(id);
    }
  }
}

final favoritesProvider =
    NotifierProvider<FavoritesNotifier, Set<int>>(FavoritesNotifier.new);

final favoriteProductsProvider = Provider<AsyncValue<List<Product>>>((ref) {
  final productsAsync = ref.watch(productsProvider);
  final favorites = ref.watch(favoritesProvider);
  return productsAsync.whenData(
      (products) => products.where((p) => favorites.contains(p.id)).toList());
});

// ─── Compare Provider ──────────────────────────────────────────────────────────
class CompareNotifier extends Notifier<List<Product>> {
  @override
  List<Product> build() => [];

  bool isInCompare(int id) => state.any((p) => p.id == id);

  bool get isFull => state.length >= AppConstants.maxCompareItems;

  void add(Product product) {
    if (!isFull && !isInCompare(product.id)) {
      state = [...state, product];
    }
  }

  void remove(int id) {
    state = state.where((p) => p.id != id).toList();
  }

  void clear() => state = [];
}

final compareProvider =
    NotifierProvider<CompareNotifier, List<Product>>(CompareNotifier.new);

// ─── Navigation Index ──────────────────────────────────────────────────────────
final navIndexProvider = StateProvider<int>((ref) => 0);
