import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/trip_filter_state.dart';
import '../models/trip_item.dart';
import '../services/trip_service.dart';
import '../theme/app_theme.dart';
import '../widgets/trip_card.dart';
import '../widgets/trip_filter_bar.dart';
import '../widgets/trip_filter_sheet.dart';
import 'add_trip_screen.dart';
import 'detail_screen.dart';
import 'favorites_screen.dart';
import 'my_trips_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<String> categories = const [
    'all',
    'islamic',
    'beach',
    'nature',
    'city',
    'family',
    'friends',
  ];

  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();

  late final Stream<List<TripItem>> _tripsStream;
  String searchQuery = '';
  TripFilterState _filterState = const TripFilterState();

  @override
  void initState() {
    super.initState();
    _tripsStream = TripService.tripsStream();
    TripService.seedDefaultTripsIfEmpty();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  List<TripItem> _applyFiltersAndSort(List<TripItem> source) {
    final query = searchQuery.toLowerCase().trim();

    final filtered = source.where((t) {
      final matchesCategory =
          _filterState.category == 'all' ||
          t.category.toLowerCase() == _filterState.category;

      final matchesQuery =
          query.isEmpty ||
          t.title.toLowerCase().contains(query) ||
          t.location.toLowerCase().contains(query) ||
          t.category.toLowerCase().contains(query);

      final matchesPrice =
          _filterState.maxPrice == null || t.price <= _filterState.maxPrice!;

      final matchesRating =
          _filterState.minRating == null || t.rating >= _filterState.minRating!;

      final matchesDays =
          _filterState.maxDays == null || t.days <= _filterState.maxDays!;

      return matchesCategory &&
          matchesQuery &&
          matchesPrice &&
          matchesRating &&
          matchesDays;
    }).toList();

    switch (_filterState.sortBy) {
      case 'price_asc':
        filtered.sort((a, b) => a.price.compareTo(b.price));
        break;
      case 'price_desc':
        filtered.sort((a, b) => b.price.compareTo(a.price));
        break;
      case 'rating_desc':
        filtered.sort((a, b) => b.rating.compareTo(a.rating));
        break;
      case 'days_asc':
        filtered.sort((a, b) => a.days.compareTo(b.days));
        break;
      default:
        break;
    }

    return filtered;
  }

  Future<void> _openFilterSheet() async {
    _searchFocusNode.unfocus();
    final result = await showModalBottomSheet<TripFilterState>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) =>
          TripFilterSheet(categories: categories, initialFilter: _filterState),
    );

    if (result != null && mounted) {
      setState(() => _filterState = result);
    }
  }

  void _resetAll() {
    _searchController.clear();
    setState(() {
      searchQuery = '';
      _filterState = const TripFilterState();
    });
  }

  Future<void> _toggleFavoriteFirestore(
    TripItem trip,
    bool isCurrentlyFav,
  ) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('سجّل الدخول لحفظ الرحلات في المفضلة.'),
          backgroundColor: AppTheme.dangerColor,
        ),
      );
      return;
    }

    final favDoc = FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('favorites')
        .doc(trip.id);

    if (isCurrentlyFav) {
      await favDoc.delete();
    } else {
      await favDoc.set({
        'tripId': trip.id,
        'title': trip.title,
        'location': trip.location,
        'imageUrl': trip.imageUrl,
        'rating': trip.rating,
        'category': trip.category,
        'days': trip.days,
        'price': trip.price,
        'description': trip.description,
        'savedAt': FieldValue.serverTimestamp(),
      });
    }
  }

  Stream<Set<String>> _favoriteIdsStream() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return Stream.value(<String>{});
    }
    return FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('favorites')
        .snapshots()
        .map((snap) => snap.docs.map((d) => d.id).toSet());
  }

  @override
  Widget build(BuildContext context) {
    final hasSearchOrFilter =
        searchQuery.trim().isNotEmpty || _filterState.hasActiveFilters;

    return StreamBuilder<List<TripItem>>(
      stream: _tripsStream,
      builder: (context, tripsSnapshot) {
        final allTrips = tripsSnapshot.data ?? <TripItem>[];
        final filteredTrips = _applyFiltersAndSort(allTrips);

        return StreamBuilder<Set<String>>(
          stream: _favoriteIdsStream(),
          builder: (context, favSnapshot) {
            final favoriteIds = favSnapshot.data ?? <String>{};
            final favoriteTrips = allTrips
                .where((t) => favoriteIds.contains(t.id))
                .toList();

            return Scaffold(
              appBar: AppBar(
                title: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppTheme.softTint,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.flight_takeoff_rounded,
                        size: 22,
                        color: AppTheme.primary,
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Text(
                      'Trips',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                  ],
                ),
                backgroundColor: AppTheme.surface,
                elevation: 0,
                actions: [
                  IconButton(
                    icon: const Icon(
                      Icons.luggage_outlined,
                      color: AppTheme.primary,
                    ),
                    tooltip: 'My Trips',
                    onPressed: () async {
                      _searchFocusNode.unfocus();
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const MyTripsScreen(),
                        ),
                      );
                      if (mounted) _searchFocusNode.unfocus();
                    },
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.favorite_border,
                      color: AppTheme.primary,
                    ),
                    tooltip: 'Favorites',
                    onPressed: () async {
                      _searchFocusNode.unfocus();
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => FavoritesScreen(
                            favoriteTrips: favoriteTrips,
                            onRemoveFavorite: (tripId) {
                              final matching = allTrips.where(
                                (item) => item.id == tripId,
                              );
                              if (matching.isNotEmpty) {
                                _toggleFavoriteFirestore(matching.first, true);
                              }
                            },
                          ),
                        ),
                      );
                      if (mounted) _searchFocusNode.unfocus();
                    },
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.person_outline,
                      color: AppTheme.primary,
                    ),
                    tooltip: 'Profile',
                    onPressed: () async {
                      _searchFocusNode.unfocus();
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ProfileScreen(),
                        ),
                      );
                      if (mounted) _searchFocusNode.unfocus();
                    },
                  ),
                ],
              ),
              floatingActionButton: FloatingActionButton(
                backgroundColor: AppTheme.primary,
                foregroundColor: Colors.white,
                tooltip: 'Add Trip',
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const AddTripScreen()),
                  );
                },
                child: const Icon(Icons.add),
              ),
              body: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                child: Column(
                  children: [
                    TextField(
                      controller: _searchController,
                      focusNode: _searchFocusNode,
                      textInputAction: TextInputAction.search,
                      decoration: InputDecoration(
                        hintText: 'Search: family, friends, beach, city...',
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: searchQuery.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.close),
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() => searchQuery = '');
                                },
                              )
                            : null,
                        filled: true,
                        fillColor: Colors.grey[100],
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      onChanged: (val) {
                        setState(() => searchQuery = val);
                      },
                    ),
                    const SizedBox(height: 10),
                    TripFilterBar(
                      categories: categories,
                      filterState: _filterState,
                      hasSearchOrFilter: hasSearchOrFilter,
                      onCategoryChanged: (cat) => setState(
                        () =>
                            _filterState = _filterState.copyWith(category: cat),
                      ),
                      onOpenFilterSheet: _openFilterSheet,
                      onResetAll: _resetAll,
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child:
                          tripsSnapshot.connectionState ==
                                  ConnectionState.waiting &&
                              allTrips.isEmpty
                          ? const Center(child: CircularProgressIndicator())
                          : tripsSnapshot.hasError
                          ? const Center(
                              child: Text(
                                'تعذر تحميل الرحلات من قاعدة البيانات.',
                                style: TextStyle(color: AppTheme.textSecondary),
                              ),
                            )
                          : filteredTrips.isEmpty
                          ? const Center(
                              child: Text(
                                'لا توجد رحلات مطابقة للبحث أو الفلتر، أو أضف رحلة جديدة عبر زر +.',
                                textAlign: TextAlign.center,
                                style: TextStyle(color: AppTheme.textSecondary),
                              ),
                            )
                          : GridView.builder(
                              itemCount: filteredTrips.length,
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 2,
                                    mainAxisSpacing: 12,
                                    crossAxisSpacing: 12,
                                    childAspectRatio: 0.76,
                                  ),
                              itemBuilder: (context, index) {
                                final t = filteredTrips[index];
                                final isFav = favoriteIds.contains(t.id);
                                return TripCard(
                                  trip: t,
                                  isFavorite: isFav,
                                  onTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => DetailScreen(
                                        trip: t,
                                        isFavorite: isFav,
                                        onToggleFavorite: () =>
                                            _toggleFavoriteFirestore(t, isFav),
                                      ),
                                    ),
                                  ),
                                  onFavoriteToggle: () =>
                                      _toggleFavoriteFirestore(t, isFav),
                                );
                              },
                            ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
