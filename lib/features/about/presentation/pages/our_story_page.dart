import 'package:cheering/core/theme/app_text_theme.dart';
import 'package:cheering/core/widgets/widgets.dart';
import 'package:cheering/features/about/presentation/content/our_story_html.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';

class OurStoryPage extends StatelessWidget {
  const OurStoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return SliverScaffold(
      sideContentPadding: 16.w,
      appBar: CustomSliverAppBar(
        backgroundColor: context.colors.background.withValues(alpha: 0.4),
      ),
      bodyList: [
        HtmlWidget(
          ourStoryHtml,
          textStyle: context.textTheme.bodyLarge
              .withColor(context.colors.textPrimary)
              ?.copyWith(height: 1.7),
        ),
        SizedBox(height: 84.w),
      ],
    );
  }
}
