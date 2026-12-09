import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/trip_item.dart';
import '../theme/app_theme.dart';
import 'detail_screen.dart';

class FavoritesScreen extends StatefulWidget {
  final List<TripItem> favoriteTrips;
  final ValueChanged<String> onRemoveFavorite;

  const FavoritesScreen({
    super.key,
    required this.favoriteTrips,
    required this.onRemoveFavorite,
  });

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  late List<TripItem> _trips;

  @override
  void initState() {
    super.initState();
    _trips = List<TripItem>.from(widget.favoriteTrips);
  }

  @override
  void didUpdateWidget(covariant FavoritesScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.favoriteTrips != widget.favoriteTrips) {
      _trips = List<TripItem>.from(widget.favoriteTrips);
    }
  }

  void _removeTrip(String tripId) {
    final index = _trips.indexWhere((item) => item.id == tripId);
    if (index == -1) {
      widget.onRemoveFavorite(tripId);
      return;
    }

    setState(() {
      _trips.removeAt(index);
    });
    widget.onRemoveFavorite(tripId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Favorites',
          style: TextStyle(color: AppTheme.textPrimary),
        ),
        backgroundColor: AppTheme.surface,
        foregroundColor: AppTheme.textPrimary,
        elevation: 0,
      ),
      body: _trips.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: AppTheme.softTint,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Icon(
                      Icons.favorite_border,
                      size: 40,
                      color: AppTheme.favoriteColor,
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'لا توجد رحلات في المفضلة بعد.',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(14),
              itemCount: _trips.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final trip = _trips[index];
                return GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => DetailScreen(
                          trip: trip,
                          isFavorite: true,
                          onToggleFavorite: () => _removeTrip(trip.id),
                        ),
                      ),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppTheme.surface,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.08),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: SizedBox(
                            width: 78,
                            height: 64,
                            child: CachedNetworkImage(
                              imageUrl: trip.imageUrl,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                trip.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 15,
                                  color: AppTheme.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                trip.location,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppTheme.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '\$${trip.price.toStringAsFixed(0)} • ${trip.days} Days',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: 'Remove from Favorites',
                          icon: const Icon(
                            Icons.favorite,
                            color: AppTheme.favoriteColor,
                          ),
                          onPressed: () => _removeTrip(trip.id),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}