class TravelPackage {
  const TravelPackage({
    required this.id,
    required this.title,
    required this.category,
    required this.destination,
    required this.imageUrl,
    required this.price,
    required this.durationDays,
    required this.rating,
    this.description,
    this.highlights = const [],
  });

  final String id;
  final String title;
  final String category;
  final String destination;
  final String imageUrl;
  final double price;
  final int durationDays;
  final double rating;
  final String? description;
  final List<String> highlights;
}
