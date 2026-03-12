import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/app_providers.dart';
import '../models/product_model.dart';
import '../../core/theme/app_theme.dart';

class FilterSheet extends ConsumerStatefulWidget {
  const FilterSheet({super.key});

  @override
  ConsumerState<FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends ConsumerState<FilterSheet> {
  late ProductFilter _local;

  @override
  void initState() {
    super.initState();
    _local = ref.read(filterProvider);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = ref.watch(themeProvider);
    final categories = ref.watch(categoriesProvider);
    final scheme = Theme.of(context).colorScheme;
    final bgColor = isDark ? AppColors.darkSurface : AppColors.lightSurface;

    return Container(
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color:
                  isDark ? AppColors.darkCardBorder : AppColors.lightCardBorder,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Filtrele & Sırala',
                    style: Theme.of(context).textTheme.headlineMedium),
                TextButton(
                  onPressed: () {
                    setState(() => _local = const ProductFilter());
                  },
                  child: Text('Sıfırla',
                      style: TextStyle(
                          color: scheme.primary, fontWeight: FontWeight.w700)),
                ),
              ],
            ),
          ),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Sort ──────────────────────────────────────────────────
                  _sectionTitle(context, 'Sıralama'),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: SortOption.values.map((opt) {
                      final selected = _local.sortOption == opt;
                      return GestureDetector(
                        onTap: () => setState(
                            () => _local = _local.copyWith(sortOption: opt)),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            color: selected
                                ? scheme.primary.withValues(alpha: 0.15)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(30),
                            border: Border.all(
                              color: selected
                                  ? scheme.primary
                                  : (isDark
                                      ? AppColors.darkCardBorder
                                      : AppColors.lightCardBorder),
                            ),
                          ),
                          child: Text(
                            opt.label,
                            style: TextStyle(
                              color: selected
                                  ? scheme.primary
                                  : (isDark
                                      ? AppColors.darkTextSecondary
                                      : AppColors.lightTextSecondary),
                              fontSize: 12,
                              fontWeight:
                                  selected ? FontWeight.w700 : FontWeight.w500,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20),

                  // ── Category ───────────────────────────────────────────────
                  _sectionTitle(context, 'Kategori'),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 38,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: categories.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (ctx, i) {
                        final cat = categories[i];
                        final selected = _local.category == cat;
                        return GestureDetector(
                          onTap: () => setState(
                              () => _local = _local.copyWith(category: cat)),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 8),
                            decoration: BoxDecoration(
                              color: selected
                                  ? scheme.primary
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(30),
                              border: Border.all(
                                color: selected
                                    ? scheme.primary
                                    : (isDark
                                        ? AppColors.darkCardBorder
                                        : AppColors.lightCardBorder),
                              ),
                            ),
                            child: Text(
                              cat,
                              style: TextStyle(
                                color: selected
                                    ? (isDark ? AppColors.darkBg : Colors.white)
                                    : (isDark
                                        ? AppColors.darkTextSecondary
                                        : AppColors.lightTextSecondary),
                                fontSize: 12,
                                fontWeight: selected
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 20),

                  // ── Price Range ───────────────────────────────────────────
                  _sectionTitle(context, 'Fiyat Aralığı'),
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '\$${_local.minPrice.toInt()}',
                          style: TextStyle(
                            color: scheme.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          '\$${_local.maxPrice.toInt()}',
                          style: TextStyle(
                            color: scheme.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  RangeSlider(
                    values: RangeValues(_local.minPrice, _local.maxPrice),
                    min: 0,
                    max: 2000,
                    divisions: 40,
                    onChanged: (v) => setState(() => _local =
                        _local.copyWith(minPrice: v.start, maxPrice: v.end)),
                  ),
                  const SizedBox(height: 12),

                  // ── Minimum Rating ────────────────────────────────────────
                  _sectionTitle(context, 'Minimum Puan'),
                  const SizedBox(height: 8),
                  Row(
                    children: List.generate(5, (i) {
                      final val = (i + 1).toDouble();
                      final selected = _local.minRating >= val;
                      return GestureDetector(
                        onTap: () => setState(() => _local = _local.copyWith(
                            minRating: selected ? val - 1 : val)),
                        child: Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: Icon(
                            selected
                                ? Icons.star_rounded
                                : Icons.star_outline_rounded,
                            color: selected
                                ? AppColors.accentGold
                                : AppColors.darkTextMuted,
                            size: 32,
                          ),
                        ),
                      );
                    }),
                    // Rating label
                  ),
                  if (_local.minRating > 0)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        '${_local.minRating.toInt()}+ yıldız',
                        style: const TextStyle(
                          color: AppColors.accentGold,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  const SizedBox(height: 16),

                  // ── In Stock Only ─────────────────────────────────────────
                  GestureDetector(
                    onTap: () => setState(() => _local =
                        _local.copyWith(inStockOnly: !_local.inStockOnly)),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color:
                            isDark ? AppColors.darkCard : AppColors.lightCard,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: _local.inStockOnly
                              ? scheme.primary
                              : (isDark
                                  ? AppColors.darkCardBorder
                                  : AppColors.lightCardBorder),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.inventory_2_outlined,
                              color: _local.inStockOnly
                                  ? scheme.primary
                                  : (isDark
                                      ? AppColors.darkTextMuted
                                      : AppColors.lightTextMuted),
                              size: 20),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Yalnızca Stokta Olanlar',
                                    style: TextStyle(
                                      color: isDark
                                          ? AppColors.darkTextPrimary
                                          : AppColors.lightTextPrimary,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 14,
                                    )),
                                Text('Tükenmiş ürünleri gizle',
                                    style: TextStyle(
                                      color: isDark
                                          ? AppColors.darkTextMuted
                                          : AppColors.lightTextMuted,
                                      fontSize: 12,
                                    )),
                              ],
                            ),
                          ),
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: 46,
                            height: 26,
                            decoration: BoxDecoration(
                              color: _local.inStockOnly
                                  ? scheme.primary
                                  : AppColors.darkVariant,
                              borderRadius: BorderRadius.circular(13),
                            ),
                            child: AnimatedAlign(
                              duration: const Duration(milliseconds: 200),
                              alignment: _local.inStockOnly
                                  ? Alignment.centerRight
                                  : Alignment.centerLeft,
                              child: Container(
                                margin: const EdgeInsets.all(3),
                                width: 20,
                                height: 20,
                                decoration: const BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
          // Apply button
          Padding(
            padding: EdgeInsets.fromLTRB(
                20, 0, 20, MediaQuery.of(context).padding.bottom + 16),
            child: GestureDetector(
              onTap: () {
                ref
                    .read(filterProvider.notifier)
                    .updateCategory(_local.category);
                ref
                    .read(filterProvider.notifier)
                    .updatePriceRange(_local.minPrice, _local.maxPrice);
                ref
                    .read(filterProvider.notifier)
                    .updateMinRating(_local.minRating);
                ref.read(filterProvider.notifier).updateSort(_local.sortOption);
                if (_local.inStockOnly !=
                    ref.read(filterProvider).inStockOnly) {
                  ref.read(filterProvider.notifier).toggleInStock();
                }
                Navigator.pop(context);
              },
              child: Container(
                width: double.infinity,
                height: 56,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: isDark
                        ? [AppColors.accent, AppColors.accentDeep]
                        : [AppColors.accentDeep, const Color(0xFF006680)],
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: scheme.primary.withValues(alpha: 0.3),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Center(
                  child: Text(
                    'Uygula',
                    style: TextStyle(
                      color: isDark ? AppColors.darkBg : Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(BuildContext context, String title) {
    return Text(title,
        style: Theme.of(context)
            .textTheme
            .titleMedium
            ?.copyWith(fontWeight: FontWeight.w700));
  }
}
