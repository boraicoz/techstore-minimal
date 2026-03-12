import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:badges/badges.dart' as badges;
import '../../../shared/providers/app_providers.dart';
import '../../../core/theme/app_theme.dart';

class HomeHeader extends ConsumerWidget {
  final TextEditingController searchController;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onFilterTap;
  final bool hasActiveFilter;

  const HomeHeader({
    super.key,
    required this.searchController,
    required this.onSearchChanged,
    required this.onFilterTap,
    required this.hasActiveFilter,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = ref.watch(themeProvider);
    final cartCount = ref.watch(cartCountProvider);
    final compareList = ref.watch(compareProvider);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top row
            Row(
              children: [
                // Logo
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: isDark
                          ? [AppColors.accent, AppColors.accentPurple]
                          : [AppColors.accentDeep, AppColors.accentPurple],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: const Icon(Icons.bolt_rounded,
                      color: Colors.white, size: 24),
                ),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'TechStore',
                      style: Theme.of(context).textTheme.headlineLarge,
                    ),
                    Text(
                      'Mükemmel cihazı bul',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
                const Spacer(),
                // Compare button
                if (compareList.isNotEmpty)
                  GestureDetector(
                    onTap: () => context.push('/compare'),
                    child: Container(
                      margin: const EdgeInsets.only(right: 8),
                      child: badges.Badge(
                        badgeContent: Text(
                          '${compareList.length}',
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 9,
                              fontWeight: FontWeight.w700),
                        ),
                        badgeStyle: const badges.BadgeStyle(
                            badgeColor: AppColors.accentPurple),
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: isDark ? AppColors.darkCard : AppColors.lightSurface,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isDark ? AppColors.darkCardBorder : AppColors.lightCardBorder,
                            ),
                          ),
                          child: Icon(Icons.compare_arrows_rounded,
                              color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                              size: 18),
                        ),
                      ),
                    ),
                  ),
                // Cart button
                GestureDetector(
                  onTap: () => context.push('/cart'),
                  child: badges.Badge(
                    showBadge: cartCount > 0,
                    badgeContent: Text(
                      '$cartCount',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.w700),
                    ),
                    badgeStyle: const badges.BadgeStyle(
                        badgeColor: AppColors.accent),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.darkCard : AppColors.lightSurface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isDark ? AppColors.darkCardBorder : AppColors.lightCardBorder,
                        ),
                      ),
                      child: Icon(Icons.shopping_bag_outlined,
                          color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                          size: 18),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Search + Filter row
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: searchController,
                    onChanged: onSearchChanged,
                    style: TextStyle(
                      color: isDark
                          ? AppColors.darkTextPrimary
                          : AppColors.lightTextPrimary,
                      fontSize: 14,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Ürün, marka veya kategori ara...',
                      prefixIcon: const Icon(Icons.search_rounded, size: 20),
                      suffixIcon: searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear_rounded, size: 16),
                              onPressed: () {
                                searchController.clear();
                                onSearchChanged('');
                              },
                            )
                          : null,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                GestureDetector(
                  onTap: onFilterTap,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: hasActiveFilter
                          ? (isDark ? AppColors.accent : AppColors.accentDeep)
                          : (isDark ? AppColors.darkCard : AppColors.lightSurface),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: hasActiveFilter
                            ? (isDark ? AppColors.accent : AppColors.accentDeep)
                            : (isDark ? AppColors.darkCardBorder : AppColors.lightCardBorder),
                      ),
                      boxShadow: hasActiveFilter
                          ? [BoxShadow(
                              color: AppColors.accent.withValues(alpha: 0.3),
                              blurRadius: 10)]
                          : null,
                    ),
                    child: Icon(
                      Icons.tune_rounded,
                      color: hasActiveFilter
                          ? (isDark ? AppColors.darkBg : Colors.white)
                          : (isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
                      size: 22,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
