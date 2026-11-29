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

  const TripItem({
    required this.id,
    required this.title,
    required this.location,
    required this.imageUrl,
    required this.rating,
    required this.category,
    this.days = 4,
    this.price = 450.0,
    this.description =
        'Enjoy a curated travel experience with comfortable accommodation, local guidance, and flexible planning.',
  });
}