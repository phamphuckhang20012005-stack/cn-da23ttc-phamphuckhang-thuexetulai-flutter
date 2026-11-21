class VehicleModel {
  final String id;
  final String name;
  final String brand;
  final int seats; // 4 | 7
  final String transmission; // 'Số tự động' | 'Số sàn'
  final String fuelType; // 'Xăng' | 'Dầu' | 'Điện'
  final int pricePerDay;
  final String address;
  final double lat;
  final double lng;
  final List<String> imageUrls;
  final String status; // 'available' | 'maintenance'
  final String description;
  final double ratingAvg;
  final int reviewCount;

  VehicleModel({
    required this.id,
    required this.name,
    required this.brand,
    required this.seats,
    required this.transmission,
    required this.fuelType,
    required this.pricePerDay,
    required this.address,
    required this.lat,
    required this.lng,
    required this.imageUrls,
    this.status = 'available',
    this.description = '',
    this.ratingAvg = 5.0,
    this.reviewCount = 0,
  });

  factory VehicleModel.fromMap(Map<String, dynamic> map, String docId) {
    return VehicleModel(
      id: docId,
      name: map['name'] ?? '',
      brand: map['brand'] ?? '',
      seats: (map['seats'] ?? 4).toInt(),
      transmission: map['transmission'] ?? 'Số tự động',
      fuelType: map['fuelType'] ?? 'Xăng',
      pricePerDay: (map['pricePerDay'] ?? 0).toInt(),
      address: map['address'] ?? '',
      lat: (map['lat'] ?? 16.0544).toDouble(),
      lng: (map['lng'] ?? 108.2022).toDouble(),
      imageUrls: List<String>.from(map['imageUrls'] ?? []),
      status: map['status'] ?? 'available',
      description: map['description'] ?? '',
      ratingAvg: (map['ratingAvg'] ?? 5.0).toDouble(),
      reviewCount: (map['reviewCount'] ?? 0).toInt(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'brand': brand,
      'seats': seats,
      'transmission': transmission,
      'fuelType': fuelType,
      'pricePerDay': pricePerDay,
      'address': address,
      'lat': lat,
      'lng': lng,
      'imageUrls': imageUrls,
      'status': status,
      'description': description,
      'ratingAvg': ratingAvg,
      'reviewCount': reviewCount,
    };
  }
}
