class Hotel {
  const Hotel({
    required this.id,
    required this.name,
    required this.address,
    required this.city,
    required this.checkIn,
    required this.checkOut,
    required this.roomType,
    required this.confirmationCode,
    this.imageUrl,
    this.rating,
  });

  final String id;
  final String name;
  final String address;
  final String city;
  final DateTime checkIn;
  final DateTime checkOut;
  final String roomType;
  final String confirmationCode;
  final String? imageUrl;
  final double? rating;
}
