import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_theme.dart';
import '../../../core/localization/app_translator.dart';

/// Horizontal scrollable category filter pills with navy active state.
class CategoryFilterBar extends StatelessWidget {
  const CategoryFilterBar({
    super.key,
    required this.categories,
    required this.selectedCategory,
    required this.onSelect,
  });

  final List<String> categories;
  final String selectedCategory;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: categories.length,
        separatorBuilder: (_, _) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final label = categories[index];
          final isSelected = label == selectedCategory;
          final bool isDark = AppTheme.isDark(context);

          return InkWell(
            onTap: () => onSelect(label),
            borderRadius: BorderRadius.circular(18),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isSelected
                    ? (isDark ? AppColors.blue : AppColors.navy)
                    : (isDark ? AppColors.cardDark : const Color(0xFFEDF2FA)),
                borderRadius: BorderRadius.circular(18),
                border: isDark && !isSelected
                    ? Border.all(color: AppColors.borderDark)
                    : null,
              ),
              child: Text(
                AppTranslator.text(label),
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: isSelected
                      ? AppColors.white
                      : AppTheme.titleColor(context),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
