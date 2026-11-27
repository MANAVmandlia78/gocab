import 'dart:async';
import 'package:flutter/material.dart';
import '../../models/ride_model.dart';
import '../../services/ride_service.dart';
import '../../widgets/custom_map_view.dart';
import '../../widgets/driver_card.dart';
import '../../widgets/otp_badge.dart';
import 'trip_screen.dart';

class DriverTrackingScreen extends StatefulWidget {
  final BookingModel booking;

  const DriverTrackingScreen({
    super.key,
    required this.booking,
  });

  @override
  State<DriverTrackingScreen> createState() => _DriverTrackingScreenState();
}

class _DriverTrackingScreenState extends State<DriverTrackingScreen>
    with SingleTickerProviderStateMixin {
  late BookingModel _currentBooking;
  double _driverProgress = 0.25; // Cab starts on way to customer
  String _trackingStatusText = 'Driver is arriving in 3 mins';
  Timer? _trackingTimer;

  static const Color primaryYellow = Color(0xFFFFC107);
  static const Color darkColor = Color(0xFF202020);

  @override
  void initState() {
    super.initState();
    _currentBooking = widget.booking;

    // Simulate driver moving towards customer pickup point
    _trackingTimer = Timer.periodic(const Duration(milliseconds: 1800), (timer) {
      if (!mounted) return;
      setState(() {
        if (_driverProgress < 0.95) {
          _driverProgress += 0.20;
          if (_driverProgress >= 0.8) {
            _trackingStatusText = 'Driver has arrived at your pickup point!';
            _currentBooking =
                _currentBooking.copyWith(status: RideStatus.driverArrived);
            RideService.instance.updateRideStatus(RideStatus.driverArrived);
          } else if (_driverProgress >= 0.5) {
            _trackingStatusText = 'Driver is 1 min away (200m)';
          }
        }
      });
    });
  }

  @override
  void dispose() {
    _trackingTimer?.cancel();
    super.dispose();
  }

  void _startTrip() {
    _trackingTimer?.cancel();
    RideService.instance.updateRideStatus(RideStatus.inProgress);
    final active = _currentBooking.copyWith(status: RideStatus.inProgress);

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => TripScreen(booking: active),
      ),
    );
  }

  void _cancelRide() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancel Ride?'),
        content: const Text(
          'Are you sure you want to cancel this booking? Cancellation within 5 mins is free.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Keep Ride'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red[600],
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.pop(context); // Close dialog
              Navigator.pop(context); // Return to home
              RideService.instance.resetRide();
            },
            child: const Text('Cancel Ride'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Driver Tracking',
              style: TextStyle(
                color: darkColor,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            Text(
              'Booking ID: ${_currentBooking.bookingId}',
              style: TextStyle(
                fontSize: 11,
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: darkColor),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.shield_outlined, color: Color(0xFF2E7D32)),
            tooltip: 'GoCab Safety Toolkit',
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('GoCab 24/7 Safety & GPS Shield Active'),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // 1. Live Interactive Map View showing Customer and Driver
            Expanded(
              flex: 5,
              child: Stack(
                children: [
                  CustomMapView(
                    pickup: _currentBooking.pickup,
                    destination: _currentBooking.destination,
                    driverProgress: _driverProgress,
                    showRoute: true,
                    routeTag: _trackingStatusText,
                  ),

                  // Arriving Status Pill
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
                            color: Colors.black.withValues(alpha: 0.2),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          const SizedBox(
                            height: 14,
                            width: 14,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: primaryYellow,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              _trackingStatusText,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // 2. Bottom Sheet with Verification OTP & Driver Details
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
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Handle
                    Container(
                      height: 4,
                      width: 40,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(height: 14),

                    // 4-Digit Verification Code (OTP)
                    OtpBadge(otp: _currentBooking.verificationOtp),

                    const SizedBox(height: 14),

                    // Driver Details Card (Name, Masked DL, Vehicle Plate)
                    DriverCard(driver: _currentBooking.driver),

                    const SizedBox(height: 16),

                    // Start Trip & Cancel Controls
                    Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: OutlinedButton(
                            onPressed: _cancelRide,
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.red[700],
                              side: BorderSide(color: Colors.red[300]!),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            child: const Text(
                              'Cancel',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 7,
                          child: ElevatedButton(
                            onPressed: _startTrip,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primaryYellow,
                              foregroundColor: Colors.black,
                              elevation: 1,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            child: const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.play_arrow, size: 20),
                                SizedBox(width: 6),
                                Text(
                                  'Start Trip',
                                  style: TextStyle(
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
