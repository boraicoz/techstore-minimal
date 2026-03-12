import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:animate_do/animate_do.dart';
import '../../../shared/providers/app_providers.dart';
import '../../../shared/models/product_model.dart';
import '../../../shared/widgets/shared_widgets.dart';
import '../../../shared/widgets/filter_sheet.dart';
import '../../../core/theme/app_theme.dart';
import '../widgets/home_header.dart';
import '../widgets/banner_carousel.dart';
import '../../favorites/screens/favorites_screen.dart';
import '../../profile/screens/profile_screen.dart';
import '../../discover/screens/discover_screen.dart';

class HomeScreen extends ConsumerWidget {
  final bool isDiscover;
  final bool isFavorites;
  final bool isProfile;

  const HomeScreen({
    super.key,
    this.isDiscover = false,
    this.isFavorites = false,
    this.isProfile = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (isFavorites) return const FavoritesScreen();
    if (isProfile) return const ProfileScreen();
    if (isDiscover) return const DiscoverScreen();
    return const _HomeTab();
  }
}

class _HomeTab extends ConsumerStatefulWidget {
  const _HomeTab();

  @override
  ConsumerState<_HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends ConsumerState<_HomeTab> {
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final productsAsync = ref.watch(filteredProductsProvider);
    final categories = ref.watch(categoriesProvider);
    final filter = ref.watch(filterProvider);
    final isDark = ref.watch(themeProvider);

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBg : AppColors.lightBg,
      body: RefreshIndicator(
        color: AppColors.accent,
        backgroundColor:
            isDark ? AppColors.darkSurface : AppColors.lightSurface,
        onRefresh: () => ref.read(productsProvider.notifier).refresh(),
        child: CustomScrollView(
          controller: _scrollController,
          physics: const BouncingScrollPhysics(),
          slivers: [
            // ── Header / App Bar ────────────────────────────────────────
            SliverToBoxAdapter(
              child: HomeHeader(
                searchController: _searchController,
                onSearchChanged: (v) =>
                    ref.read(filterProvider.notifier).updateQuery(v),
                onFilterTap: () => showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  builder: (_) => const FilterSheet(),
                ),
                hasActiveFilter: filter.hasActiveFilters,
              ),
            ),

            // ── Banner ──────────────────────────────────────────────────
            const SliverToBoxAdapter(child: BannerCarousel()),

            // ── Categories ──────────────────────────────────────────────
            SliverToBoxAdapter(
              child: FadeInLeft(
                duration: const Duration(milliseconds: 350),
                child: SizedBox(
                  height: 44,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: categories.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (ctx, i) {
                      final cat = categories[i];
                      return AppCategoryChip(
                        label: cat,
                        isSelected: filter.category == cat,
                        onTap: () => ref
                            .read(filterProvider.notifier)
                            .updateCategory(cat),
                      );
                    },
                  ),
                ),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 20)),

            // ── Section Header ──────────────────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                child: productsAsync.when(
                  data: (products) => Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        filter.category == 'All'
                            ? 'Tüm Ürünler'
                            : filter.category,
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      Row(
                        children: [
                          if (filter.hasActiveFilters)
                            Container(
                              margin: const EdgeInsets.only(right: 8),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: AppColors.accent.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                    color: AppColors.accent
                                        .withValues(alpha: 0.4)),
                              ),
                              child: Text(
                                'Filtreli',
                                style: TextStyle(
                                  color: isDark
                                      ? AppColors.accent
                                      : AppColors.accentDeep,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          Text(
                            '${products.length} sonuç',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ],
                  ),
                  loading: () => const SizedBox.shrink(),
                  error: (_, __) => const SizedBox.shrink(),
                ),
              ),
            ),

            // ── Products Grid ───────────────────────────────────────────
            productsAsync.when(
              loading: () => SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverGrid(
                  delegate: SliverChildBuilderDelegate(
                    (_, __) => const ProductCardShimmer(),
                    childCount: 6,
                  ),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                    childAspectRatio: 0.56,
                  ),
                ),
              ),
              error: (e, _) => SliverToBoxAdapter(
                child: _ErrorWidget(
                  message: e.toString(),
                  onRetry: () => ref.read(productsProvider.notifier).refresh(),
                ),
              ),
              data: (products) => products.isEmpty
                  ? SliverToBoxAdapter(child: _EmptyWidget(filter: filter))
                  : SliverPadding(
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
                                  child: ProductCard(product: products[i]),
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
      ),
    );
  }
}

class _ErrorWidget extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _ErrorWidget({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.wifi_off_rounded,
                color: AppColors.error, size: 56),
            const SizedBox(height: 16),
            Text('Bağlantı Hatası',
                style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 8),
            Text('Örnek veriler yükleniyor...',
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Yeniden Dene'),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyWidget extends StatelessWidget {
  final ProductFilter filter;
  const _EmptyWidget({required this.filter});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(60),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.search_off_rounded,
                color: AppColors.darkTextMuted, size: 56),
            const SizedBox(height: 16),
            Text('Ürün Bulunamadı',
                style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 8),
            if (filter.query.isNotEmpty)
              Text('"${filter.query}" için sonuç yok',
                  style: Theme.of(context).textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}
