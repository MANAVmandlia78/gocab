class LocationPoint {
  final double latitude;
  final double longitude;
  final String name;
  final String address;

  const LocationPoint({
    required this.latitude,
    required this.longitude,
    required this.name,
    required this.address,
  });

  Map<String, dynamic> toMap() {
    return {
      'latitude': latitude,
      'longitude': longitude,
      'name': name,
      'address': address,
    };
  }

  factory LocationPoint.fromMap(Map<String, dynamic> map) {
    return LocationPoint(
      latitude: (map['latitude'] as num).toDouble(),
      longitude: (map['longitude'] as num).toDouble(),
      name: map['name'] as String? ?? '',
      address: map['address'] as String? ?? '',
    );
  }
}

class VehicleOption {
  final String id;
  final String name;
  final String assetPath;
  final double ratePerKm;
  final String description;
  final int capacity;
  final int etaMinutes;

  const VehicleOption({
    required this.id,
    required this.name,
    required this.assetPath,
    this.ratePerKm = 10.0,
    required this.description,
    this.capacity = 4,
    required this.etaMinutes,
  });

  double calculateFare(double distanceKm) {
    return (distanceKm * ratePerKm).roundToDouble();
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'assetPath': assetPath,
      'ratePerKm': ratePerKm,
      'description': description,
      'capacity': capacity,
      'etaMinutes': etaMinutes,
    };
  }

  factory VehicleOption.fromMap(Map<String, dynamic> map) {
    return VehicleOption(
      id: map['id'] as String,
      name: map['name'] as String,
      assetPath: map['assetPath'] as String,
      ratePerKm: (map['ratePerKm'] as num?)?.toDouble() ?? 10.0,
      description: map['description'] as String? ?? '',
      capacity: map['capacity'] as int? ?? 4,
      etaMinutes: map['etaMinutes'] as int? ?? 3,
    );
  }
}

class DriverModel {
  final String id;
  final String name;
  final String phone;
  final double rating;
  final int totalTrips;
  final String maskedLicenceNumber;
  final String vehicleModel;
  final String vehicleNumber;
  final String vehicleColor;

  const DriverModel({
    required this.id,
    required this.name,
    required this.phone,
    required this.rating,
    required this.totalTrips,
    required this.maskedLicenceNumber,
    required this.vehicleModel,
    required this.vehicleNumber,
    required this.vehicleColor,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'rating': rating,
      'totalTrips': totalTrips,
      'maskedLicenceNumber': maskedLicenceNumber,
      'vehicleModel': vehicleModel,
      'vehicleNumber': vehicleNumber,
      'vehicleColor': vehicleColor,
    };
  }

  factory DriverModel.fromMap(Map<String, dynamic> map) {
    return DriverModel(
      id: map['id'] as String,
      name: map['name'] as String,
      phone: map['phone'] as String,
      rating: (map['rating'] as num?)?.toDouble() ?? 4.8,
      totalTrips: map['totalTrips'] as int? ?? 1250,
      maskedLicenceNumber: map['maskedLicenceNumber'] as String,
      vehicleModel: map['vehicleModel'] as String,
      vehicleNumber: map['vehicleNumber'] as String,
      vehicleColor: map['vehicleColor'] as String? ?? 'Yellow/White',
    );
  }
}

enum RideStatus {
  confirmed,
  driverAssigned,
  driverArrived,
  inProgress,
  completed,
  cancelled,
}

class BookingModel {
  final String bookingId;
  final LocationPoint pickup;
  final LocationPoint destination;
  final double distanceKm;
  final double estimatedFare;
  final double? finalFare;
  final VehicleOption vehicle;
  final String verificationOtp;
  final DriverModel driver;
  final RideStatus status;
  final String paymentMethod;
  final DateTime createdAt;

  const BookingModel({
    required this.bookingId,
    required this.pickup,
    required this.destination,
    required this.distanceKm,
    required this.estimatedFare,
    this.finalFare,
    required this.vehicle,
    required this.verificationOtp,
    required this.driver,
    required this.status,
    required this.paymentMethod,
    required this.createdAt,
  });

  BookingModel copyWith({
    String? bookingId,
    LocationPoint? pickup,
    LocationPoint? destination,
    double? distanceKm,
    double? estimatedFare,
    double? finalFare,
    VehicleOption? vehicle,
    String? verificationOtp,
    DriverModel? driver,
    RideStatus? status,
    String? paymentMethod,
    DateTime? createdAt,
  }) {
    return BookingModel(
      bookingId: bookingId ?? this.bookingId,
      pickup: pickup ?? this.pickup,
      destination: destination ?? this.destination,
      distanceKm: distanceKm ?? this.distanceKm,
      estimatedFare: estimatedFare ?? this.estimatedFare,
      finalFare: finalFare ?? this.finalFare,
      vehicle: vehicle ?? this.vehicle,
      verificationOtp: verificationOtp ?? this.verificationOtp,
      driver: driver ?? this.driver,
      status: status ?? this.status,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'bookingId': bookingId,
      'pickup': pickup.toMap(),
      'destination': destination.toMap(),
      'distanceKm': distanceKm,
      'estimatedFare': estimatedFare,
      'finalFare': finalFare ?? estimatedFare,
      'vehicle': vehicle.toMap(),
      'verificationOtp': verificationOtp,
      'driver': driver.toMap(),
      'status': status.name,
      'paymentMethod': paymentMethod,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory BookingModel.fromMap(Map<String, dynamic> map) {
    return BookingModel(
      bookingId: map['bookingId'] as String,
      pickup: LocationPoint.fromMap(map['pickup'] as Map<String, dynamic>),
      destination:
          LocationPoint.fromMap(map['destination'] as Map<String, dynamic>),
      distanceKm: (map['distanceKm'] as num).toDouble(),
      estimatedFare: (map['estimatedFare'] as num).toDouble(),
      finalFare: (map['finalFare'] as num?)?.toDouble(),
      vehicle: VehicleOption.fromMap(map['vehicle'] as Map<String, dynamic>),
      verificationOtp: map['verificationOtp'] as String,
      driver: DriverModel.fromMap(map['driver'] as Map<String, dynamic>),
      status: RideStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => RideStatus.confirmed,
      ),
      paymentMethod: map['paymentMethod'] as String? ?? 'Cash',
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }
}
