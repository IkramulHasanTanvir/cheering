import 'package:cheering/core/theme/app_text_theme.dart';
import 'package:cheering/core/helpers/fly_to_cart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:scroll_to_index/scroll_to_index.dart';
import 'package:cheering/core/widgets/widgets.dart';
import 'package:cheering/features/food/presentation/bloc/restaurant_details_bloc.dart';
import 'package:cheering/features/food/presentation/bloc/restaurant_details_state.dart';
import 'package:cheering/features/food/presentation/widgets/menu_item_widget.dart';
import 'package:cheering/features/food/presentation/widgets/view_cart_button.dart';
import 'package:cheering/features/food/presentation/widgets/restaurant_flexible_background.dart';
import 'package:cheering/features/food/presentation/widgets/restaurant_app_bar_bottom.dart';
import 'package:cheering/features/food/domain/entities/menu.dart';
import 'package:cheering/features/food/presentation/widgets/menu_item_shimmer.dart';
import 'package:cheering/features/cart/cart.dart';
import 'package:cheering/core/router/route_paths.dart';
import 'package:go_router/go_router.dart';

class RestaurantDetailsPage extends StatefulWidget {
  const RestaurantDetailsPage({super.key});

  @override
  State<RestaurantDetailsPage> createState() => _RestaurantDetailsPageState();
}

class _RestaurantDetailsPageState extends State<RestaurantDetailsPage> {
  late AutoScrollController _scrollController;
  final ValueNotifier<int> _activeIndexNotifier = ValueNotifier<int>(0);
  final List<GlobalKey> _sectionKeys = [];
  final FlyToCartController _fly = FlyToCartController();

  bool _isAutoScrolling = false;

  @override
  void initState() {
    super.initState();
    _scrollController = AutoScrollController();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _activeIndexNotifier.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_isAutoScrolling || _sectionKeys.isEmpty) return;

