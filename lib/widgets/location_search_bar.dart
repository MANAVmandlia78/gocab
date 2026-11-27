import 'package:flutter/material.dart';
import '../models/ride_model.dart';
import '../services/location_service.dart';

class LocationSearchBar extends StatelessWidget {
  final LocationPoint pickup;
  final LocationPoint? destination;
  final bool isLoadingLocation;
  final VoidCallback onRefreshGps;
  final ValueChanged<LocationPoint> onDestinationSelected;

  const LocationSearchBar({
    super.key,
    required this.pickup,
    required this.destination,
    required this.isLoadingLocation,
    required this.onRefreshGps,
    required this.onDestinationSelected,
  });

  static const Color primaryYellow = Color(0xFFFFC107);
  static const Color darkColor = Color(0xFF202020);

  void _showDestinationSelector(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.72,
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            children: [
              const SizedBox(height: 12),
              // Grab Handle
              Container(
                height: 5,
                width: 48,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              const SizedBox(height: 16),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    Icon(Icons.location_on, color: primaryYellow),
                    SizedBox(width: 8),
                    Text(
                      'Select Destination',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: darkColor,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              // Search Input Field inside Sheet
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: TextField(
                  autofocus: false,
                  decoration: InputDecoration(
                    hintText: 'Search drop location, landmark, or street...',
                    hintStyle: TextStyle(fontSize: 14, color: Colors.grey[500]),
                    prefixIcon:
                        const Icon(Icons.search, color: Color(0xFF666666)),
                    filled: true,
                    fillColor: const Color(0xFFF6F6F6),
                    contentPadding: const EdgeInsets.symmetric(vertical: 14),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: primaryYellow, width: 2),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Divider(height: 1, color: Color(0xFFEEEEEE)),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: LocationService.sampleDestinations.length,
                  separatorBuilder: (context, index) =>
                      const Divider(height: 1, indent: 64, color: Color(0xFFF2F2F2)),
                  itemBuilder: (context, index) {
                    final place = LocationService.sampleDestinations[index];
                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 6,
                      ),
                      leading: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF9E6),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.location_pin,
                          color: primaryYellow,
                          size: 22,
                        ),
                      ),
                      title: Text(
                        place.name,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: darkColor,
                        ),
                      ),
                      subtitle: Text(
                        place.address,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                      ),
                      trailing: const Icon(
                        Icons.arrow_forward_ios,
                        size: 14,
                        color: Colors.grey,
                      ),
                      onTap: () {
                        onDestinationSelected(place);
                        Navigator.pop(context);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
        border: Border.all(color: const Color(0xFFEEEEEE)),
      ),
      child: Column(
        children: [
          // 1. Pickup Field (GPS)
          Row(
            children: [
              Container(
                height: 14,
                width: 14,
                decoration: const BoxDecoration(
                  color: Color(0xFF4CAF50),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'PICKUP LOCATION (GPS)',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: Colors.grey,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      pickup.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                        color: darkColor,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: isLoadingLocation
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: primaryYellow,
                        ),
                      )
                    : const Icon(Icons.my_location,
                        color: primaryYellow, size: 20),
                onPressed: isLoadingLocation ? null : onRefreshGps,
                tooltip: 'Refresh Current Location via GPS',
              ),
            ],
          ),

          // Connecting Line
          Padding(
            padding: const EdgeInsets.only(left: 6),
            child: Row(
              children: [
                Container(
                  height: 22,
                  width: 2,
                  color: Colors.grey[300],
                ),
                const SizedBox(width: 22),
                const Expanded(
                  child: Divider(height: 1, color: Color(0xFFF0F0F0)),
                ),
              ],
            ),
          ),

          // 2. Destination Field
          InkWell(
            onTap: () => _showDestinationSelector(context),
            borderRadius: BorderRadius.circular(10),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Container(
                    height: 14,
                    width: 14,
                    decoration: const BoxDecoration(
                      color: primaryYellow,
                      shape: BoxShape.circle,
                    ),
                    child: const Center(
                      child: Icon(Icons.circle, size: 6, color: Colors.black),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'WHERE TO?',
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: Colors.grey,
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          destination?.name ?? 'Search drop-off destination...',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 14.5,
                            fontWeight: destination != null
                                ? FontWeight.w600
                                : FontWeight.normal,
                            color: destination != null
                                ? darkColor
                                : Colors.grey[500],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.search, color: primaryYellow, size: 22),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
