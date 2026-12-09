import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../base/widgets/app_surfaces.dart';
import '../../base/widgets/category_scroller.dart';
import 'package:get/get.dart';

import '../../base/res/styles/app_styles.dart';
import '../controllers/category_controller.dart';
import '../models/category_model.dart';
import '../models/product_model.dart';
import 'product_list_by_category.dart';

class CategoryList extends StatefulWidget {
  const CategoryList({super.key});

  @override
  State<CategoryList> createState() => _CategoryListState();
}

class _CategoryListState extends State<CategoryList> {
  late CategoryController categoryController;

  @override
  void initState() {
    super.initState();
    categoryController = Get.put(CategoryController());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppStyles.bgColor,
      appBar: AppBar(
        title: Text("Categories"),
      ),
      body: Obx(() {
        if (categoryController.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (categoryController.categories.isEmpty) {
          return const EmptyState(
            icon: Icons.category_outlined,
            title: 'No categories yet',
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          itemCount: categoryController.categories.length,
          separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            final CategoryModel category = categoryController.categories[index];
            return AppCard(
              padding: const EdgeInsets.all(12),
              onTap: () {
                final categoryProduct = CategoryProductModel(
                  id: category.id,
                  title: category.title,
                );
                Get.to(
                  () => ProductListByCategory(category: categoryProduct),
                  transition: Transition.rightToLeftWithFade,
                  duration: const Duration(milliseconds: 500),
                );
              },
              child: Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: AppStyles.surfaceSunken,
                      borderRadius: BorderRadius.circular(AppStyles.radiusSm),
                    ),
                    alignment: Alignment.center,
                    child: SvgPicture.asset(
                      categoryIconAsset(category.slug),
                      width: 26,
                      height: 26,
                      colorFilter:
                          const ColorFilter.mode(AppStyles.ink, BlendMode.srcIn),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(category.title, style: AppType.titleStrong),
                  ),
                  const Icon(Icons.chevron_right_rounded,
                      color: AppStyles.inkTertiary),
                ],
              ),
            );
          },
        );
      }),
    );
  }
}
