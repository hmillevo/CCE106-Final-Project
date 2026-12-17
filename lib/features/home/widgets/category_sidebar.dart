import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../models/category_model.dart';

/// Vertical sidebar for category filtering (replaces the old horizontal chips).
class CategorySidebar extends StatelessWidget {
  final List<CategoryModel> categories;
  final String selectedId;
  final void Function(String id) onSelected;

  const CategorySidebar({
    super.key,
    required this.categories,
    required this.selectedId,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 100,
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(
          right: BorderSide(color: AppColors.cardBorder, width: 1),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(25),
            blurRadius: 8,
            offset: const Offset(3, 0),
          ),
        ],
      ),
      child: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          // "All" item
          _SidebarItem(
            label: 'All',
            icon: Icons.restaurant_menu_rounded,
            isSelected: selectedId.isEmpty,
            onTap: () => onSelected(''),
          ),
          // Category items
          ...categories.map((cat) => _SidebarItem(
                label: cat.name,
                icon: _iconForCategory(cat.id),
                isSelected: selectedId == cat.id,
                onTap: () => onSelected(cat.id),
              )),
        ],
      ),
    );
  }

  /// Returns a fitting icon for each category.
  IconData _iconForCategory(String id) {
    switch (id) {
      case 'sisig_meals':
        return Icons.rice_bowl_rounded;
      case 'sisig_platters':
        return Icons.dinner_dining_rounded;
      case 'side_dish':
        return Icons.tapas_rounded;
      case 'soup_noodles':
        return Icons.ramen_dining_rounded;
      default:
        return Icons.fastfood_rounded;
    }
  }
}

// ─── Single sidebar item ──────────────────────────────────────────────────────

class _SidebarItem extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _SidebarItem({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.accentLight : Colors.transparent,
          border: Border(
            left: BorderSide(
              color: isSelected ? AppColors.primary : Colors.transparent,
              width: 4,
            ),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 24,
              color: isSelected ? AppColors.primary : AppColors.textSecondary,
            ),
            const SizedBox(height: 6),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                color: isSelected ? AppColors.primary : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
