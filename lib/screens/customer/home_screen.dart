import 'package:flutter/material.dart';
import '../../models/ride_model.dart';
import '../../services/location_service.dart';
import '../../services/ride_service.dart';
import '../../widgets/custom_map_view.dart';
import '../../widgets/location_search_bar.dart';
import 'vehicle_selection_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  LocationPoint _currentPickup = LocationService.defaultPickup;
  LocationPoint? _selectedDestination;
  bool _isLoadingGps = false;

  static const Color primaryYellow = Color(0xFFFFC107);
  static const Color darkColor = Color(0xFF202020);

  @override
  void initState() {
    super.initState();
    _fetchGpsLocation();
  }

  Future<void> _fetchGpsLocation() async {
    setState(() {
      _isLoadingGps = true;
    });

    final location = await LocationService.instance.getCurrentLocation();

    if (mounted) {
      setState(() {
        _currentPickup = location;
        _isLoadingGps = false;
      });
      RideService.instance.setPickup(location);
    }
  }

  void _onDestinationSelected(LocationPoint destination) {
    setState(() {
      _selectedDestination = destination;
    });
    RideService.instance.setDestination(destination);
  }

  void _proceedToVehicleSelection() {
    if (_selectedDestination == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please choose a drop-off destination to continue.'),
          backgroundColor: darkColor,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => VehicleSelectionScreen(
          pickup: _currentPickup,
          destination: _selectedDestination!,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Stack(
          children: [
            // 1. Interactive Taxi Map (Background)
            Positioned.fill(
              child: CustomMapView(
                pickup: _currentPickup,
                destination: _selectedDestination,
                showRoute: _selectedDestination != null,
                routeTag: _selectedDestination != null
                    ? '${LocationService.instance.calculateDistanceKm(_currentPickup, _selectedDestination!)} km'
                    : null,
                onRecenter: _fetchGpsLocation,
              ),
            ),

            // 2. Top Header Bar
            Positioned(
              top: 14,
              left: 16,
              right: 16,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.08),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      height: 38,
                      width: 38,
                      decoration: BoxDecoration(
                        color: primaryYellow,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.local_taxi,
                          size: 24, color: Colors.black),
                    ),
                    const SizedBox(width: 10),
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'GoCab',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: darkColor,
                            letterSpacing: 0.3,
                          ),
                        ),
                        Text(
                          'Customer Portal',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.notifications_none,
                          color: darkColor),
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('No new notifications.'),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      },
                    ),
                    CircleAvatar(
                      radius: 18,
                      backgroundColor: primaryYellow.withValues(alpha: 0.2),
                      child: const Icon(Icons.person,
                          size: 22, color: darkColor),
                    ),
                  ],
                ),
              ),
            ),

            // 3. Bottom Card (Search and Action)
            Positioned(
              left: 16,
              right: 16,
              bottom: 20,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Search Bar Card
                  LocationSearchBar(
                    pickup: _currentPickup,
                    destination: _selectedDestination,
                    isLoadingLocation: _isLoadingGps,
                    onRefreshGps: _fetchGpsLocation,
                    onDestinationSelected: _onDestinationSelected,
                  ),

                  const SizedBox(height: 12),

                  // Quick Suggestion Chips
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: LocationService.sampleDestinations
                          .take(3)
                          .map((place) {
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ActionChip(
                            avatar: const Icon(Icons.near_me,
                                size: 14, color: Colors.black87),
                            label: Text(
                              place.name.split('(').first.trim(),
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: darkColor,
                              ),
                            ),
                            backgroundColor: Colors.white,
                            side: const BorderSide(
                              color: Color(0xFFE5E5E5),
                            ),
                            elevation: 2,
                            shadowColor: Colors.black.withValues(alpha: 0.1),
                            onPressed: () => _onDestinationSelected(place),
                          ),
                        );
                      }).toList(),
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Main CTA Button
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton(
                      onPressed: _proceedToVehicleSelection,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryYellow,
                        foregroundColor: Colors.black,
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.directions_car, size: 22),
                          const SizedBox(width: 8),
                          Text(
                            _selectedDestination != null
                                ? 'Select Vehicle & View Fares'
                                : 'Choose Destination',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(width: 6),
                          const Icon(Icons.arrow_forward, size: 18),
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
}
