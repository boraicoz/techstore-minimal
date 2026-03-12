import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../shared/providers/app_providers.dart';
import '../../../shared/models/product_model.dart';
import '../../../shared/widgets/shared_widgets.dart';
import '../../../core/theme/app_theme.dart';

class CompareScreen extends ConsumerWidget {
  const CompareScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final compareList = ref.watch(compareProvider);
    final isDark = ref.watch(themeProvider);
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBg : AppColors.lightBg,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Ürün Karşılaştır'),
            Text(
              '${compareList.length}/${AppConstants.maxCompareItems} ürün seçildi',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
        actions: [
          if (compareList.isNotEmpty)
            TextButton(
              onPressed: () => ref.read(compareProvider.notifier).clear(),
              child: const Text('Temizle',
                  style: TextStyle(
                      color: AppColors.error, fontWeight: FontWeight.w700)),
            ),
        ],
      ),
      body: compareList.isEmpty
          ? _buildEmpty(context)
          : _buildCompare(context, ref, compareList, isDark, scheme),
    );
  }

  Widget _buildEmpty(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 90,
            height: 90,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.accentPurple.withValues(alpha: 0.08),
            ),
            child: const Icon(Icons.compare_arrows_rounded,
                color: AppColors.accentPurple, size: 44),
          ),
          const SizedBox(height: 20),
          Text('Karşılaştırma Boş',
              style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 8),
          Text(
            'Keşfet sayfasında ürün kartlarındaki\n📊 butonuna basarak ürün ekle',
            style: Theme.of(context).textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildCompare(BuildContext context, WidgetRef ref,
      List<Product> products, bool isDark, ColorScheme scheme) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          // Product headers row
          Row(
            children: [
              const SizedBox(width: 110),
              ...products.map((p) => Expanded(
                    child: _ProductHeader(
                      product: p,
                      isDark: isDark,
                      onRemove: () =>
                          ref.read(compareProvider.notifier).remove(p.id),
                    ),
                  )),
            ],
          ),
          const SizedBox(height: 16),

          // Comparison rows
          ..._buildRows(context, products, isDark, scheme),

          const SizedBox(height: 24),

          // Add to cart buttons
          Row(
            children: [
              const SizedBox(width: 110),
              ...products.map((p) {
                final inCart = ref.watch(cartProvider.notifier).isInCart(p.id);
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: GestureDetector(
                      onTap: () {
                        if (inCart) {
                          ref.read(cartProvider.notifier).removeItem(p.id);
                        } else {
                          ref.read(cartProvider.notifier).addItem(p);
                        }
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: inCart
                              ? AppColors.success.withValues(alpha: 0.1)
                              : scheme.primary,
                          borderRadius: BorderRadius.circular(12),
                          border: inCart
                              ? Border.all(
                                  color:
                                      AppColors.success.withValues(alpha: 0.4))
                              : null,
                        ),
                        child: Center(
                          child: Text(
                            inCart ? '✓ Eklendi' : 'Sepete Ekle',
                            style: TextStyle(
                              color: inCart
                                  ? AppColors.success
                                  : (isDark ? AppColors.darkBg : Colors.white),
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ],
          ),
        ],
      ),
    );
  }

  List<Widget> _buildRows(BuildContext context, List<Product> products,
      bool isDark, ColorScheme scheme) {
    final rows = <_CompareRow>[
      _CompareRow(
          'Fiyat',
          products
              .map((p) => '\$${p.discountedPrice.toStringAsFixed(2)}')
              .toList()),
      _CompareRow('Orijinal Fiyat',
          products.map((p) => '\$${p.price.toStringAsFixed(2)}').toList()),
      _CompareRow(
          'İndirim',
          products
              .map((p) =>
                  p.hasDiscount ? '%${p.discountPercentage.toInt()}' : '—')
              .toList()),
      _CompareRow('Puan', products.map((p) => '${p.rating}/5').toList()),
      _CompareRow('Stok', products.map((p) => '${p.stock} adet').toList()),
      _CompareRow('Marka', products.map((p) => p.brand).toList()),
      _CompareRow('Kategori', products.map((p) => p.category).toList()),
      if (products.any((p) => p.sku != null))
        _CompareRow('SKU', products.map((p) => p.sku ?? '—').toList()),
      if (products.any((p) => p.weight != null))
        _CompareRow(
            'Ağırlık',
            products
                .map((p) => p.weight != null ? '${p.weight} kg' : '—')
                .toList()),
    ];

    return rows.asMap().entries.map((entry) {
      final i = entry.key;
      final row = entry.value;
      final isEven = i % 2 == 0;
      return Container(
        margin: const EdgeInsets.only(bottom: 2),
        decoration: BoxDecoration(
          color: isEven
              ? (isDark ? AppColors.darkCard : AppColors.lightCard)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 110,
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
                child: Text(
                  row.label,
                  style: TextStyle(
                    color: isDark
                        ? AppColors.darkTextMuted
                        : AppColors.lightTextMuted,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            ...row.values.map((v) => Expanded(
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 4, vertical: 14),
                    child: Text(
                      v,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: isDark
                            ? AppColors.darkTextPrimary
                            : AppColors.lightTextPrimary,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                )),
          ],
        ),
      );
    }).toList();
  }
}

class _CompareRow {
  final String label;
  final List<String> values;
  const _CompareRow(this.label, this.values);
}

class _ProductHeader extends StatelessWidget {
  final Product product;
  final bool isDark;
  final VoidCallback onRemove;

  const _ProductHeader({
    required this.product,
    required this.isDark,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        children: [
          Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: CachedNetworkImage(
                  imageUrl: product.thumbnail,
                  width: double.infinity,
                  height: 90,
                  fit: BoxFit.cover,
                ),
              ),
              Positioned(
                top: 4,
                right: 4,
                child: GestureDetector(
                  onTap: onRemove,
                  child: Container(
                    width: 22,
                    height: 22,
                    decoration: const BoxDecoration(
                      color: AppColors.error,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.close_rounded,
                        color: Colors.white, size: 12),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            product.title,
            style: TextStyle(
              color: isDark
                  ? AppColors.darkTextPrimary
                  : AppColors.lightTextPrimary,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
