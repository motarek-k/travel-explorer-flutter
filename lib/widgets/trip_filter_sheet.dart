import 'package:flutter/material.dart';
import '../models/trip_filter_state.dart';
import '../theme/app_theme.dart';

class TripFilterSheet extends StatefulWidget {
  final List<String> categories;
  final TripFilterState initialFilter;

  const TripFilterSheet({
    super.key,
    required this.categories,
    required this.initialFilter,
  });

  @override
  State<TripFilterSheet> createState() => _TripFilterSheetState();
}

class _TripFilterSheetState extends State<TripFilterSheet> {
  late TripFilterState _draft;

  final List _sortOptions = const [
    {'value': 'default', 'label': 'Default'},
    {'value': 'price_asc', 'label': 'Price: Low to High'},
    {'value': 'price_desc', 'label': 'Price: High to Low'},
    {'value': 'rating_desc', 'label': 'Highest Rated'},
    {'value': 'days_asc', 'label': 'Shortest Stay'},
  ];

  final List<double?> _priceOptions = const [null, 500, 750, 1000];
  final List<double?> _ratingOptions = const [null, 4.0, 4.5, 4.8];
  final List<int?> _daysOptions = const [null, 3, 5, 7];

  @override
  void initState() {
    super.initState();
    _draft = widget.initialFilter;
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 14, bottom: 8),
      child: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 14,
          color: AppTheme.textPrimary,
        ),
      ),
    );
  }

  Widget _chip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      selectedColor: AppTheme.primary,
      backgroundColor: AppTheme.softTint,
      labelStyle: TextStyle(
        color: selected ? Colors.white : AppTheme.textPrimary,
        fontWeight: FontWeight.w600,
        fontSize: 12,
      ),
      onSelected: (_) => onTap(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 20),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 14),
                  decoration: BoxDecoration(
                    color: AppTheme.textSecondary.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Filter & Sort Trips',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      setState(() => _draft = const TripFilterState());
                    },
                    child: const Text(
                      'Clear All',
                      style: TextStyle(color: AppTheme.primary),
                    ),
                  ),
                ],
              ),
              _sectionTitle('Sort By'),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _sortOptions.map((opt) {
                  final val = opt['value']!;
                  return _chip(
                    label: opt['label']!,
                    selected: _draft.sortBy == val,
                    onTap: () =>
                        setState(() => _draft = _draft.copyWith(sortBy: val)),
                  );
                }).toList(),
              ),
              _sectionTitle('Category'),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: widget.categories.map((cat) {
                  final label = cat[0].toUpperCase() + cat.substring(1);
                  return _chip(
                    label: label,
                    selected: _draft.category == cat,
                    onTap: () =>
                        setState(() => _draft = _draft.copyWith(category: cat)),
                  );
                }).toList(),
              ),
              _sectionTitle('Max Price'),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _priceOptions.map((price) {
                  final label =
                      price == null ? 'Any Price' : 'Up to \$${price.toInt()}';
                  return _chip(
                    label: label,
                    selected: _draft.maxPrice == price,
                    onTap: () => setState(() {
                      _draft = price == null
                          ? _draft.copyWith(clearMaxPrice: true)
                          : _draft.copyWith(maxPrice: price);
                    }),
                  );
                }).toList(),
              ),
              _sectionTitle('Minimum Rating'),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _ratingOptions.map((rate) {
                  final label = rate == null ? 'Any Rating' : '$rate ★ & up';
                  return _chip(
                    label: label,
                    selected: _draft.minRating == rate,
                    onTap: () => setState(() {
                      _draft = rate == null
                          ? _draft.copyWith(clearMinRating: true)
                          : _draft.copyWith(minRating: rate);
                    }),
                  );
                }).toList(),
              ),
              _sectionTitle('Duration'),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _daysOptions.map((days) {
                  final label = days == null ? 'Any Days' : 'Up to $days days';
                  return _chip(
                    label: label,
                    selected: _draft.maxDays == days,
                    onTap: () => setState(() {
                      _draft = days == null
                          ? _draft.copyWith(clearMaxDays: true)
                          : _draft.copyWith(maxDays: days);
                    }),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () => Navigator.pop(context, _draft),
                  child: const Text(
                    'Apply Filters',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}