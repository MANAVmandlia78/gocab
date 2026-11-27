import 'dart:math';
import 'package:flutter/foundation.dart';
import '../models/ride_model.dart';
import 'location_service.dart';

class RideService extends ChangeNotifier {
  RideService._internal();
  static final RideService instance = RideService._internal();

  // Rate per kilometer (Both Mini & Sedan cost ₹10/km)
  static const double standardRatePerKm = 10.0;

  // Available vehicle models
  final List<VehicleOption> vehicles = const [
    VehicleOption(
      id: 'mini',
      name: 'GoCab Mini',
      assetPath: 'lib/assets/cab1.jpg',
      ratePerKm: standardRatePerKm,
      description: 'Affordable, compact rides for everyday travel with AC',
      capacity: 4,
      etaMinutes: 3,
    ),
    VehicleOption(
      id: 'sedan',
      name: 'GoCab Sedan',
      assetPath: 'lib/assets/cab2.jpg',
      ratePerKm: standardRatePerKm,
      description: 'Spacious 4-seater sedans, extra legroom & top-rated drivers',
      capacity: 4,
      etaMinutes: 5,
    ),
  ];

  LocationPoint _currentPickup = LocationService.defaultPickup;
  LocationPoint? _selectedDestination;
  VehicleOption _selectedVehicle = const VehicleOption(
    id: 'mini',
    name: 'GoCab Mini',
    assetPath: 'lib/assets/cab1.jpg',
    ratePerKm: standardRatePerKm,
    description: 'Affordable, compact rides for everyday travel with AC',
    capacity: 4,
    etaMinutes: 3,
  );

  BookingModel? _activeBooking;

  LocationPoint get currentPickup => _currentPickup;
  LocationPoint? get selectedDestination => _selectedDestination;
  VehicleOption get selectedVehicle => _selectedVehicle;
  BookingModel? get activeBooking => _activeBooking;

  void setPickup(LocationPoint pickup) {
    _currentPickup = pickup;
    notifyListeners();
  }

  void setDestination(LocationPoint destination) {
    _selectedDestination = destination;
    notifyListeners();
  }

  void selectVehicle(VehicleOption vehicle) {
    _selectedVehicle = vehicle;
    notifyListeners();
  }

  double getEstimatedDistance() {
    if (_selectedDestination == null) return 8.5; // default sample distance
    return LocationService.instance
        .calculateDistanceKm(_currentPickup, _selectedDestination!);
  }

  // Calculate fare: Distance × ₹10/km
  double calculateFare(double distanceKm) {
    return (distanceKm * standardRatePerKm).roundToDouble();
  }

  // Generate 4-digit mock verification OTP
  String generateVerificationOtp() {
    final Random random = Random();
    final int code = 1000 + random.nextInt(9000);
    return code.toString();
  }

  // Generate realistic mock driver with masked driving licence
  DriverModel generateMockDriver(VehicleOption vehicle) {
    final bool isSedan = vehicle.id == 'sedan';
    return DriverModel(
      id: 'drv_${Random().nextInt(9999)}',
      name: isSedan ? 'Vikram Singh' : 'Rajesh Kumar',
      phone: '+91 98765 ${10000 + Random().nextInt(89999)}',
      rating: isSedan ? 4.9 : 4.8,
      totalTrips: isSedan ? 1840 : 1290,
      maskedLicenceNumber: isSedan ? 'DL-07****8824' : 'KA-04****5192',
      vehicleModel: isSedan ? 'Honda Amaze (Sedan)' : 'Maruti Suzuki Swift (Mini)',
      vehicleNumber: isSedan ? 'KA-01-MJ-9912' : 'KA-05-NB-4481',
      vehicleColor: 'Yellow & White Taxi',
    );
  }

  // Create booking (Prepares for future POST /api/v1/customer/bookings)
  BookingModel createBooking({
    required LocationPoint pickup,
    required LocationPoint destination,
    required VehicleOption vehicle,
    String paymentMethod = 'Cash on Trip End',
  }) {
    final double distanceKm = LocationService.instance
        .calculateDistanceKm(pickup, destination);
    final double fare = calculateFare(distanceKm);
    final String otp = generateVerificationOtp();
    final DriverModel driver = generateMockDriver(vehicle);

    final booking = BookingModel(
      bookingId: 'GCB-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
      pickup: pickup,
      destination: destination,
      distanceKm: distanceKm,
      estimatedFare: fare,
      finalFare: fare,
      vehicle: vehicle,
      verificationOtp: otp,
      driver: driver,
      status: RideStatus.driverAssigned,
      paymentMethod: paymentMethod,
      createdAt: DateTime.now(),
    );

    _activeBooking = booking;
    notifyListeners();
    return booking;
  }

  void updateRideStatus(RideStatus newStatus) {
    if (_activeBooking != null) {
      _activeBooking = _activeBooking!.copyWith(status: newStatus);
      notifyListeners();
    }
  }

  void resetRide() {
    _activeBooking = null;
    _selectedDestination = null;
    notifyListeners();
  }
}
