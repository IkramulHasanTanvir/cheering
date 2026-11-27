import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:cheering/core/router/route_paths.dart';
import 'package:cheering/core/utils/assets/assets.gen.dart';
import 'package:cheering/core/widgets/widgets.dart';
import 'package:cheering/features/food/presentation/widgets/menu_category_tabs.dart';
import 'package:cheering/features/food/domain/entities/menu.dart';

class RestaurantAppBarBottom extends StatelessWidget
    implements PreferredSizeWidget {
  const RestaurantAppBarBottom({
    super.key,
    required this.categories,
    required this.activeIndexNotifier,
    required this.onTabTapped,
  });
  final List<MenuCategory> categories;
  final ValueNotifier<int> activeIndexNotifier;
  final ValueChanged<int> onTabTapped;

  @override
  Widget build(BuildContext context) {
    return CustomContainer(
      topLeftRadius: 32.r,
      topRightRadius: 32.r,
      color: context.colors.background,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(height: 10.w),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: AppTextField(
              onTap: () => context.push(RoutePaths.search),
              readOnly: true,
              validatorType: null,
              hintText: context.l10n.searchMenu,
              prefixIcon: Assets.icons.search.svg(),
              style: FieldStyle(
                verticalPadding: 12.w,
                fillColor: context.colors.bgSecondary,
                borderColor: context.colors.background,
                borderRadius: 99.r,
              ),
            ),
          ),
          SizedBox(height: 20.w),
          MenuCategoryTabs(
            categories: categories,
            activeIndexNotifier: activeIndexNotifier,
            onTabTapped: onTabTapped,
          ),
        ],
      ),
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(122.w);
}
