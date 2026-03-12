import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shimmer/shimmer.dart';
import 'package:go_router/go_router.dart';
import '../models/product_model.dart';
import '../providers/app_providers.dart';
import '../../core/theme/app_theme.dart';

// ─── Shimmer Placeholder ───────────────────────────────────────────────────────
class ProductCardShimmer extends ConsumerWidget {
  const ProductCardShimmer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = ref.watch(themeProvider);
    final base = isDark ? AppColors.darkVariant : AppColors.lightVariant;
    final highlight = isDark ? AppColors.darkCard : AppColors.lightCard;

    return Shimmer.fromColors(
      baseColor: base,
      highlightColor: highlight,
      child: Container(
        decoration: BoxDecoration(
          color: base,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 3,
              child: Container(
                decoration: BoxDecoration(
                  color: highlight,
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(20)),
                ),
              ),
            ),
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(height: 8, width: 60, color: highlight),
                    const SizedBox(height: 6),
                    Container(
                        height: 12, width: double.infinity, color: highlight),
                    const SizedBox(height: 4),
                    Container(height: 10, width: 100, color: highlight),
                    const Spacer(),
                    Container(height: 14, width: 70, color: highlight),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Star Rating ───────────────────────────────────────────────────────────────
class StarRating extends StatelessWidget {
  final double rating;
  final double size;

  const StarRating({super.key, required this.rating, this.size = 12});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (i) {
        final v = rating - i;
        return Icon(
          v >= 1
              ? Icons.star_rounded
              : v >= 0.5
                  ? Icons.star_half_rounded
                  : Icons.star_outline_rounded,
          size: size,
          color: v > 0 ? AppColors.accentGold : AppColors.darkTextMuted,
        );
      }),
    );
  }
}

// ─── Network Image ─────────────────────────────────────────────────────────────
class AppNetworkImage extends StatelessWidget {
  final String url;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;

  const AppNetworkImage({
    super.key,
    required this.url,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    Widget image = CachedNetworkImage(
      imageUrl: url,
      width: width,
      height: height,
      fit: fit,
      placeholder: (ctx, url) => Container(
        width: width,
        height: height,
        color: AppColors.darkVariant,
        child: const Center(
          child: CircularProgressIndicator(
              strokeWidth: 2, color: AppColors.accent),
        ),
      ),
      errorWidget: (ctx, url, err) => Container(
        width: width,
        height: height,
        color: AppColors.darkVariant,
        child: const Icon(Icons.image_outlined,
            color: AppColors.darkTextMuted, size: 32),
      ),
    );

    if (borderRadius != null) {
      return ClipRRect(borderRadius: borderRadius!, child: image);
    }
    return image;
  }
}

// ─── Product Card ──────────────────────────────────────────────────────────────
class ProductCard extends ConsumerWidget {
  final Product product;
  final bool showCompareButton;

