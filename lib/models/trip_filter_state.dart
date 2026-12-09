class TripFilterState {
  final String category;
  final double? maxPrice;
  final double? minRating;
  final int? maxDays;
  final String sortBy; // 'default', 'price_asc', 'price_desc', 'rating_desc', 'days_asc'

  const TripFilterState({
    this.category = 'all',
    this.maxPrice,
    this.minRating,
    this.maxDays,
    this.sortBy = 'default',
  });

  bool get hasActiveFilters =>
      category != 'all' ||
      maxPrice != null ||
      minRating != null ||
      maxDays != null ||
      sortBy != 'default';

  int get activeCount {
    var count = 0;
    if (category != 'all') count++;
    if (maxPrice != null) count++;
    if (minRating != null) count++;
    if (maxDays != null) count++;
    if (sortBy != 'default') count++;
    return count;
  }

  TripFilterState copyWith({
    String? category,
    double? maxPrice,
    bool clearMaxPrice = false,
    double? minRating,
    bool clearMinRating = false,
    int? maxDays,
    bool clearMaxDays = false,
    String? sortBy,
  }) {
    return TripFilterState(
      category: category ?? this.category,
      maxPrice: clearMaxPrice ? null : (maxPrice ?? this.maxPrice),
      minRating: clearMinRating ? null : (minRating ?? this.minRating),
      maxDays: clearMaxDays ? null : (maxDays ?? this.maxDays),
      sortBy: sortBy ?? this.sortBy,
    );
  }
}