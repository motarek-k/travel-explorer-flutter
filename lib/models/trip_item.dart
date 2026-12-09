class TripItem {
  final String id;
  final String title;
  final String location;
  final String imageUrl;
  final double rating;
  final String category;
  final int days;
  final double price;
  final String description;
  final List<String> highlights;
  final List<String> included;
  final String bestSeason;

  const TripItem({
    required this.id,
    required this.title,
    required this.location,
    required this.imageUrl,
    required this.rating,
    required this.category,
    required this.days,
    required this.price,
    required this.description,
    this.highlights = const [],
    this.included = const [],
    this.bestSeason = 'Year-round',
  });

  factory TripItem.fromMap(String id, Map<String, dynamic> data) {
    final rawRating = data['rating'];
    final rawPrice = data['price'];
    final rawDays = data['days'];

    List<String> parseStringList(dynamic value) {
      if (value is List) {
        return value.map((e) => e.toString()).where((e) => e.isNotEmpty).toList();
      }
      return const [];
    }

    return TripItem(
      id: id,
      title: (data['title'] ?? '').toString(),
      location: (data['location'] ?? '').toString(),
      imageUrl: (data['imageUrl'] ?? '').toString(),
      rating: rawRating is num
          ? rawRating.toDouble()
          : double.tryParse('$rawRating') ?? 4.5,
      category: (data['category'] ?? 'all').toString().toLowerCase(),
      days: rawDays is int ? rawDays : int.tryParse('$rawDays') ?? 3,
      price: rawPrice is num
          ? rawPrice.toDouble()
          : double.tryParse('$rawPrice') ?? 500,
      description: (data['description'] ?? '').toString(),
      highlights: parseStringList(data['highlights']),
      included: parseStringList(data['included']),
      bestSeason: (data['bestSeason'] ?? 'Year-round').toString(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'location': location,
      'imageUrl': imageUrl,
      'rating': rating,
      'category': category,
      'days': days,
      'price': price,
      'description': description,
      'highlights': highlights,
      'included': included,
      'bestSeason': bestSeason,
    };
  }
}