    for (int i = 0; i < _sectionKeys.length; i++) {
      final key = _sectionKeys[i];
      if (key.currentContext != null) {
        final renderBox = key.currentContext!.findRenderObject() as RenderBox?;
        if (renderBox != null) {
          final position = renderBox.localToGlobal(Offset.zero).dy;
          if (position > 0 && position < 250) {
            if (_activeIndexNotifier.value != i) {
              _activeIndexNotifier.value = i;
            }
            break;
          }
        }
      }
    }
  }

  Future<void> _scrollToIndex(int index) async {
    _activeIndexNotifier.value = index;
    _isAutoScrolling = true;
    await _scrollController.scrollToIndex(
      index,
      preferPosition: AutoScrollPosition.begin,
      duration: const Duration(milliseconds: 400),
    );
    _isAutoScrolling = false;
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RestaurantDetailsBloc, RestaurantDetailsState>(
      buildWhen: (previous, current) => previous != current,
      builder: (context, state) {
        final restaurant = state.restaurant;
        final isClosed = restaurant != null && !restaurant.isOpen;
        return FlyToCartScope(
          controller: _fly,
          child: SliverScaffold(
            scrollController: _scrollController,
            appBar: CustomSliverAppBar(
              toolbarHeight: 0,
              expandedHeight: 416.w,
              flexibleBackground: RestaurantFlexibleBackground(
                restaurant: restaurant,
              ),
              bottom: RestaurantAppBarBottom(
                categories: state.validMenuCategories,
                activeIndexNotifier: _activeIndexNotifier,
                onTabTapped: _scrollToIndex,
              ),
            ),
            floatingActionButtonLocation:
                FloatingActionButtonLocation.centerFloat,
            floatingActionButton: isClosed
                ? Container(
                    margin: EdgeInsets.symmetric(horizontal: 16.w),
                    padding: EdgeInsets.symmetric(
                      vertical: 12.w,
                      horizontal: 16.w,
                    ),
                    decoration: BoxDecoration(
                      color: context.colors.black.withValues(alpha: 0.8),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.info_outline,
                          color: context.colors.white,
                          size: 18.r,
                        ),
                        SizedBox(width: 8.w),
                        Text(
                          context.l10n.restaurantIsCurrentlyClosed,
                          style: context.textTheme.titleSmall.withColor(
                            context.colors.white,
                          ),
                        ),
                      ],
                    ),
                  )
                : BlocBuilder<CartBloc, CartState>(
                    builder: (context, cartState) {
                      final itemCount = cartState.cart?.itemCount ?? 0;
                      return CartTarget(
                        controller: _fly,
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 250),
                          transitionBuilder: (child, animation) =>
                              FadeTransition(
                                opacity: animation,
                                child: ScaleTransition(
                                  scale: animation,
                                  child: child,
                                ),
                              ),
                          child: itemCount == 0
                              ? const SizedBox(
                                  key: ValueKey('empty'),
                                  width: 1,
                                  height: 1,
                                )
                              : KeyedSubtree(
                                  key: const ValueKey('cart'),
                                  child: TweenAnimationBuilder<double>(
                                    key: ValueKey(itemCount),
                                    tween: Tween(begin: 1.08, end: 1.0),
                                    duration: const Duration(milliseconds: 250),
                                    curve: Curves.easeOut,
                                    builder: (_, scale, child) =>
                                        Transform.scale(
                                          scale: scale,
                                          child: child,
                                        ),
                                    child: ViewCartButton(
                                      itemCount: itemCount,
                                      totalPrice:
                                          cartState.cart?.itemTotal ?? 0,
                                      onTap: () =>
                                          context.push(RoutePaths.cart),
                                    ),
                                  ),
                                ),
                        ),
                      );
                    },
                  ),
            bodyList: switch (state.status) {
              RestaurantDetailsStatus.initial ||
              RestaurantDetailsStatus.loading => [
                const MenuItemShimmer(count: 6),
              ],
              RestaurantDetailsStatus.failure => [
                EmptyState(message: state.failure?.message ?? ''),
              ],
              RestaurantDetailsStatus.success => _buildMenuSections(
                state.validMenuCategories,
                isRestaurantOpen: !isClosed,
              ),
            },
          ),
        );
      },
    );
  }

  List<Widget> _buildMenuSections(
    List<MenuCategory> categories, {
    required bool isRestaurantOpen,
  }) {
    if (categories.isEmpty) {
      return [
        SizedBox(height: 100.w),
        Center(child: Text(context.l10n.noMenuAvailable)),
      ];
    }

    final List<Widget> slivers = [];
    slivers.add(SizedBox(height: 20.w));

    if (_sectionKeys.length != categories.length) {
      _sectionKeys.clear();
      _sectionKeys.addAll(List.generate(categories.length, (_) => GlobalKey()));
    }

    for (int i = 0; i < categories.length; i++) {
      final category = categories[i];
      slivers.add(
        AutoScrollTag(
          key: ValueKey(i),
          controller: _scrollController,
          index: i,
          child: Column(
            key: _sectionKeys[i],
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                category.name,
                style: context.textTheme.titleLarge,
              ).horizontal(16.w),
              SizedBox(height: 12.w),
              ListView.separated(
                physics: const NeverScrollableScrollPhysics(),
                shrinkWrap: true,
                padding: EdgeInsets.zero,
                itemCount: category.items.length,
                separatorBuilder: (context, index) => SizedBox(height: 16.w),
                itemBuilder: (context, itemIndex) {
                  return CustomItemAnimator(
                    index: itemIndex,
                    animationType: CustomItemAnimationType.slide,
                    child: MenuItemWidget(
                      menuItem: category.items[itemIndex],
                      isRestaurantOpen: isRestaurantOpen,
                    ),
                  );
                },
              ),
              SizedBox(height: 24.w),
            ],
          ),
        ),
      );
    }

    slivers.add(SizedBox(height: 140.w));
    return slivers;
  }
}
