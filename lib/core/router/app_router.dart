import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../features/home/screens/home_screen.dart';
import '../../features/product/screens/product_detail_screen.dart';
import '../../features/cart/screens/cart_screen.dart';
import '../../features/compare/screens/compare_screen.dart';
import '../../shared/models/product_model.dart';
import '../shell/main_shell.dart';

final appRouter = GoRouter(
  initialLocation: '/',
  debugLogDiagnostics: false,
  routes: [
    ShellRoute(
      builder: (context, state, child) => MainShell(child: child),
      routes: [
        GoRoute(
          path: '/',
          name: 'home',
          pageBuilder: (ctx, state) => const NoTransitionPage(child: HomeScreen()),
        ),
        GoRoute(
          path: '/discover',
          name: 'discover',
          pageBuilder: (ctx, state) => const NoTransitionPage(child: HomeScreen(isDiscover: true)),
        ),
        GoRoute(
          path: '/favorites',
          name: 'favorites',
          pageBuilder: (ctx, state) => const NoTransitionPage(child: HomeScreen(isFavorites: true)),
        ),
        GoRoute(
          path: '/profile',
          name: 'profile',
          pageBuilder: (ctx, state) => const NoTransitionPage(child: HomeScreen(isProfile: true)),
        ),
      ],
    ),
    GoRoute(
      path: '/product/:id',
      name: 'product',
      pageBuilder: (ctx, state) {
        final product = state.extra as Product;
        return CustomTransitionPage(
          child: ProductDetailScreen(product: product),
          transitionsBuilder: (ctx, a, sa, child) {
            return SlideTransition(
              position: Tween(begin: const Offset(1, 0), end: Offset.zero)
                  .chain(CurveTween(curve: Curves.easeInOutCubic))
                  .animate(a),
              child: child,
            );
          },
          transitionDuration: const Duration(milliseconds: 350),
        );
      },
    ),
    GoRoute(
      path: '/cart',
      name: 'cart',
      pageBuilder: (ctx, state) => CustomTransitionPage(
        child: const CartScreen(),
        transitionsBuilder: (ctx, a, sa, child) =>
            FadeTransition(opacity: a, child: child),
        transitionDuration: const Duration(milliseconds: 250),
      ),
    ),
    GoRoute(
      path: '/compare',
      name: 'compare',
      pageBuilder: (ctx, state) => CustomTransitionPage(
        child: const CompareScreen(),
        transitionsBuilder: (ctx, a, sa, child) {
          return SlideTransition(
            position: Tween(begin: const Offset(0, 1), end: Offset.zero)
                .chain(CurveTween(curve: Curves.easeOutCubic))
                .animate(a),
            child: child,
          );
        },
        transitionDuration: const Duration(milliseconds: 350),
      ),
    ),
  ],
);
