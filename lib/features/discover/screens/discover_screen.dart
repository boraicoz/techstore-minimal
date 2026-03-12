import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:go_router/go_router.dart';
import '../../../shared/providers/app_providers.dart';
import '../../../shared/widgets/shared_widgets.dart';
import '../../../shared/widgets/filter_sheet.dart';
import '../../../core/theme/app_theme.dart';

class DiscoverScreen extends ConsumerWidget {
  const DiscoverScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productsAsync = ref.watch(filteredProductsProvider);
    final compareList = ref.watch(compareProvider);
    final isDark = ref.watch(themeProvider);

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBg : AppColors.lightBg,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverAppBar(
            floating: true,
            snap: true,
            title: const Text('Keşfet'),
            actions: [
              IconButton(
                icon: Icon(Icons.tune_rounded,
                    color: isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.lightTextSecondary),
                onPressed: () => showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  builder: (_) => const FilterSheet(),
                ),
              ),
            ],
          ),
          // Compare Banner
          if (compareList.isNotEmpty)
            SliverToBoxAdapter(
              child: GestureDetector(
                onTap: () => context.push('/compare'),
                child: Container(
                  margin: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.accentPurple.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                        color: AppColors.accentPurple.withValues(alpha: 0.4)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.compare_arrows_rounded,
                          color: AppColors.accentPurple, size: 20),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          '${compareList.length} ürün karşılaştırmaya eklendi. Karşılaştır →',
                          style: const TextStyle(
                            color: AppColors.accentPurple,
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          // Product grid with compare enabled
          productsAsync.when(
            loading: () => SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              sliver: SliverGrid(
                delegate: SliverChildBuilderDelegate(
                  (_, __) => const ProductCardShimmer(),
                  childCount: 6,
                ),
                gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 14,
                  childAspectRatio: 0.56,
                ),
              ),
            ),
            error: (e, _) => SliverToBoxAdapter(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(40),
                  child: Text('Hata: $e',
                      style: Theme.of(context).textTheme.bodyMedium),
                ),
              ),
            ),
            data: (products) => SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 120),
              sliver: AnimationLimiter(
                child: SliverGrid(
                  delegate: SliverChildBuilderDelegate(
                    (ctx, i) => AnimationConfiguration.staggeredGrid(
                      position: i,
                      duration: const Duration(milliseconds: 380),
                      columnCount: 2,
                      child: ScaleAnimation(
                        scale: 0.95,
                        child: FadeInAnimation(
                          child: ProductCard(
                            product: products[i],
                            showCompareButton: true,
                          ),
                        ),
                      ),
                    ),
                    childCount: products.length,
                  ),
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                    childAspectRatio: 0.56,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
