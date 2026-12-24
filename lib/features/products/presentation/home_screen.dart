import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shoplite/core/network/connectivity_provider.dart';
import 'package:shoplite/core/theme/app_sizes.dart';
import 'package:shoplite/core/theme/app_spacing.dart';
import 'package:shoplite/core/widgets/error_view.dart';
import 'package:shoplite/core/widgets/offline_banner.dart';
import 'package:shoplite/features/auth/presentation/providers/session_notifier.dart';
import 'package:shoplite/features/products/presentation/providers/category_providers.dart';
import 'package:shoplite/features/products/presentation/providers/home_products_notifier.dart';
import 'package:shoplite/features/products/presentation/providers/home_products_state.dart';
import 'package:shoplite/features/products/presentation/providers/promo_providers.dart';
import 'package:shoplite/features/products/presentation/widgets/category_chips.dart';
import 'package:shoplite/features/products/presentation/widgets/home_header.dart';
import 'package:shoplite/features/products/presentation/widgets/home_search_bar.dart';
import 'package:shoplite/features/products/presentation/widgets/home_skeleton.dart';
import 'package:shoplite/features/products/presentation/widgets/load_more_footer.dart';
import 'package:shoplite/features/products/presentation/widgets/product_card.dart';
import 'package:shoplite/features/products/presentation/widgets/product_grid.dart';
import 'package:shoplite/features/products/presentation/widgets/promo_card.dart';

/// Home tab: greeting, search, categories, promo and the product grid.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final products = ref.watch(homeProductsProvider);
    final isOffline = ref.watch(isOfflineProvider).value ?? false;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            if (isOffline)
              OfflineBanner(
                message: products.hasValue
                    ? "You're offline. Showing saved products."
                    : "You're offline.",
              ),
            Expanded(
              child: switch (products) {
                // Products are, or were, on screen: keep the page visible.
                AsyncValue(hasValue: true) => _HomeContent(
                  products: products,
                  isOffline: isOffline,
                ),
                // isLoading comes first, so Retry shows the skeleton again.
                AsyncValue(isLoading: true) => const HomeSkeleton(),
                _ => Center(
                  child: SingleChildScrollView(
                    child: _ProductsError(onRetry: () => _reload(ref)),
                  ),
                ),
              },
            ),
          ],
        ),
      ),
    );
  }
}

// Loads page 1 again, plus whatever else failed with it.
void _reload(WidgetRef ref) {
  ref.invalidate(homeProductsProvider);
  if (ref.read(categoriesProvider).hasError) ref.invalidate(categoriesProvider);
  if (ref.read(promoDiscountProvider).hasError) {
    ref.invalidate(promoDiscountProvider);
  }
}

class _HomeContent extends ConsumerWidget {
  const _HomeContent({required this.products, required this.isOffline});

  // Start loading this many pixels before the end of the list.
  static const _loadMoreDistance = 600.0;

  // The chip row is 48 px tall for tapping, but the chips look 36 px.
  static const _chipTapSpace =
      (AppSizes.minTapTarget - AppSizes.chipHeight) / 2;

  final AsyncValue<HomeProductsState> products;
  final bool isOffline;

  bool _onScroll(Notification notification, WidgetRef ref) {
    // depth 0 = this page's own scrolling, not the chip row's.
    final metrics = switch (notification) {
      ScrollUpdateNotification(depth: 0, :final metrics) => metrics,
      // Sent when the content size changes, e.g. page 1 doesn't fill a tablet.
      ScrollMetricsNotification(depth: 0, :final metrics) => metrics,
      _ => null,
    };
    if (metrics == null || metrics.extentAfter > _loadMoreDistance) {
      return false;
    }
    // After a failure only the Retry button loads again.
    if (products.value?.loadMoreFailure == null) {
      ref.read(homeProductsProvider.notifier).loadMore();
    }
    return false;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(sessionNotifierProvider).value;

    return NotificationListener<Notification>(
      onNotification: (notification) => _onScroll(notification, ref),
      child: CustomScrollView(
        slivers: [
          _section(
            top: AppSpacing.xl,
            child: HomeHeader(
              firstName: user?.firstName ?? '',
              imageUrl: user?.image ?? '',
            ),
          ),
          _section(
            top: AppSpacing.xl,
            child: HomeSearchBar(
              // TODO: open the Search screen when it exists.
              onTap: () => _showMessage(
                context,
                isOffline
                    ? "Search isn't available offline."
                    : 'Search is coming soon.',
              ),
            ),
          ),
          // No side padding: the chips scroll to the screen edges.
          const SliverPadding(
            padding: EdgeInsets.only(top: AppSpacing.xl - _chipTapSpace),
            sliver: SliverToBoxAdapter(child: CategoryChips()),
          ),
          _section(
            top: AppSpacing.xl + AppSpacing.xs - _chipTapSpace,
            child: const PromoCard(),
          ),
          _section(
            top: AppSpacing.sectionGap,
            child: _GridTitle(
              // The old total is hidden while another category loads.
              total: products.isLoading || products.hasError
                  ? null
                  : products.value?.total,
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenPadding,
              AppSpacing.md,
              AppSpacing.screenPadding,
              AppSpacing.xl,
            ),
            sliver: _productsSliver(context, ref),
          ),
        ],
      ),
    );
  }

  Widget _productsSliver(BuildContext context, WidgetRef ref) {
    // Another category is loading.
    if (products.isLoading) return const ProductGridSkeleton();
    if (products.hasError) {
      return SliverToBoxAdapter(
        child: _ProductsError(onRetry: () => _reload(ref)),
      );
    }

    final home = products.requireValue;
    return SliverMainAxisGroup(
      slivers: [
        ProductGrid(
          itemCount: home.products.length,
          itemBuilder: (context, index) => ProductCard(
            product: home.products[index],
            // TODO: open Product detail and add to the cart when they exist.
            onTap: () =>
                _showMessage(context, 'Product details are coming soon.'),
            onAddToCart: () => _showMessage(context, 'Cart is coming soon.'),
          ),
        ),
        SliverToBoxAdapter(
          child: LoadMoreFooter(
            isLoading: home.isLoadingMore,
            failure: home.loadMoreFailure,
            onRetry: ref.read(homeProductsProvider.notifier).loadMore,
          ),
        ),
      ],
    );
  }

  // One full-width part of the page with the normal side padding.
  Widget _section({required double top, required Widget child}) {
    return SliverPadding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.screenPadding,
        top,
        AppSpacing.screenPadding,
        0,
      ),
      sliver: SliverToBoxAdapter(child: child),
    );
  }

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}

class _GridTitle extends StatelessWidget {
  const _GridTitle({required this.total});

  final int? total;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final total = this.total;

    return Row(
      children: [
        Expanded(child: Text('Popular picks', style: textTheme.titleLarge)),
        if (total != null)
          Text(
            total == 1 ? '1 item' : '$total items',
            style: textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
      ],
    );
  }
}

class _ProductsError extends StatelessWidget {
  const _ProductsError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return ErrorView(
      message:
          "We couldn't load products right now. "
          'Please check your connection and try again.',
      onRetry: onRetry,
    );
  }
}
