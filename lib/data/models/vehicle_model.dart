class VehicleModel {
  static const List<String> defaultAmenities = [
    'Bản đồ GPS',
    'Camera 360',
    'Thu phí tự động ETC',
    'Kết nối Bluetooth',
    'Sạc nhanh',
  ];
  static const List<String> defaultRules = [
    'Không hút thuốc',
    'Không thú cưng',
  ];

  final String id;
  final String name;
  final String brand;
  final int seats;
  final String transmission; // 'Số tự động' | 'Số sàn'
  final String fuelType; // 'Xăng' | 'Dầu' | 'Điện' | 'Hybrid'
  final String fuelConsumption; // VD: '5.8L/100km'
  final String licensePlate; // VD: '64A-128.45'
  final int pricePerDay;
  final String address;
  final double lat;
  final double lng;
  final List<String> imageUrls;
  final String status; // 'available' | 'rented' | 'maintenance'
  final bool visibleForRent;
  final String description;
  final List<String> amenities;
  final List<String> rules;
  final String registrationDocUrl;
  final String inspectionDocUrl;
  final String insuranceDocUrl;
  final double ratingAvg;
  final int reviewCount;
  final int tripCount;

  int get legalDocCount => [
        registrationDocUrl,
        inspectionDocUrl,
        insuranceDocUrl,
      ].where((u) => u.trim().isNotEmpty).length;

  VehicleModel({
    required this.id,
    required this.name,
    required this.brand,
    required this.seats,
    required this.transmission,
    required this.fuelType,
    this.fuelConsumption = '6.0L/100km',
    this.licensePlate = '64A-000.00',
    required this.pricePerDay,
    required this.address,
    required this.lat,
    required this.lng,
    required this.imageUrls,
    this.status = 'available',
    this.visibleForRent = true,
    this.description = '',
    this.amenities = defaultAmenities,
    this.rules = defaultRules,
    this.registrationDocUrl = '',
    this.inspectionDocUrl = '',
    this.insuranceDocUrl = '',
    this.ratingAvg = 5.0,
    this.reviewCount = 0,
    this.tripCount = 0,
  });

  factory VehicleModel.fromMap(Map<String, dynamic> map, String id) {
    final reviews = (map['reviewCount'] ?? 0) as int;
    return VehicleModel(
      id: id,
      name: map['name'] ?? '',
      brand: map['brand'] ?? '',
      seats: (map['seats'] ?? 4) as int,
      transmission: map['transmission'] ?? 'Số tự động',
      fuelType: map['fuelType'] ?? 'Xăng',
      fuelConsumption: map['fuelConsumption'] ?? '6.0L/100km',
      licensePlate: map['licensePlate'] ?? '64A-128.45',
      pricePerDay: (map['pricePerDay'] ?? 0) as int,
      address: map['address'] ?? 'Phường 1, TP. Vĩnh Long',
      lat: (map['lat'] ?? 10.2537) * 1.0,
      lng: (map['lng'] ?? 105.9722) * 1.0,
      imageUrls: List<String>.from(map['imageUrls'] ?? []),
      status: map['status'] ?? 'available',
      visibleForRent: map['visibleForRent'] ?? true,
      description: map['description'] ?? '',
      amenities: map.containsKey('amenities')
          ? List<String>.from(map['amenities'] ?? [])
          : List<String>.from(defaultAmenities),
      rules: map.containsKey('rules')
          ? List<String>.from(map['rules'] ?? [])
          : List<String>.from(defaultRules),
      registrationDocUrl: map['registrationDocUrl'] ?? '',
      inspectionDocUrl: map['inspectionDocUrl'] ?? '',
      insuranceDocUrl: map['insuranceDocUrl'] ?? '',
      ratingAvg: (map['ratingAvg'] ?? 5.0) * 1.0,
      reviewCount: reviews,
      tripCount: (map['tripCount'] ?? reviews) as int,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'brand': brand,
      'seats': seats,
      'transmission': transmission,
      'fuelType': fuelType,
      'fuelConsumption': fuelConsumption,
      'licensePlate': licensePlate,
      'pricePerDay': pricePerDay,
      'address': address,
      'lat': lat,
      'lng': lng,
      'imageUrls': imageUrls,
      'status': status,
      'visibleForRent': visibleForRent,
      'description': description,
      'amenities': amenities,
      'rules': rules,
      'registrationDocUrl': registrationDocUrl,
      'inspectionDocUrl': inspectionDocUrl,
      'insuranceDocUrl': insuranceDocUrl,
      'ratingAvg': ratingAvg,
      'reviewCount': reviewCount,
      'tripCount': tripCount,
    };
  }
}
