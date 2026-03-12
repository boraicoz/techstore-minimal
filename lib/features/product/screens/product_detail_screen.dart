import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:go_router/go_router.dart';
import 'package:animate_do/animate_do.dart';
import '../../../shared/models/product_model.dart';
import '../../../shared/providers/app_providers.dart';
import '../../../shared/widgets/shared_widgets.dart';
import '../../../core/theme/app_theme.dart';

class ProductDetailScreen extends ConsumerStatefulWidget {
  final Product product;
  const ProductDetailScreen({super.key, required this.product});

  @override
  ConsumerState<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends ConsumerState<ProductDetailScreen> {
  int _imgIndex = 0;
  final _pageCtrl = PageController();

  @override
  void dispose() {
    _pageCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    final isDark = ref.watch(themeProvider);
    final cart = ref.watch(cartProvider.notifier);
    final favorites = ref.watch(favoritesProvider);
    final compare = ref.watch(compareProvider.notifier);
    final inCart = cart.isInCart(p.id);
    final inFav = favorites.contains(p.id);
    final inCompare = compare.isInCompare(p.id);

    final allImages = p.images.isNotEmpty ? p.images : [p.thumbnail];
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBg : AppColors.lightBg,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // ── Image SliverAppBar ─────────────────────────────────────────
          SliverAppBar(
            expandedHeight: 380,
            pinned: true,
            leading: GestureDetector(
              onTap: () => context.pop(),
              child: Container(
                margin: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: (isDark ? AppColors.darkBg : AppColors.lightBg).withValues(alpha: 0.85),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.arrow_back_ios_new_rounded, size: 16),
              ),
            ),
            actions: [
              // Compare
              GestureDetector(
                onTap: () {
                  if (inCompare) {
                    compare.remove(p.id);
                  } else if (!compare.isFull) {
                    compare.add(p);
                    ScaffoldMessenger.of(context).showSnackBar(
                      AppSnack('${p.title} karşılaştırmaya eklendi'),
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      AppSnack('En fazla 3 ürün karşılaştırabilirsiniz'),
                    );
                  }
                },
                child: Container(
                  margin: const EdgeInsets.only(right: 8, top: 8, bottom: 8),
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: (isDark ? AppColors.darkBg : AppColors.lightBg).withValues(alpha: 0.85),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: inCompare
                          ? AppColors.accentPurple
                          : (isDark ? AppColors.darkCardBorder : AppColors.lightCardBorder),
                    ),
                  ),
                  child: Icon(
                    Icons.compare_arrows_rounded,
                    color: inCompare ? AppColors.accentPurple : null,
                    size: 16,
                  ),
                ),
              ),
              // Wishlist
              GestureDetector(
                onTap: () => ref.read(favoritesProvider.notifier).toggle(p.id),
                child: Container(
                  margin: const EdgeInsets.only(right: 16, top: 8, bottom: 8),
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: (isDark ? AppColors.darkBg : AppColors.lightBg).withValues(alpha: 0.85),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: inFav ? AppColors.error : (isDark ? AppColors.darkCardBorder : AppColors.lightCardBorder),
                    ),
                  ),
                  child: Icon(
                    inFav ? Icons.favorite_rounded : Icons.favorite_outline_rounded,
                    color: inFav ? AppColors.error : null,
                    size: 16,
                  ),
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                children: [
                  PageView.builder(
                    controller: _pageCtrl,
                    itemCount: allImages.length,
                    onPageChanged: (i) => setState(() => _imgIndex = i),
                    itemBuilder: (ctx, i) => CachedNetworkImage(
                      imageUrl: allImages[i],
                      fit: BoxFit.cover,
                      placeholder: (_, __) => Container(
                        color: isDark ? AppColors.darkVariant : AppColors.lightVariant,
                        child: const Center(
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: AppColors.accent),
                        ),
                      ),
                      errorWidget: (_, __, ___) => Container(
                        color: isDark ? AppColors.darkVariant : AppColors.lightVariant,
                        child: const Icon(Icons.image_outlined, size: 60),
                      ),
                    ),
                  ),
                  // Bottom gradient
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: Container(
                      height: 120,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                          colors: [
                            isDark ? AppColors.darkBg : AppColors.lightBg,
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                  ),
                  // Discount badge
                  if (p.hasDiscount)
                    Positioned(
                      top: 80,
                      left: 16,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: AppColors.error,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '${p.discountPercentage.toInt()}% İNDİRİM',
                          style: const TextStyle(
                              color: Colors.white, fontSize: 11, fontWeight: FontWeight.w800),
                        ),
                      ),
                    ),
                  // Page dots
                  if (allImages.length > 1)
                    Positioned(
                      bottom: 20,
                      left: 0,
                      right: 0,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(allImages.length, (i) {
                          final active = _imgIndex == i;
                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            margin: const EdgeInsets.symmetric(horizontal: 3),
                            width: active ? 20 : 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: active ? scheme.primary : AppColors.darkTextMuted,
                              borderRadius: BorderRadius.circular(3),
                            ),
                          );
                        }),
                      ),
                    ),
                ],
              ),
            ),
          ),

          // ── Detail Content ─────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Brand + category
                  FadeInUp(duration: const Duration(milliseconds: 250),
                    child: Row(children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: scheme.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: scheme.primary.withValues(alpha: 0.3)),
                        ),
                        child: Text(p.category.toUpperCase(),
                            style: TextStyle(
                              color: scheme.primary,
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.2,
                            )),
                      ),
                      const SizedBox(width: 8),
                      Text('• ${p.brand}', style: Theme.of(context).textTheme.bodySmall),
                      if (p.sku != null) ...[
                        const SizedBox(width: 8),
                        Text('SKU: ${p.sku}', style: Theme.of(context).textTheme.bodySmall),
                      ],
                    ]),
                  ),
                  const SizedBox(height: 10),

                  // Title
                  FadeInUp(
                    delay: const Duration(milliseconds: 50),
                    duration: const Duration(milliseconds: 250),
                    child: Text(p.title, style: Theme.of(context).textTheme.displayMedium),
                  ),
                  const SizedBox(height: 10),

                  // Rating + stock
                  FadeInUp(
                    delay: const Duration(milliseconds: 100),
                    duration: const Duration(milliseconds: 250),
                    child: Row(children: [
                      StarRating(rating: p.rating, size: 16),
                      const SizedBox(width: 6),
                      Text(p.rating.toStringAsFixed(1),
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontWeight: FontWeight.w800)),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: p.inStock
                              ? AppColors.success.withValues(alpha: 0.1)
                              : AppColors.error.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          p.inStock ? (p.lowStock ? '⚠️ Son ${p.stock}' : '✓ Stokta') : 'Tükendi',
                          style: TextStyle(
                            color: p.inStock ? AppColors.success : AppColors.error,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ]),
                  ),
                  const SizedBox(height: 20),
                  const Divider(),
                  const SizedBox(height: 16),

                  // Price
                  FadeInUp(
                    delay: const Duration(milliseconds: 150),
                    duration: const Duration(milliseconds: 250),
                    child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                      Text('\$${p.discountedPrice.toStringAsFixed(2)}',
                          style: Theme.of(context).textTheme.displayLarge?.copyWith(
                            color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                            letterSpacing: -1.5,
                          )),
                      if (p.hasDiscount) ...[
                        const SizedBox(width: 10),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text('\$${p.price.toStringAsFixed(2)}',
                                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                  decoration: TextDecoration.lineThrough,
                                  color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                                )),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppColors.success.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                '\$${p.savedAmount.toStringAsFixed(2)} tasarruf',
                                style: const TextStyle(
                                  color: AppColors.success,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ]),
                        ),
                      ],
                    ]),
                  ),
                  const SizedBox(height: 24),

                  // Tags
                  if (p.tags.isNotEmpty) ...[
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: p.tags.map((tag) => Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: isDark ? AppColors.darkVariant : AppColors.lightVariant,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: isDark ? AppColors.darkCardBorder : AppColors.lightCardBorder,
                          ),
                        ),
                        child: Text('#$tag',
                            style: TextStyle(
                              color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                              fontSize: 11,
                            )),
                      )).toList(),
                    ),
                    const SizedBox(height: 20),
                  ],

                  // Description
                  FadeInUp(
                    delay: const Duration(milliseconds: 200),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('Açıklama', style: Theme.of(context).textTheme.headlineMedium),
                      const SizedBox(height: 8),
                      Text(p.description, style: Theme.of(context).textTheme.bodyLarge),
                    ]),
                  ),
                  const SizedBox(height: 24),

                  // Specs table
                  FadeInUp(
                    delay: const Duration(milliseconds: 250),
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.darkCard : AppColors.lightSurface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isDark ? AppColors.darkCardBorder : AppColors.lightCardBorder,
                        ),
                      ),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('Ürün Detayları',
                            style: Theme.of(context).textTheme.titleLarge),
                        const SizedBox(height: 16),
                        _row(context, 'Marka', p.brand, isDark),
                        _row(context, 'Kategori', p.category, isDark),
                        _row(context, 'Stok', '${p.stock} adet', isDark),
                        _row(context, 'Puan', '${p.rating}/5', isDark),
                        if (p.sku != null)
                          _row(context, 'SKU', p.sku!, isDark),
                        if (p.weight != null)
                          _row(context, 'Ağırlık', '${p.weight} kg', isDark),
                        if (p.hasDiscount)
                          _row(context, 'İndirim', '%${p.discountPercentage.toInt()}', isDark),
                      ]),
                    ),
                  ),

                  // Image thumbnails
                  if (allImages.length > 1) ...[
                    const SizedBox(height: 24),
                    Text('Görseller', style: Theme.of(context).textTheme.headlineMedium),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 80,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: allImages.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 10),
                        itemBuilder: (ctx, i) => GestureDetector(
                          onTap: () => _pageCtrl.animateToPage(i,
                              duration: const Duration(milliseconds: 300),
                              curve: Curves.easeInOut),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: 80,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: _imgIndex == i
                                    ? scheme.primary
                                    : (isDark ? AppColors.darkCardBorder : AppColors.lightCardBorder),
                                width: _imgIndex == i ? 2 : 1,
                              ),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(11),
                              child: CachedNetworkImage(
                                imageUrl: allImages[i],
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),

      // ── Bottom Bar ─────────────────────────────────────────────────────
      bottomNavigationBar: FadeInUp(
        duration: const Duration(milliseconds: 300),
        child: Container(
          padding: EdgeInsets.fromLTRB(20, 14, 20, MediaQuery.of(context).padding.bottom + 14),
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
            border: Border(
              top: BorderSide(
                color: isDark ? AppColors.darkCardBorder : AppColors.lightCardBorder,
              ),
            ),
          ),
          child: Row(children: [
            GestureDetector(
              onTap: () => context.push('/cart'),
              child: Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkCard : AppColors.lightCard,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isDark ? AppColors.darkCardBorder : AppColors.lightCardBorder,
                  ),
                ),
                child: const Icon(Icons.shopping_bag_outlined),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: GestureDetector(
                onTap: () {
                  if (inCart) {
                    cart.removeItem(p.id);
                  } else {
                    cart.addItem(p);
                    ScaffoldMessenger.of(context).showSnackBar(
                      AppSnack('${p.title} sepete eklendi'),
                    );
                  }
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 280),
                  height: 54,
                  decoration: BoxDecoration(
                    gradient: inCart
                        ? null
                        : LinearGradient(
                            colors: isDark
                                ? [AppColors.accent, AppColors.accentDeep]
                                : [AppColors.accentDeep, const Color(0xFF005f80)],
                          ),
                    color: inCart
                        ? (isDark ? AppColors.darkCard : AppColors.lightCard)
                        : null,
                    borderRadius: BorderRadius.circular(16),
                    border: inCart
                        ? Border.all(color: AppColors.success.withValues(alpha: 0.4))
                        : null,
                    boxShadow: inCart
                        ? null
                        : [
                            BoxShadow(
                              color: scheme.primary.withValues(alpha: 0.3),
                              blurRadius: 16,
                              offset: const Offset(0, 4),
                            )
                          ],
                  ),
                  child: Center(
                    child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Icon(
                        inCart ? Icons.check_circle_outline_rounded : Icons.add_shopping_cart_rounded,
                        color: inCart ? AppColors.success : (isDark ? AppColors.darkBg : Colors.white),
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        inCart ? 'Sepetten Çıkar' : 'Sepete Ekle',
                        style: TextStyle(
                          color: inCart ? AppColors.success : (isDark ? AppColors.darkBg : Colors.white),
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                        ),
                      ),
                    ]),
                  ),
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _row(BuildContext ctx, String label, String value, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text(label, style: Theme.of(ctx).textTheme.bodySmall),
        Text(value,
            style: TextStyle(
              color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            )),
      ]),
    );
  }
}
