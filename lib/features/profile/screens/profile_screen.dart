import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/providers/app_providers.dart';
import '../../../core/theme/app_theme.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = ref.watch(themeProvider);
    final favCount = ref.watch(favoritesProvider).length;
    final cartItems = ref.watch(cartProvider);
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBg : AppColors.lightBg,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          const SliverAppBar(
            floating: true,
            snap: true,
            title: Text('Profil'),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  // Avatar
                  Container(
                    width: 90,
                    height: 90,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [scheme.primary, scheme.secondary],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      shape: BoxShape.circle,
                    ),
                    child: const Center(
                      child: Text(
                        'T',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 36,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text('TechStore Kullanıcısı',
                      style: Theme.of(context).textTheme.headlineMedium),
                  Text('flutter@techstore.dev',
                      style: Theme.of(context).textTheme.bodyMedium),

                  const SizedBox(height: 24),

                  // Stats row
                  Row(
                    children: [
                      _StatCard(
                        label: 'Favoriler',
                        value: '$favCount',
                        icon: Icons.favorite_rounded,
                        color: AppColors.error,
                        isDark: isDark,
                      ),
                      const SizedBox(width: 12),
                      _StatCard(
                        label: 'Sepet',
                        value: '${cartItems.length}',
                        icon: Icons.shopping_bag_rounded,
                        color: scheme.primary,
                        isDark: isDark,
                      ),
                      const SizedBox(width: 12),
                      _StatCard(
                        label: 'Sipariş',
                        value: '0',
                        icon: Icons.receipt_long_rounded,
                        color: AppColors.success,
                        isDark: isDark,
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // Settings section
                  _SectionHeader('Ayarlar', context),
                  const SizedBox(height: 10),

                  // Theme toggle
                  _SettingsTile(
                    icon: isDark
                        ? Icons.dark_mode_rounded
                        : Icons.light_mode_rounded,
                    title: 'Tema',
                    subtitle:
                        isDark ? 'Karanlık mod aktif' : 'Aydınlık mod aktif',
                    isDark: isDark,
                    trailing: GestureDetector(
                      onTap: () => ref.read(themeProvider.notifier).toggle(),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        width: 52,
                        height: 28,
                        decoration: BoxDecoration(
                          color:
                              isDark ? scheme.primary : AppColors.darkVariant,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Stack(
                          children: [
                            AnimatedPositioned(
                              duration: const Duration(milliseconds: 250),
                              curve: Curves.easeInOut,
                              left: isDark ? 26 : 2,
                              top: 2,
                              child: Container(
                                width: 24,
                                height: 24,
                                decoration: const BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  isDark
                                      ? Icons.nightlight_round
                                      : Icons.wb_sunny_rounded,
                                  color: isDark
                                      ? AppColors.darkBg
                                      : AppColors.accentGold,
                                  size: 14,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),
                  _SettingsTile(
                    icon: Icons.notifications_outlined,
                    title: 'Bildirimler',
                    subtitle: 'Fırsat ve kampanya bildirimleri',
                    isDark: isDark,
                    trailing: Icon(Icons.chevron_right_rounded,
                        color: isDark
                            ? AppColors.darkTextMuted
                            : AppColors.lightTextMuted),
                  ),
                  const SizedBox(height: 10),
                  _SettingsTile(
                    icon: Icons.language_outlined,
                    title: 'Dil',
                    subtitle: 'Türkçe',
                    isDark: isDark,
                    trailing: Icon(Icons.chevron_right_rounded,
                        color: isDark
                            ? AppColors.darkTextMuted
                            : AppColors.lightTextMuted),
                  ),

                  const SizedBox(height: 24),
                  _SectionHeader('Hakkında', context),
                  const SizedBox(height: 10),
                  _SettingsTile(
                    icon: Icons.info_outline_rounded,
                    title: 'Uygulama Bilgisi',
                    subtitle: 'TechStore v2.0.0 — Flutter Eğitim Projesi',
                    isDark: isDark,
                    trailing: const SizedBox.shrink(),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color:
                          isDark ? AppColors.darkCard : AppColors.lightSurface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isDark
                            ? AppColors.darkCardBorder
                            : AppColors.lightCardBorder,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('Kullanılan Teknolojiler',
                            style: Theme.of(context).textTheme.titleMedium),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            'Flutter 3.x',
                            'Riverpod',
                            'Go Router',
                            'Hive',
                            'DummyJSON API',
                            'Google Fonts',
                          ]
                              .map((t) => Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 5),
                                    decoration: BoxDecoration(
                                      color:
                                          scheme.primary.withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                          color: scheme.primary
                                              .withValues(alpha: 0.3)),
                                    ),
                                    child: Text(t,
                                        style: TextStyle(
                                          color: scheme.primary,
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                        )),
                                  ))
                              .toList(),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 120),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label, value;
  final IconData icon;
  final Color color;
  final bool isDark;
  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCard : AppColors.lightSurface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color:
                isDark ? AppColors.darkCardBorder : AppColors.lightCardBorder,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 4),
            Text(value,
                style: TextStyle(
                  color: isDark
                      ? AppColors.darkTextPrimary
                      : AppColors.lightTextPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                )),
            Text(label,
                style: TextStyle(
                  color: isDark
                      ? AppColors.darkTextMuted
                      : AppColors.lightTextMuted,
                  fontSize: 11,
                )),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final BuildContext ctx;
  const _SectionHeader(this.title, this.ctx);

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(title,
          style: Theme.of(ctx).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              )),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title, subtitle;
  final bool isDark;
  final Widget trailing;
  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.isDark,
    required this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppColors.darkCardBorder : AppColors.lightCardBorder,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkVariant : AppColors.lightVariant,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon,
                color: isDark
                    ? AppColors.darkTextSecondary
                    : AppColors.lightTextSecondary,
                size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: TextStyle(
                      color: isDark
                          ? AppColors.darkTextPrimary
                          : AppColors.lightTextPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    )),
                Text(subtitle,
                    style: TextStyle(
                      color: isDark
                          ? AppColors.darkTextMuted
                          : AppColors.lightTextMuted,
                      fontSize: 12,
                    )),
              ],
            ),
          ),
          trailing,
        ],
      ),
    );
  }
}