  const ProductCard({
    super.key,
    required this.product,
    this.showCompareButton = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cart = ref.watch(cartProvider.notifier);
    final favorites = ref.watch(favoritesProvider);
    final compare = ref.watch(compareProvider.notifier);
    final isDark = ref.watch(themeProvider);

    final inCart = cart.isInCart(product.id);
    final inFav = favorites.contains(product.id);
    final inCompare = compare.isInCompare(product.id);

    final cardColor = isDark ? AppColors.darkCard : AppColors.lightSurface;
    final borderColor = inCart
        ? AppColors.accent.withValues(alpha: 0.4)
        : isDark
            ? AppColors.darkCardBorder
            : AppColors.lightCardBorder;

    return GestureDetector(
      onTap: () => context.push('/product/${product.id}', extra: product),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: borderColor, width: inCart ? 1.5 : 1),
          boxShadow: inCart
              ? [
                  BoxShadow(
                      color: AppColors.accent.withValues(alpha: 0.08),
                      blurRadius: 16,
                      spreadRadius: 2)
                ]
              : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Görsel ──────────────────────────────────────────────────
            Expanded(
              flex: 5,
              child: Stack(
                children: [
                  AppNetworkImage(
                    url: product.thumbnail,
                    width: double.infinity,
                    borderRadius:
                        const BorderRadius.vertical(top: Radius.circular(19)),
                  ),
                  Positioned(
                    top: 8,
                    left: 8,
                    right: 8,
                    child: Row(
                      children: [
                        if (product.hasDiscount)
                          _Badge(
                              label: '-${product.discountPercentage.toInt()}%',
                              color: AppColors.error),
                        if (product.lowStock) ...[
                          const SizedBox(width: 4),
                          _Badge(
                              label: 'Son ${product.stock}!',
                              color: AppColors.warning),
                        ],
                        if (!product.inStock) ...[
                          const SizedBox(width: 4),
                          const _Badge(
                              label: 'Tükendi', color: AppColors.darkTextMuted),
                        ],
                        const Spacer(),
                        _IconOverlay(
                          icon: inFav
                              ? Icons.favorite_rounded
                              : Icons.favorite_outline_rounded,
                          color: inFav ? AppColors.error : null,
                          onTap: () => ref
                              .read(favoritesProvider.notifier)
                              .toggle(product.id),
                        ),
                      ],
                    ),
                  ),
                  if (showCompareButton)
                    Positioned(
                      bottom: 8,
                      right: 8,
                      child: _IconOverlay(
                        icon: inCompare
                            ? Icons.compare_arrows_rounded
                            : Icons.add_chart_outlined,
                        color: inCompare ? AppColors.accentPurple : null,
                        onTap: () {
                          if (inCompare) {
                            compare.remove(product.id);
                          } else if (!compare.isFull) {
                            compare.add(product);
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              AppSnack(
                                  'En fazla ${AppConstants.maxCompareItems} ürün karşılaştırabilirsiniz'),
                            );
                          }
                        },
                      ),
                    ),
                ],
              ),
            ),
            // ── Bilgi ────────────────────────────────────────────────────
            Expanded(
              flex: 4,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Marka + başlık + puan
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          product.brand.toUpperCase(),
                          style: TextStyle(
                            color: isDark
                                ? AppColors.accent
                                : AppColors.accentDeep,
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.2,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          product.title,
                          style:
                              Theme.of(context).textTheme.titleSmall?.copyWith(
                                    fontSize: 11,
                                    height: 1.25,
                                  ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 3),
                        StarRating(rating: product.rating, size: 10),
                      ],
                    ),
                    // Fiyat + sepet butonu
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Flexible(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (product.hasDiscount)
                                Text(
                                  '\$${product.price.toStringAsFixed(0)}',
                                  style: const TextStyle(
                                    color: AppColors.darkTextMuted,
                                    fontSize: 9,
                                    decoration: TextDecoration.lineThrough,
                                  ),
                                ),
                              Text(
                                '\$${product.discountedPrice.toStringAsFixed(0)}',
                                style: TextStyle(
                                  color: isDark
                                      ? AppColors.darkTextPrimary
                                      : AppColors.lightTextPrimary,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 6),
                        GestureDetector(
                          onTap: () {
                            if (inCart) {
                              ref
                                  .read(cartProvider.notifier)
                                  .removeItem(product.id);
                            } else {
                              ref.read(cartProvider.notifier).addItem(product);
                            }
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 250),
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: inCart
                                  ? (isDark
                                      ? AppColors.accent
                                      : AppColors.accentDeep)
                                  : (isDark
                                      ? AppColors.darkVariant
                                      : AppColors.lightVariant),
                              borderRadius: BorderRadius.circular(10),
                              boxShadow: inCart
                                  ? [
                                      BoxShadow(
                                          color: AppColors.accent
                                              .withValues(alpha: 0.3),
                                          blurRadius: 8)
                                    ]
                                  : null,
                            ),
                            child: Icon(
                              inCart ? Icons.check_rounded : Icons.add_rounded,
                              color: inCart
                                  ? AppColors.darkBg
                                  : (isDark
                                      ? AppColors.darkTextSecondary
                                      : AppColors.lightTextSecondary),
                              size: 16,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final String label;
  final Color color;
  const _Badge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: const TextStyle(
            color: Colors.white, fontSize: 9, fontWeight: FontWeight.w700),
      ),
    );
  }
}

class _IconOverlay extends StatelessWidget {
  final IconData icon;
  final Color? color;
  final VoidCallback onTap;
  const _IconOverlay({required this.icon, this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: AppColors.darkBg.withValues(alpha: 0.65),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: color ?? AppColors.darkTextMuted, size: 14),
      ),
    );
  }
}

SnackBar _snack(String msg) => SnackBar(
      content: Text(msg),
      backgroundColor: AppColors.darkCard,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      duration: const Duration(seconds: 2),
    );

// ignore: non_constant_identifier_names
SnackBar AppSnack(String msg) => _snack(msg);

// ─── Category Chip ─────────────────────────────────────────────────────────────
class AppCategoryChip extends ConsumerWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const AppCategoryChip({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = ref.watch(themeProvider);
    final activeColor = isDark ? AppColors.accent : AppColors.accentDeep;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        decoration: BoxDecoration(
          color: isSelected ? activeColor : Colors.transparent,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
            color: isSelected
                ? activeColor
                : (isDark
                    ? AppColors.darkCardBorder
                    : AppColors.lightCardBorder),
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                      color: activeColor.withValues(alpha: 0.25),
                      blurRadius: 8,
                      spreadRadius: 1)
                ]
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected
                ? (isDark ? AppColors.darkBg : Colors.white)
                : (isDark
                    ? AppColors.darkTextSecondary
                    : AppColors.lightTextSecondary),
            fontSize: 13,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

// ignore_for_file: constant_identifier_names
class AppConstants {
  static const int maxCompareItems = 3;
}
