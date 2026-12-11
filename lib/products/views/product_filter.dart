import '../../base/utils/currency.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../base/res/styles/app_styles.dart';
import '../controllers/search_and_filter_controller.dart';
import 'product_list_by_filters.dart';

class FilterScreen extends StatelessWidget {
  const FilterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final FilterController controller = Get.put(FilterController());

    return Scaffold(
      backgroundColor: AppStyles.bgColor,
      appBar: AppBar(
        title: Text("Filter"),
      ),
      body: Obx(() {
        // Show loading indicator if filterOptions is null
        if (controller.filterOptions.value == null) {
          return const Center(child: CircularProgressIndicator());
        }

        return ListView(
          padding: const EdgeInsets.only(left: 20, right: 20, top: 20),
          shrinkWrap: true,
          children: [
            _buildSection(
              'Brands',
              controller.brands,
              controller.selectedBrand.value,
              (i) => controller.updateBrand(i),
            ),
            _buildSection(
              'Gender',
              controller.gender,
              controller.selectedGender.value,
              (i) => controller.updateGender(i),
            ),
            _buildSection(
              'Sort by',
              controller.sortBy,
              controller.selectedSort.value,
              (i) => controller.updateSort(i),
            ),
            const SizedBox(height: 20),
            const Text('Pricing Range',
                style: TextStyle(fontWeight: FontWeight.bold)),
            RangeSlider(
              values: controller.priceRange.value,
              min: controller.filterOptions.value!.priceRange['min']?.toDouble() ?? 150.0,
              max: controller.filterOptions.value!.priceRange['max']?.toDouble() ?? 1000.0,
              divisions: 10,
              // The range is in the catalogue's base currency (what the API
              // filters on); labels show it in the shopper's currency.
              labels: RangeLabels(
                Money.base(controller.priceRange.value.start.round()),
                Money.base(controller.priceRange.value.end.round()),
              ),
              onChanged: (values) => controller.updatePriceRange(values),
            ),
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('150'),
                Text('200'),
                Text('500'),
                Text('900'),
                Text('1000+'),
              ],
            ),
            const SizedBox(height: 20),
            const Text('Reviews',
                style: TextStyle(fontWeight: FontWeight.bold)),
            ...List.generate(controller.ratings.length, (i) {
              return RadioListTile(
                value: i,
                groupValue: controller.selectedRating.value,
                onChanged: (val) => controller.updateRating(val!),
                title: Row(
                  children: [
                    Row(
                      children: List.generate(
                          5,
                          (_) => const Icon(Icons.star_rounded,
                              color: AppStyles.ink, size: 20)),
                    ),
                    const SizedBox(width: 10),
                    Text(controller.ratings[i]),
                  ],
                ),
              );
            }),
          ],
        );
      }),
      bottomNavigationBar: LayoutBuilder(
        builder: (context, constraints) {
          final screenWidth = MediaQuery.of(context).size.width;
          final isSmallScreen = screenWidth < 360;
          final horizontalPadding = screenWidth * 0.05;
          final verticalPadding = screenWidth * 0.025;
          final buttonPadding = EdgeInsets.symmetric(
            horizontal: screenWidth * 0.05,
            vertical: screenWidth * 0.035,
          );
          final textScaleFactor = screenWidth < 400 ? 0.9 : 1.0;

          return Padding(
            padding: EdgeInsets.symmetric(
              horizontal: horizontalPadding,
              vertical: verticalPadding,
            ),
            child: isSmallScreen
                ? Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      OutlinedButton(
                        onPressed: () {
                          controller.resetFilters();
                        },
                        child: Text(
                          'Reset',
                          textScaler: TextScaler.linear(textScaleFactor),
                          style: AppStyles.headLineStyle3.copyWith(
                            color: AppStyles.ink,
                          ),
                        ),
                      ),
                      SizedBox(height: verticalPadding),
                      ElevatedButton.icon(
                        onPressed: () {
                          controller.applyFilters();
                          Get.to(() => const ProductListByFilters(),
                              transition: Transition.rightToLeftWithFade,
                              duration: const Duration(milliseconds: 500));
                        },
                        icon: Icon(
                          Icons.local_shipping_outlined,
                          color: AppStyles.ink,
                        ),
                        label: Text(
                          'Apply',
                          textScaler: TextScaler.linear(textScaleFactor),
                          style: AppStyles.headLineStyle3.copyWith(
                            color: AppStyles.ink,
                          ),
                        ),
                      ),
                    ],
                  )
                : Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            controller.resetFilters();
                          },
                          child: Text(
                            'Reset',
                            textScaler: TextScaler.linear(textScaleFactor),
                            style: AppStyles.headLineStyle3.copyWith(
                              color: AppStyles.ink,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: horizontalPadding),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            controller.applyFilters();
                            Get.to(() => const ProductListByFilters(),
                                transition: Transition.rightToLeftWithFade,
                                duration: const Duration(milliseconds: 500));
                          },
                          icon: Icon(
                            Icons.local_shipping_outlined,
                            color: AppStyles.ink,
                          ),
                          label: Text(
                            'Apply',
                            textScaler: TextScaler.linear(textScaleFactor),
                            style: AppStyles.headLineStyle3.copyWith(
                              color: AppStyles.ink,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
          );
        },
      ),
    );
  }

  Widget _buildSection(
      String title, List<String> items, int selected, Function(int) onSelected) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: List.generate(items.length, (i) {
            return ChoiceChip(
              label: Text(items[i]),
              selected: selected == i,
              onSelected: (_) => onSelected(i),
              backgroundColor: AppStyles.surfaceSunken,
              labelStyle:
                  TextStyle(color: selected == i ? Colors.white : AppStyles.ink),
              shape: RoundedRectangleBorder(
                side: BorderSide(
                  color: selected == i
                      ? AppStyles.ink
                      : AppStyles.hairline,
                ),
                borderRadius: BorderRadius.circular(AppStyles.radiusMd),
              ),
            );
          }),
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}