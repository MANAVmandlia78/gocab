import 'package:flutter/material.dart';
import '../models/ride_model.dart';

class DriverCard extends StatelessWidget {
  final DriverModel driver;
  final VoidCallback? onCall;
  final VoidCallback? onChat;

  const DriverCard({
    super.key,
    required this.driver,
    this.onCall,
    this.onChat,
  });

  static const Color primaryYellow = Color(0xFFFFC107);
  static const Color darkColor = Color(0xFF202020);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: const Color(0xFFF0F0F0)),
      ),
      child: Column(
        children: [
          // Top Row: Driver Profile & Actions
          Row(
            children: [
              // Driver Avatar
              Stack(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: primaryYellow.withValues(alpha: 0.25),
                    child: const Icon(
                      Icons.person,
                      size: 34,
                      color: darkColor,
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.black,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.star, size: 10, color: primaryYellow),
                          const SizedBox(width: 2),
                          Text(
                            driver.rating.toStringAsFixed(1),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(width: 14),

              // Driver Name & Trips
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      driver.name,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: darkColor,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${driver.totalTrips}+ trips completed',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 2),
                    // Masked Licence Number
                    Row(
                      children: [
                        const Icon(Icons.badge_outlined,
                            size: 13, color: Colors.grey),
                        const SizedBox(width: 4),
                        Text(
                          'Licence: ${driver.maskedLicenceNumber}',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey[800],
                            letterSpacing: 0.4,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Call & Chat Action Buttons
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildActionButton(
                    icon: Icons.chat_bubble_outline,
                    onTap: onChat ??
                        () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Chat with ${driver.name} opened'),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        },
                  ),
                  const SizedBox(width: 8),
                  _buildActionButton(
                    icon: Icons.phone,
                    color: primaryYellow,
                    iconColor: Colors.black,
                    onTap: onCall ??
                        () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Calling ${driver.name} (${driver.phone})...'),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        },
                  ),
                ],
              ),
            ],
          ),

          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(height: 1, color: Color(0xFFF0F0F0)),
          ),

          // Bottom Row: Vehicle Model & Taxi Number Plate
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.directions_car,
                    size: 18,
                    color: primaryYellow,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    driver.vehicleModel,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: darkColor,
                    ),
                  ),
                ],
              ),

              // Taxi Registration Plate (Yellow Commercial Badge)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: primaryYellow,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: Colors.black87, width: 1.2),
                ),
                child: Text(
                  driver.vehicleNumber,
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required VoidCallback onTap,
    Color color = const Color(0xFFF5F5F5),
    Color iconColor = const Color(0xFF333333),
  }) {
    return Container(
      height: 38,
      width: 38,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
      child: IconButton(
        icon: Icon(icon, size: 18, color: iconColor),
        onPressed: onTap,
        padding: EdgeInsets.zero,
      ),
    );
  }
}
