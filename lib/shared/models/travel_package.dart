enum PackageCurrency { usd, hnl }

class TravelPackage {
  const TravelPackage({
    required this.id,
    required this.title,
    required this.category,
    required this.destination,
    required this.imageUrl,
    required this.price,
    this.currency = PackageCurrency.usd,
    this.durationDays,
    this.dateLabel,
    this.rating,
    this.description,
    this.highlights = const [],
    this.note,
  });

  final String id;
  final String title;
  final String category;
  final String destination;
  final String imageUrl;
  final double price;
  final PackageCurrency currency;
  final int? durationDays;
  final String? dateLabel;
  final double? rating;
  final String? description;
  final List<String> highlights;
  final String? note;

  String get priceLabel {
    final formatted = price
        .round()
        .toString()
        .replaceAllMapped(
          RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
          (match) => '${match[1]},',
        );
    return switch (currency) {
      PackageCurrency.usd => '\$$formatted',
      PackageCurrency.hnl => 'L $formatted',
    };
  }

  /// Solo si la pieza trae salida o duración. Si no, no se muestra nada.
  String? get scheduleLabel {
    final dates = dateLabel;
    if (dates != null && dates.isNotEmpty) return dates;
    final days = durationDays;
    if (days != null) return '$days ${days == 1 ? 'día' : 'días'}';
    return null;
  }
}
