import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import '../res/styles/app_styles.dart';
import 'category_scroller.dart';

class CategoryShimmer extends StatelessWidget {
  const CategoryShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    const size = CategoryScroller.tileSize;
    return SizedBox(
      height: size + 34,
      child: Shimmer.fromColors(
        baseColor: AppStyles.surfaceSunken,
        highlightColor: AppStyles.surface,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          itemCount: 6,
          separatorBuilder: (_, __) => const SizedBox(width: 14),
          itemBuilder: (_, __) => SizedBox(
            width: size + 8,
            child: Column(
              children: [
                Container(
                  width: size,
                  height: size,
                  decoration: BoxDecoration(
                    color: AppStyles.surfaceSunken,
                    borderRadius: BorderRadius.circular(AppStyles.radiusMd),
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  width: 44,
                  height: 10,
                  decoration: BoxDecoration(
                    color: AppStyles.surfaceSunken,
                    borderRadius: BorderRadius.circular(AppStyles.radiusPill),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
