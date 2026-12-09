import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../res/styles/app_styles.dart';

class FilterChipsRow extends StatelessWidget {
  final List<String> filters;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  const FilterChipsRow({
    super.key,
    required this.filters,
    required this.selectedIndex,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 38,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: filters.length,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        separatorBuilder: (context, index) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final isSelected = index == selectedIndex;
          return Semantics(
            button: true,
            selected: isSelected,
            child: GestureDetector(
              onTap: () {
                if (!isSelected) HapticFeedback.selectionClick();
                onSelected(index);
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOut,
                padding: const EdgeInsets.symmetric(horizontal: 18),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isSelected ? AppStyles.ink : AppStyles.surface,
                  border: Border.all(
                    color: isSelected ? AppStyles.ink : AppStyles.hairline,
                  ),
                  borderRadius: BorderRadius.circular(AppStyles.radiusPill),
                ),
                child: Text(
                  filters[index],
                  style: AppType.label.copyWith(
                    color: isSelected ? AppStyles.surface : AppStyles.inkSecondary,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
