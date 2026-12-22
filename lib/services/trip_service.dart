import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/trip_item.dart';

class TripService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static final CollectionReference _tripsRef = _firestore.collection('trips');

  static Stream<List<TripItem>> tripsStream() {
    return _tripsRef.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        final rawData = doc.data();

        final data = rawData is Map<String, dynamic>
            ? rawData
            : <String, dynamic>{};

        return TripItem.fromMap(doc.id, data);
      }).toList();
    });
  }

  static Future<void> addTrip({
    required String title,
    required String location,
    required String imageUrl,
    required double rating,
    required String category,
    required int days,
    required double price,
    required String description,
    List<String> highlights = const [
      'Guided local exploration',
      'Scenic photo stops',
      'Flexible free time',
    ],
    List<String> included = const [
      'Accommodation',
      'Daily breakfast',
      'Local transfers',
    ],
    String bestSeason = 'Spring & Autumn',
  }) async {
    await _tripsRef.add({
      'title': title.trim(),
      'location': location.trim(),
      'imageUrl': imageUrl.trim(),
      'rating': rating,
      'category': category.trim().toLowerCase(),
      'days': days,
      'price': price,
      'description': description.trim(),
      'highlights': highlights,
      'included': included,
      'bestSeason': bestSeason.trim(),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  static Future<void> seedDefaultTripsIfEmpty() async {
    const defaultTrips = [
      TripItem(
        id: 'trip_1',
        title: 'Beach Vacation',
        location: 'Cancún, Mexico',
        imageUrl:
            'https://images.unsplash.com/photo-1519046904884-53103b34b206?w=800&q=80',
        rating: 4.8,
        category: 'beach',
        days: 5,
        price: 780,
        bestSeason: 'Dec – Apr',
        description:
            'Relax along turquoise Caribbean waters with coastal excursions, sunset boat rides, and beachfront comfort.',
        highlights: [
          'Catamaran snorkeling tour',
          'Private beach lounge access',
          'Sunset coastal cruise',
        ],
        included: ['Beachfront resort', 'Daily breakfast', 'Airport pickup'],
      ),

      TripItem(
        id: 'trip_2',
        title: 'Weekend in Nature',
        location: 'Yosemite, USA',
        imageUrl:
            'https://images.unsplash.com/photo-1426604966848-d7adac402bff?w=800&q=80',
        rating: 4.7,
        category: 'nature',
        days: 3,
        price: 520,
        bestSeason: 'May – Oct',
        description:
            'Explore scenic valleys, pine trails, and waterfalls on a refreshing weekend nature getaway.',
        highlights: [
          'Valley overlook hike',
          'Waterfall trail walk',
          'Stargazing evening session',
        ],
        included: ['Eco lodge stay', 'Trail map & guide', 'Morning coffee'],
      ),

      TripItem(
        id: 'trip_3',
        title: 'City Tour',
        location: 'Paris, France',
        imageUrl:
            'https://images.unsplash.com/photo-1511739001486-6bfe10ce785f?w=800&q=80',
        rating: 4.6,
        category: 'city',
        days: 4,
        price: 890,
        bestSeason: 'Apr – Jun, Sep – Oct',
        description:
            'Discover iconic landmarks, historic boulevards, local cafes, and guided cultural walks in Paris.',
        highlights: [
          'Seine river evening walk',
          'Historic museum pass',
          'Montmartre cafe tasting',
        ],
        included: ['Boutique city hotel', 'Metro pass', 'Guided walking tour'],
      ),

      TripItem(
        id: 'trip_4',
        title: 'Family Beach',
        location: 'Miami, USA',
        imageUrl:
            'https://images.unsplash.com/photo-1473116763249-2faaef81ccda?w=800&q=80',
        rating: 4.5,
        category: 'family',
        days: 4,
        price: 690,
        bestSeason: 'Nov – May',
        description:
            'Family-friendly coastal stay with calm beaches, boardwalk dining, and easy day activities.',
        highlights: [
          'Shallow family beach zone',
          'Boardwalk ice cream & stroll',
          'Marine discovery center visit',
        ],
        included: ['Family suite', 'Daily breakfast', 'Beach gear rental'],
      ),

      TripItem(
        id: 'trip_5',
        title: 'Mountain Escape',
        location: 'Swiss Alps',
        imageUrl:
            'https://images.unsplash.com/photo-1464822759023-fed622ff2c3b?w=800&q=80',
        rating: 4.9,
        category: 'friends',
        days: 6,
        price: 1150,
        bestSeason: 'Jun – Sep',
        description:
            'High-altitude alpine views, panoramic train routes, and outdoor adventure tailored for group trips.',
        highlights: [
          'Scenic alpine rail journey',
          'Ridge viewpoint trek',
          'Alpine lake picnic',
        ],
        included: [
          'Mountain chalet',
          'Breakfast & dinner',
          'Regional rail card',
        ],
      ),

      TripItem(
        id: 'trip_6',
        title: 'City Exploration',
        location: 'Barcelona, Spain',
        imageUrl:
            'https://images.unsplash.com/photo-1583422409516-2895a77efded?w=800&q=80',
        rating: 4.4,
        category: 'city',
        days: 4,
        price: 740,
        bestSeason: 'May – Jun, Sep – Oct',
        description:
            'Wander vibrant neighborhoods, Mediterranean waterfronts, and architectural highlights in Barcelona.',
        highlights: [
          'Gothic Quarter alley walk',
          'Barceloneta sunset promenade',
          'Tapas evening tasting',
        ],
        included: ['Central hotel', 'Daily breakfast', 'City tour guide'],
      ),

      TripItem(
        id: 'trip_7',
        title: 'Tropical Coast Escape',
        location: 'Phuket, Thailand',
        imageUrl:
            'https://images.unsplash.com/photo-1552465011-b4e21bf6e79a?w=800&q=80',
        rating: 4.7,
        category: 'beach',
        days: 6,
        price: 820,
        bestSeason: 'Nov – Mar',
        description:
            'Sunny beaches, island boat trips, and relaxing coastal evenings for a refreshing tropical break.',
        highlights: [
          'Longtail island hopping',
          'Clear lagoon swimming',
          'Night market street food',
        ],
        included: ['Resort stay', 'Daily breakfast', 'Island boat day trip'],
      ),

      TripItem(
        id: 'trip_8',
        title: 'Green Valley Retreat',
        location: 'Banff, Canada',
        imageUrl:
            'https://images.unsplash.com/photo-1439066615861-d1af74d74000?w=800&q=80',
        rating: 4.8,
        category: 'nature',
        days: 5,
        price: 940,
        bestSeason: 'Jun – Sep',
        description:
            'Crystal lakes, scenic mountain drives, and peaceful outdoor trails surrounded by nature.',
        highlights: [
          'Turquoise glacial lake view',
          'Icefields parkway drive',
          'Forest wildlife spotting',
        ],
        included: ['Cabin stay', 'Daily breakfast', 'Park shuttle pass'],
      ),

      TripItem(
        id: 'trip_9',
        title: 'Family Culture & Park',
        location: 'Rome, Italy',
        imageUrl:
            'https://images.unsplash.com/photo-1552832230-c0197dd311b5?w=800&q=80',
        rating: 4.6,
        category: 'family',
        days: 4,
        price: 760,
        bestSeason: 'Apr – Jun, Sep – Oct',
        description:
            'Easy-paced family city itinerary combining historic piazzas, gelato stops, and guided walks.',
        highlights: [
          'Villa Borghese gardens',
          'Piazza & fountain route',
          'Artisan gelato workshop',
        ],
        included: ['Family room', 'Daily breakfast', 'Skip-the-line entry'],
      ),

      TripItem(
        id: 'trip_10',
        title: 'Friends Road & Ridge',
        location: 'Dolomites, Italy',
        imageUrl:
            'https://images.unsplash.com/photo-1506744038136-46273834b3fb?w=800&q=80',
        rating: 4.9,
        category: 'friends',
        days: 5,
        price: 980,
        bestSeason: 'Jun – Sep',
        description:
            'Scenic mountain passes, group hiking trails, and unforgettable views made for traveling with friends.',
        highlights: [
          'Mountain pass road loop',
          'Sunrise ridge photo stop',
          'Group dinner in mountain hut',
        ],
        included: ['Alpine lodge', 'Daily breakfast', 'Guided group hike'],
      ),

      TripItem(
        id: 'trip_11',
        title: 'Red Sea Coral Bay',
        location: 'Sharm El Sheikh, Egypt',
        imageUrl:
            'https://images.unsplash.com/photo-1544551763-46a013bb70d5?w=800&q=80',
        rating: 4.8,
        category: 'beach',
        days: 4,
        price: 460,
        bestSeason: 'Oct – May',
        description:
            'Warm clear waters, vibrant coral reefs, and relaxing beach resorts along the Red Sea coast.',
        highlights: [
          'Coral reef snorkeling boat',
          'Glass-bottom sea viewing',
          'Beachfront relaxation day',
        ],
        included: ['Beach hotel', 'Half-board meals', 'Airport transfers'],
      ),

      TripItem(
        id: 'trip_12',
        title: 'Nordic Fjords & Trails',
        location: 'Bergen, Norway',
        imageUrl:
            'https://images.unsplash.com/photo-1513519245088-0e12902e5a38?w=800&q=80',
        rating: 4.9,
        category: 'nature',
        days: 6,
        price: 1220,
        bestSeason: 'May – Aug',
        description:
            'Dramatic fjords, lush coastal hills, and scenic ferry crossings in western Norway.',
        highlights: [
          'Fjord cruise through steep cliffs',
          'Funicular summit panorama',
          'Harbor seafood market walk',
        ],
        included: ['Harbor hotel', 'Daily breakfast', 'Fjord ferry ticket'],
      ),

      TripItem(
        id: 'trip_13',
        title: 'Bosphorus City Break',
        location: 'Istanbul, Turkey',
        imageUrl:
            'https://images.unsplash.com/photo-1524231757912-21f4fe3a7200?w=800&q=80',
        rating: 4.7,
        category: 'city',
        days: 4,
        price: 590,
        bestSeason: 'Apr – Jun, Sep – Nov',
        description:
            'A lively blend of historic bazaars, Bosphorus ferry rides, and rooftop dining across two continents.',
        highlights: [
          'Bosphorus strait boat tour',
          'Grand Bazaar spice & craft walk',
          'Sunset rooftop terrace view',
        ],
        included: ['Central hotel', 'Daily breakfast', 'Bosphorus cruise'],
      ),

      TripItem(
        id: 'trip_14',
        title: 'Family Safari & Dunes',
        location: 'Dubai, UAE',
        imageUrl:
            'https://images.unsplash.com/photo-1512453979798-5ea266f8880c?w=800&q=80',
        rating: 4.7,
        category: 'family',
        days: 5,
        price: 860,
        bestSeason: 'Nov – Mar',
        description:
            'Safe, action-packed family itinerary combining desert camps, waterfront promenades, and attractions.',
        highlights: [
          'Family desert camp evening',
          'Marina & waterfront walk',
          'Indoor aquarium & theme park',
        ],
        included: ['Family hotel', 'Daily breakfast', 'Desert safari transfer'],
      ),

      TripItem(
        id: 'trip_15',
        title: 'Friends Surf & Coast',
        location: 'Lisbon & Cascais, Portugal',
        imageUrl:
            'https://images.unsplash.com/photo-1502680390469-be75c86b636f?w=800&q=80',
        rating: 4.8,
        category: 'friends',
        days: 5,
        price: 790,
        bestSeason: 'May – Oct',
        description:
            'Atlantic coastal breezes, beginner surf sessions, and energetic evenings with friends.',
        highlights: [
          'Group surf lesson on Atlantic beach',
          'Coastal train trip to Cascais',
          'Miradouro sunset viewpoints',
        ],
        included: ['Boutique stay', 'Daily breakfast', 'Surf board & lesson'],
      ),

      TripItem(
        id: 'trip_16',
        title: 'Autumn Forest & Lakes',
        location: 'Kyoto, Japan',
        imageUrl:
            'https://images.unsplash.com/photo-1493976040374-85c8e12f0c0e?w=800&q=80',
        rating: 4.9,
        category: 'nature',
        days: 6,
        price: 1190,
        bestSeason: 'Oct – Nov',
        description:
            'Peaceful bamboo groves, maple-lined paths, and quiet traditional gardens.',
        highlights: [
          'Bamboo grove morning walk',
          'Garden & temple trail',
          'Traditional tea house stop',
        ],
        included: [
          'Ryokan/hotel stay',
          'Daily breakfast',
          'Local transit card',
        ],
      ),

      TripItem(
        id: 'trip_17',
        title: 'Old Town & Canals',
        location: 'Amsterdam, Netherlands',
        imageUrl:
            'https://images.unsplash.com/photo-1534351590666-13e3e96b5017?w=800&q=80',
        rating: 4.5,
        category: 'city',
        days: 3,
        price: 670,
        bestSeason: 'Apr – Sep',
        description:
            'Canal boat rides, bike-friendly streets, and classic museum quarters in a compact city break.',
        highlights: [
          'Historic canal boat cruise',
          'Museumplein cultural walk',
          'Jordaan neighborhood stroll',
        ],
        included: ['City hotel', 'Daily breakfast', 'Canal cruise pass'],
      ),

      TripItem(
        id: 'trip_18',
        title: 'Friends Canyon & Camping',
        location: 'Wadi Rum, Jordan',
        imageUrl:
            'https://images.unsplash.com/photo-1509316785289-025f5b846b35?w=800&q=80',
        rating: 4.8,
        category: 'friends',
        days: 3,
        price: 490,
        bestSeason: 'Oct – Apr',
        description:
            'Red desert canyons, 4x4 desert adventures, and starlit camp nights with friends.',
        highlights: [
          '4x4 canyon & sand dune tour',
          'Sunset rock bridge hike',
          'Desert camp bonfire night',
        ],
        included: ['Desert camp tent', 'Dinner & breakfast', '4x4 desert tour'],
      ),

      // Islamic Trips
      TripItem(
        id: 'trip_19',
        title: 'Hajj Premium Package',
        location: 'Makkah, Saudi Arabia',
        imageUrl:
            'https://images.unsplash.com/photo-1564769625905-50e93615e769?w=800&q=80',
        rating: 4.9,
        category: 'islamic',
        days: 14,
        price: 4200,
        bestSeason: 'Dhul Hijjah',
        description:
            'A premium Hajj experience with comfortable accommodation, guided religious services, and organized transportation.',
        highlights: [
          'Guided Hajj rituals',
          'Accommodation near the Holy Mosque',
          'Organized transportation between holy sites',
        ],
        included: [
          'Premium hotel accommodation',
          'Daily meals',
          'Transportation',
          'Religious guidance',
        ],
      ),

      TripItem(
        id: 'trip_20',
        title: 'Umrah Economy Package',
        location: 'Makkah, Saudi Arabia',
        imageUrl:
            'https://images.unsplash.com/photo-1591604129939-f1efa4d9f7fa?w=800&q=80',
        rating: 4.7,
        category: 'islamic',
        days: 7,
        price: 1850,
        bestSeason: 'Year Round',
        description:
            'An affordable Umrah journey designed for pilgrims looking for a comfortable and meaningful spiritual experience.',
        highlights: [
          'Umrah ritual guidance',
          'Visit to the Holy Mosque',
          'Group religious activities',
        ],
        included: [
          'Hotel accommodation',
          'Daily breakfast',
          'Airport transfers',
        ],
      ),

      TripItem(
        id: 'trip_21',
        title: 'Umrah VIP Experience',
        location: 'Makkah & Madinah, Saudi Arabia',
        imageUrl:
            'https://images.unsplash.com/photo-1565552645632-d725f8bfc19a?w=800&q=80',
        rating: 5.0,
        category: 'islamic',
        days: 12,
        price: 3500,
        bestSeason: 'Year Round',
        description:
            'Enjoy a luxury Umrah experience with premium hotels, private transportation, and visits to the holy cities of Makkah and Madinah.',
        highlights: [
          'VIP Umrah services',
          'Visit to Al-Masjid an-Nabawi',
          'Private transportation',
        ],
        included: [
          'Five-star hotels',
          'Full-board meals',
          'Private transfers',
          'Professional guidance',
        ],
      ),

      TripItem(
        id: 'trip_22',
        title: 'Ramadan Umrah Journey',
        location: 'Makkah, Saudi Arabia',
        imageUrl:
            'https://images.unsplash.com/photo-1542816417-0983c9c9ad53?w=800&q=80',
        rating: 4.9,
        category: 'islamic',
        days: 10,
        price: 2900,
        bestSeason: 'Ramadan',
        description:
            'A spiritual Umrah journey during Ramadan, offering a meaningful experience with prayers, reflection, and visits to the Holy Mosque.',
        highlights: [
          'Perform Umrah during Ramadan',
          'Experience Taraweeh prayers',
          'Visit the Holy Mosque',
        ],
        included: [
          'Hotel accommodation',
          'Suhoor and Iftar meals',
          'Transportation',
          'Umrah guidance',
        ],
      ),

      TripItem(
        id: 'trip_23',
        title: 'Family Umrah Package',
        location: 'Makkah & Madinah, Saudi Arabia',
        imageUrl:
            'https://images.unsplash.com/photo-1564769625905-50e93615e769?w=800&q=80',
        rating: 4.9,
        category: 'islamic',
        days: 12,
        price: 4800,
        bestSeason: 'Year Round',
        description:
            'A family-friendly Umrah journey with comfortable accommodation, organized transportation, and guided visits to the holy cities.',
        highlights: [
          'Family-friendly Umrah program',
          'Visit Makkah and Madinah',
          'Organized family activities',
        ],
        included: [
          'Family hotel rooms',
          'Daily meals',
          'Transportation',
          'Religious guidance',
        ],
      ),
    ];

    const batchLimit = 500;

    for (var i = 0; i < defaultTrips.length; i += batchLimit) {
      final end = (i + batchLimit < defaultTrips.length)
          ? i + batchLimit
          : defaultTrips.length;

      final tripsChunk = defaultTrips.sublist(i, end);
      final batch = _firestore.batch();

      for (final trip in tripsChunk) {
        final docRef = _tripsRef.doc(trip.id);
        final existingDoc = await docRef.get();

        if (!existingDoc.exists) {
          batch.set(docRef, {
            ...trip.toMap(),
            'createdAt': FieldValue.serverTimestamp(),
          });
        }
      }

      await batch.commit();
    }
  }
}
