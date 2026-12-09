import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import '../../base/res/styles/app_styles.dart';
import 'product_card.dart';

/// Skeleton grid shaped like [ProductCard]: same radii, square image frame,
/// two title lines and a price line.
class ProductCardShimmer extends StatelessWidget {
  const ProductCardShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      const spacing = 14.0;
      final cellWidth = (constraints.maxWidth - spacing) / 2;
      return GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        shrinkWrap: true,
        padding: EdgeInsets.zero,
        itemCount: 6,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: spacing,
          mainAxisSpacing: 16,
          mainAxisExtent:
              ProductCard.extentFor(cellWidth, MediaQuery.textScalerOf(context)),
        ),
        itemBuilder: (context, index) => Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: AppStyles.surface,
            borderRadius: BorderRadius.circular(AppStyles.radiusLg),
            boxShadow: AppStyles.elevation1,
          ),
          child: Shimmer.fromColors(
            baseColor: AppStyles.surfaceSunken,
            highlightColor: AppStyles.surface,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppStyles.surfaceSunken,
                      borderRadius:
                          BorderRadius.circular(AppStyles.radiusLg - 6),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                _bar(double.infinity),
                const SizedBox(height: 6),
                _bar(70),
                const SizedBox(height: 10),
                _bar(54, height: 14),
                const SizedBox(height: 6),
              ],
            ),
          ),
        ),
      );
    });
  }

  Widget _bar(double width, {double height = 11}) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            color: AppStyles.surfaceSunken,
            borderRadius: BorderRadius.circular(AppStyles.radiusPill),
          ),
        ),
      );
}
