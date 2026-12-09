import 'package:flutter/material.dart';
import '../models/trip_filter_state.dart';
import '../theme/app_theme.dart';

class TripFilterBar extends StatelessWidget {
  final List<String> categories;
  final TripFilterState filterState;
  final bool hasSearchOrFilter;
  final ValueChanged<String> onCategoryChanged;
  final VoidCallback onOpenFilterSheet;
  final VoidCallback onResetAll;

  const TripFilterBar({
    super.key,
    required this.categories,
    required this.filterState,
    required this.hasSearchOrFilter,
    required this.onCategoryChanged,
    required this.onOpenFilterSheet,
    required this.onResetAll,
  });

  @override
  Widget build(BuildContext context) {
    final activeCount = filterState.activeCount;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 38,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: categories.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final cat = categories[index];
              final isSelected = filterState.category == cat;
              final label = cat[0].toUpperCase() + cat.substring(1);

              return ChoiceChip(
                label: Text(label),
                selected: isSelected,
                selectedColor: AppTheme.primary,
                backgroundColor: AppTheme.softTint,
                labelStyle: TextStyle(
                  color: isSelected ? Colors.white : AppTheme.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
                onSelected: (_) => onCategoryChanged(cat),
              );
            },
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            ActionChip(
              avatar: Icon(
                Icons.tune,
                size: 16,
                color: activeCount > 0 ? Colors.white : AppTheme.primaryDark,
              ),
              label: Text(
                activeCount > 0 ? 'Filters ($activeCount)' : 'Filters & Sort',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: activeCount > 0 ? Colors.white : AppTheme.textPrimary,
                ),
              ),
              backgroundColor:
                  activeCount > 0 ? AppTheme.primary : AppTheme.softTint,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide.none,
              ),
              onPressed: onOpenFilterSheet,
            ),
            if (hasSearchOrFilter) ...[
              const SizedBox(width: 8),
              TextButton.icon(
                onPressed: onResetAll,
                icon: const Icon(
                  Icons.refresh,
                  size: 16,
                  color: AppTheme.primary,
                ),
                label: const Text(
                  'Reset',
                  style: TextStyle(color: AppTheme.primary, fontSize: 12),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}