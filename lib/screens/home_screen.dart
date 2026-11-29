import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/trip_item.dart';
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
  final List<TripItem> trips = const [
    TripItem(
      id: 'trip_1',
      title: 'Beach Vacation',
      location: 'Cancún, Mexico',
      imageUrl:
          'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?w=800&q=80',
      rating: 4.8,
      category: 'beach',
      days: 5,
      price: 780,
      description:
          'Relax along turquoise Caribbean waters with coastal excursions, sunset boat rides, and beachfront comfort.',
    ),
    TripItem(
      id: 'trip_2',
      title: 'Weekend in Nature',
      location: 'Yosemite, USA',
      imageUrl:
          'https://images.unsplash.com/photo-1501785888041-af3ef285b470?w=800&q=80',
      rating: 4.7,
      category: 'nature',
      days: 3,
      price: 520,
      description:
          'Explore scenic valleys, pine trails, and waterfalls on a refreshing weekend nature getaway.',
    ),
    TripItem(
      id: 'trip_3',
      title: 'City Tour',
      location: 'Paris, France',
      imageUrl:
          'https://images.unsplash.com/photo-1502602898657-3e91760cbb34?w=800&q=80',
      rating: 4.6,
      category: 'city',
      days: 4,
      price: 890,
      description:
          'Discover iconic landmarks, historic boulevards, local cafes, and guided cultural walks in Paris.',
    ),
    TripItem(
      id: 'trip_4',
      title: 'Family Beach',
      location: 'Miami, USA',
      imageUrl:
          'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?w=800&q=80',
      rating: 4.5,
      category: 'family',
      days: 4,
      price: 690,
      description:
          'Family-friendly coastal stay with calm beaches, boardwalk dining, and easy day activities.',
    ),
    TripItem(
      id: 'trip_5',
      title: 'Mountain Escape',
      location: 'Swiss Alps',
      imageUrl:
          'https://images.unsplash.com/photo-1501785888041-af3ef285b470?w=800&q=80',
      rating: 4.9,
      category: 'friends',
      days: 6,
      price: 1150,
      description:
          'High-altitude alpine views, panoramic train routes, and outdoor adventure tailored for group trips.',
    ),
    TripItem(
      id: 'trip_6',
      title: 'City Exploration',
      location: 'Barcelona, Spain',
      imageUrl:
          'https://images.unsplash.com/photo-1502602898657-3e91760cbb34?w=800&q=80',
      rating: 4.4,
      category: 'city',
      days: 4,
      price: 740,
      description:
          'Wander vibrant neighborhoods, Mediterranean waterfronts, and architectural highlights in Barcelona.',
    ),
  ];

  final List<String> categories = const [
    'all',
    'beach',
    'nature',
    'city',
    'family',
    'friends',
  ];

  String searchQuery = '';
  String selectedCategory = 'all';

  Future<void> _toggleFavoriteFirestore(
    TripItem trip,
    bool isCurrentlyFav,
  ) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('سجّل الدخول لحفظ الرحلات في المفضلة.'),
          backgroundColor: Colors.redAccent,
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
    final filteredTrips = trips.where((t) {
      final query = searchQuery.toLowerCase().trim();
      final matchesCategory =
          selectedCategory == 'all' ||
          t.category.toLowerCase() == selectedCategory;
      final matchesQuery =
          query.isEmpty ||
          t.title.toLowerCase().contains(query) ||
          t.location.toLowerCase().contains(query) ||
          t.category.toLowerCase().contains(query);
      return matchesCategory && matchesQuery;
    }).toList();

    return StreamBuilder<Set<String>>(
      stream: _favoriteIdsStream(),
      builder: (context, favSnapshot) {
        final favoriteIds = favSnapshot.data ?? <String>{};
        final favoriteTrips = trips
            .where((t) => favoriteIds.contains(t.id))
            .toList();

        return Scaffold(
          appBar: AppBar(
            title: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFEAF0),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.card_travel,
                    color: Color(0xFFFF4D94),
                  ),
                ),
                const SizedBox(width: 10),
                Text('Trips', style: TextStyle(color: Colors.grey[900])),
              ],
            ),
            backgroundColor: Colors.white,
            elevation: 0,
            actions: [
              IconButton(
                icon: const Icon(
                  Icons.luggage_outlined,
                  color: Color(0xFFFF4D94),
                ),
                tooltip: 'My Trips',
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const MyTripsScreen()),
                  );
                },
              ),
              IconButton(
                icon: const Icon(
                  Icons.favorite_border,
                  color: Color(0xFFFF4D94),
                ),
                tooltip: 'Favorites',
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => FavoritesScreen(
                        favoriteTrips: favoriteTrips,
                        onRemoveFavorite: (tripId) {
                          final trip = trips.firstWhere(
                            (item) => item.id == tripId,
                          );
                          _toggleFavoriteFirestore(trip, true);
                        },
                      ),
                    ),
                  );
                },
              ),
              IconButton(
                icon: const Icon(
                  Icons.person_outline,
                  color: Color(0xFFFF4D94),
                ),
                tooltip: 'Profile',
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ProfileScreen()),
                  );
                },
              ),
            ],
          ),
          body: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Column(
              children: [
                TextField(
                  decoration: InputDecoration(
                    hintText: 'Search: family, friends, beach, city...',
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    fillColor: Colors.grey[100],
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  onChanged: (val) {
                    setState(() {
                      searchQuery = val;
                    });
                  },
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 38,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: categories.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final cat = categories[index];
                      final isSelected = selectedCategory == cat;
                      final label = cat[0].toUpperCase() + cat.substring(1);
                      return ChoiceChip(
                        label: Text(label),
                        selected: isSelected,
                        selectedColor: const Color(0xFFFF7BB5),
                        backgroundColor: const Color(0xFFFFEAF0),
                        labelStyle: TextStyle(
                          color: isSelected ? Colors.white : Colors.grey[800],
                          fontWeight: FontWeight.w600,
                        ),
                        onSelected: (_) {
                          setState(() {
                            selectedCategory = cat;
                          });
                        },
                      );
                    },
                  ),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: filteredTrips.isEmpty
                      ? Center(
                          child: Text(
                            'لا توجد رحلات مطابقة للبحث أو التصنيف.',
                            style: TextStyle(color: Colors.grey[600]),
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
                            return GestureDetector(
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
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(14),
                                  boxShadow: const [
                                    BoxShadow(
                                      color: Colors.black12,
                                      blurRadius: 8,
                                      offset: Offset(0, 6),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Stack(
                                      children: [
                                        ClipRRect(
                                          borderRadius:
                                              const BorderRadius.vertical(
                                                top: Radius.circular(14),
                                              ),
                                          child: AspectRatio(
                                            aspectRatio: 16 / 11,
                                            child: CachedNetworkImage(
                                              imageUrl: t.imageUrl,
                                              fit: BoxFit.cover,
                                              placeholder: (context, url) =>
                                                  const Center(
                                                    child:
                                                        CircularProgressIndicator(),
                                                  ),
                                              errorWidget:
                                                  (
                                                    context,
                                                    url,
                                                    error,
                                                  ) => Container(
                                                    color: const Color(
                                                      0xFFFFEAF0,
                                                    ),
                                                    child: const Icon(
                                                      Icons.image_not_supported,
                                                      color: Color(0xFFFF4D94),
                                                    ),
                                                  ),
                                            ),
                                          ),
                                        ),
                                        Positioned(
                                          top: 8,
                                          right: 8,
                                          child: InkWell(
                                            onTap: () =>
                                                _toggleFavoriteFirestore(
                                                  t,
                                                  isFav,
                                                ),
                                            child: CircleAvatar(
                                              radius: 16,
                                              backgroundColor: Colors.white,
                                              child: Icon(
                                                isFav
                                                    ? Icons.favorite
                                                    : Icons.favorite_border,
                                                size: 18,
                                                color: const Color(0xFFFF4D94),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 8,
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            t.title,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            t.location,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: Colors.grey[600],
                                            ),
                                          ),
                                          const SizedBox(height: 6),
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text(
                                                '\$${t.price.toStringAsFixed(0)}',
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  color: Color(0xFFFF4D94),
                                                ),
                                              ),
                                              Row(
                                                children: [
                                                  const Icon(
                                                    Icons.star,
                                                    size: 14,
                                                    color: Colors.amber,
                                                  ),
                                                  const SizedBox(width: 2),
                                                  Text(
                                                    t.rating.toString(),
                                                    style: const TextStyle(
                                                      fontSize: 12,
                                                      fontWeight:
                                                          FontWeight.w500,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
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
  }
}
