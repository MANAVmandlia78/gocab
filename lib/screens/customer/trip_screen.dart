import 'dart:async';
import 'package:flutter/material.dart';
import '../../models/ride_model.dart';
import '../../services/ride_service.dart';
import '../../widgets/custom_map_view.dart';
import '../../widgets/driver_card.dart';
import 'home_screen.dart';

class TripScreen extends StatefulWidget {
  final BookingModel booking;

  const TripScreen({
    super.key,
    required this.booking,
  });

  @override
  State<TripScreen> createState() => _TripScreenState();
}

class _TripScreenState extends State<TripScreen> {
  late BookingModel _booking;
  double _tripProgress = 0.15; // 0.0 to 1.0 along trip route
  String _tripStatus = 'Trip in Progress';
  Timer? _tripTimer;
  int _elapsedMinutes = 0;

  static const Color primaryYellow = Color(0xFFFFC107);
  static const Color darkColor = Color(0xFF202020);

  @override
  void initState() {
    super.initState();
    _booking = widget.booking;

    // Simulate vehicle movement along trip route
    _tripTimer = Timer.periodic(const Duration(seconds: 2), (timer) {
      if (!mounted) return;
      setState(() {
        _elapsedMinutes++;
        if (_tripProgress < 0.95) {
          _tripProgress += 0.15;
          if (_tripProgress >= 0.8) {
            _tripStatus = 'Approaching Destination (500m)';
          } else {
            _tripStatus = 'On the way to destination';
          }
        }
      });
    });
  }

  @override
  void dispose() {
    _tripTimer?.cancel();
    super.dispose();
  }

  void _completeTrip() {
    _tripTimer?.cancel();
    final double finalFare = _booking.vehicle.calculateFare(_booking.distanceKm);

    setState(() {
      _tripProgress = 1.0;
      _tripStatus = 'Trip Completed';
      _booking = _booking.copyWith(
        status: RideStatus.completed,
        finalFare: finalFare,
      );
    });

    RideService.instance.updateRideStatus(RideStatus.completed);

    _showTripReceiptSheet(finalFare);
  }

  void _showTripReceiptSheet(double finalFare) {
    int rating = 5;

    showModalBottomSheet(
      context: context,
      isDismissible: false,
      enableDrag: false,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Container(
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    height: 60,
                    width: 60,
                    decoration: const BoxDecoration(
                      color: Color(0xFFE8F5E9),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check_circle,
                      size: 38,
                      color: Color(0xFF2E7D32),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Trip Completed!',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: darkColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'You reached ${_booking.destination.name}',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Final Fare Card
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF9E6),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: primaryYellow, width: 1.5),
                    ),
                    child: Column(
                      children: [
                        const Text(
                          'FINAL FARE',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey,
                            letterSpacing: 0.8,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '₹${finalFare.toInt()}',
                          style: const TextStyle(
                            fontSize: 34,
                            fontWeight: FontWeight.w900,
                            color: darkColor,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${_booking.distanceKm.toStringAsFixed(1)} km × ₹10.00/km',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[700],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.payment,
                                size: 16, color: darkColor),
                            const SizedBox(width: 6),
                            Text(
                              'Paid via ${_booking.paymentMethod}',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: darkColor,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Driver Rating
                  Text(
                    'Rate your trip with ${_booking.driver.name}',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: darkColor,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(5, (index) {
                      final starNumber = index + 1;
                      return IconButton(
                        icon: Icon(
                          starNumber <= rating ? Icons.star : Icons.star_border,
                          size: 32,
                          color: primaryYellow,
                        ),
                        onPressed: () {
                          setSheetState(() {
                            rating = starNumber;
                          });
                        },
                      );
                    }),
                  ),

                  const SizedBox(height: 20),

                  // Done Button -> Back to Home
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: () {
                        RideService.instance.resetRide();
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(
                              builder: (context) => const HomeScreen()),
                          (route) => false,
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryYellow,
                        foregroundColor: Colors.black,
                        elevation: 1,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: const Text(
                        'Done & Back to Home',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final double finalFare =
        _booking.finalFare ?? _booking.vehicle.calculateFare(_booking.distanceKm);

    final double coveredKm =
        (_booking.distanceKm * _tripProgress).clamp(0.0, _booking.distanceKm);
    final double remainingKm = (_booking.distanceKm - coveredKm).clamp(0.0, _booking.distanceKm);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Trip in Progress',
              style: TextStyle(
                color: darkColor,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            Text(
              '${_booking.vehicle.name} • ${_booking.bookingId}',
              style: TextStyle(
                fontSize: 11,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
        actions: [
          // Emergency SOS Button
          Container(
            margin: const EdgeInsets.only(right: 14),
            child: ElevatedButton.icon(
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Row(
                      children: [
                        Icon(Icons.warning_amber_rounded, color: Colors.red),
                        SizedBox(width: 8),
                        Text('Emergency SOS'),
                      ],
                    ),
                    content: const Text(
                      'Emergency alert triggered. Sharing live trip location with police and emergency contacts.',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Close'),
                      ),
                    ],
                  ),
                );
              },
              icon: const Icon(Icons.sos, size: 18),
              label: const Text('SOS', style: TextStyle(fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // 1. Live Map with Route & Vehicle Progress
            Expanded(
              flex: 5,
              child: Stack(
                children: [
                  CustomMapView(
                    pickup: _booking.pickup,
                    destination: _booking.destination,
                    driverProgress: _tripProgress,
                    showRoute: true,
                    routeTag:
                        'Speed: 38 km/h • ETA: ${(remainingKm * 2.2).ceil()} mins',
                  ),

                  // Floating Status Tag
                  Positioned(
                    top: 14,
                    left: 20,
                    right: 20,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(
                        color: darkColor,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.15),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.navigation,
                              color: primaryYellow, size: 18),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              _tripStatus,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                          ),
                          Text(
                            '+$_elapsedMinutes min',
                            style: const TextStyle(
                              color: primaryYellow,
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // 2. Trip Stats & Controls
            Container(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(24)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 16,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Distance & Live Fare Metric Row
                  Row(
                    children: [
                      Expanded(
                        child: _buildMetricTile(
                          'DISTANCE COVERED',
                          '${coveredKm.toStringAsFixed(1)} / ${_booking.distanceKm.toStringAsFixed(1)} km',
                          Icons.straighten,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildMetricTile(
                          'REMAINING',
                          '${remainingKm.toStringAsFixed(1)} km',
                          Icons.timer_outlined,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildMetricTile(
                          'FINAL FARE',
                          '₹${finalFare.toInt()}',
                          Icons.currency_rupee,
                          isHighlight: true,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 14),

                  // Compact Driver Card
                  DriverCard(driver: _booking.driver),

                  const SizedBox(height: 14),

                  // Complete Ride Button
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: _completeTrip,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryYellow,
                        foregroundColor: Colors.black,
                        elevation: 1,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.flag, size: 20),
                          SizedBox(width: 8),
                          Text(
                            'Complete Trip & Pay Final Fare',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricTile(String label, String value, IconData icon,
      {bool isHighlight = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: isHighlight ? const Color(0xFFFFF9E6) : const Color(0xFFF8F9FA),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isHighlight ? primaryYellow : const Color(0xFFEEEEEE),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                size: 13,
                color: isHighlight ? const Color(0xFFB45309) : Colors.grey[600],
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    color:
                        isHighlight ? const Color(0xFFB45309) : Colors.grey[600],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w800,
              color: isHighlight ? darkColor : const Color(0xFF333333),
            ),
          ),
        ],
      ),
    );
  }
}
