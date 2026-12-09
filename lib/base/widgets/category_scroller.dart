import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../res/styles/app_styles.dart';

/// Line icons drawn in one style for the catalog's categories. Unknown
/// categories get a generic bag in the same style, never a mismatched photo.
const _categoryIcons = {
  't-shirts': 't-shirts',
  'tshirts': 't-shirts',
  'shirts': 't-shirts',
  'jackets': 'jackets',
  'pants': 'pants',
  'trousers': 'pants',
  'sneakers': 'sneakers',
  'shoes': 'sneakers',
  'watch': 'watch',
  'watches': 'watch',
  'glasses': 'glasses',
  'eyewear': 'glasses',
};

String categoryIconAsset(String slugOrTitle) {
  final key = slugOrTitle.trim().toLowerCase().replaceAll(' ', '-');
  return 'assets/icons/categories/${_categoryIcons[key] ?? 'default'}.svg';
}

class CategoryScroller extends StatelessWidget {
  /// Each item: {'label': ..., 'slug': ...}. 'image' is accepted but unused.
  final List<Map<String, String>> items;
  final void Function(String label)? onTap;

  const CategoryScroller({
    super.key,
    required this.items,
    required this.onTap,
  });

  static const double tileSize = 64;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: tileSize + 34,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        clipBehavior: Clip.none,
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(width: 14),
        itemBuilder: (context, index) {
          final item = items[index];
          final label = item['label']!;
          return _CategoryTile(
            label: label,
            asset: categoryIconAsset(item['slug'] ?? label),
            onTap: onTap == null ? null : () => onTap!(label),
          );
        },
      ),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({required this.label, required this.asset, this.onTap});

  final String label;
  final String asset;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    const size = CategoryScroller.tileSize;
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: SizedBox(
          width: size + 8,
          child: Column(
            children: [
              Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  color: AppStyles.surface,
                  borderRadius: BorderRadius.circular(AppStyles.radiusMd),
                  boxShadow: AppStyles.elevation1,
                ),
                alignment: Alignment.center,
                child: SvgPicture.asset(
                  asset,
                  width: 28,
                  height: 28,
                  colorFilter:
                      const ColorFilter.mode(AppStyles.ink, BlendMode.srcIn),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.fade,
                softWrap: false,
                textAlign: TextAlign.center,
                style: AppType.meta.copyWith(color: AppStyles.inkSecondary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
