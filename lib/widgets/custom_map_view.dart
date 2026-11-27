import 'package:flutter/material.dart';
import '../models/ride_model.dart';

class CustomMapView extends StatefulWidget {
  final LocationPoint? pickup;
  final LocationPoint? destination;
  final double? driverProgress; // 0.0 (at start) to 1.0 (arrived)
  final bool showRoute;
  final String? routeTag;
  final VoidCallback? onRecenter;

  const CustomMapView({
    super.key,
    this.pickup,
    this.destination,
    this.driverProgress,
    this.showRoute = true,
    this.routeTag,
    this.onRecenter,
  });

  @override
  State<CustomMapView> createState() => _CustomMapViewState();
}

class _CustomMapViewState extends State<CustomMapView>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  double _zoomLevel = 1.0;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Map Surface with Canvas Painter
        AnimatedBuilder(
          animation: _pulseController,
          builder: (context, child) {
            return CustomPaint(
              size: Size.infinite,
              painter: _MapPainter(
                pickup: widget.pickup,
                destination: widget.destination,
                driverProgress: widget.driverProgress,
                showRoute: widget.showRoute,
                pulseValue: _pulseController.value,
                zoom: _zoomLevel,
              ),
            );
          },
        ),

        // Route Tag Badge (e.g. Distance / ETA)
        if (widget.routeTag != null)
          Positioned(
            top: 20,
            left: 20,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.12),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.navigation, size: 16, color: Color(0xFFFFC107)),
                  const SizedBox(width: 6),
                  Text(
                    widget.routeTag!,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF202020),
                    ),
                  ),
                ],
              ),
            ),
          ),

        // Map Controls (Zoom In, Zoom Out, Recenter)
        Positioned(
          right: 16,
          bottom: 24,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildControlButton(
                icon: Icons.add,
                onTap: () {
                  setState(() {
                    _zoomLevel = (_zoomLevel + 0.15).clamp(0.7, 1.8);
                  });
                },
              ),
              const SizedBox(height: 8),
              _buildControlButton(
                icon: Icons.remove,
                onTap: () {
                  setState(() {
                    _zoomLevel = (_zoomLevel - 0.15).clamp(0.7, 1.8);
                  });
                },
              ),
              const SizedBox(height: 8),
              _buildControlButton(
                icon: Icons.my_location,
                color: const Color(0xFFFFC107),
                iconColor: Colors.black,
                onTap: () {
                  setState(() {
                    _zoomLevel = 1.0;
                  });
                  widget.onRecenter?.call();
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required VoidCallback onTap,
    Color color = Colors.white,
    Color iconColor = const Color(0xFF333333),
  }) {
    return Container(
      height: 42,
      width: 42,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: IconButton(
        icon: Icon(icon, size: 20, color: iconColor),
        onPressed: onTap,
        padding: EdgeInsets.zero,
      ),
    );
  }
}

class _MapPainter extends CustomPainter {
  final LocationPoint? pickup;
  final LocationPoint? destination;
  final double? driverProgress;
  final bool showRoute;
  final double pulseValue;
  final double zoom;

  _MapPainter({
    required this.pickup,
    required this.destination,
    required this.driverProgress,
    required this.showRoute,
    required this.pulseValue,
    required this.zoom,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;

    // 1. Draw Google Maps-like clean background
    final Paint bgPaint = Paint()..color = const Color(0xFFF3F2EE);
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), bgPaint);

    // 2. Draw Park / River blocks
    final Paint parkPaint = Paint()..color = const Color(0xFFE5EFDB);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.05, h * 0.12, w * 0.35, h * 0.18),
        const Radius.circular(16),
      ),
      parkPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.65, h * 0.68, w * 0.3, h * 0.22),
        const Radius.circular(16),
      ),
      parkPaint,
    );

    final Paint waterPaint = Paint()
      ..color = const Color(0xFFCCE4FF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14 * zoom
      ..strokeCap = StrokeCap.round;

    final Path waterPath = Path();
    waterPath.moveTo(0, h * 0.88);
    waterPath.quadraticBezierTo(w * 0.45, h * 0.82, w, h * 0.95);
    canvas.drawPath(waterPath, waterPaint);

    // 3. Draw Road Network
    final Paint majorRoad = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 18 * zoom;

    final Paint minorRoad = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10 * zoom;

    final Paint roadBorder = Paint()
      ..color = const Color(0xFFE2DFD6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 20 * zoom;

    // Secondary roads
    final List<Path> roads = [
      Path()
        ..moveTo(0, h * 0.35)
        ..lineTo(w, h * 0.38),
      Path()
        ..moveTo(0, h * 0.62)
        ..lineTo(w, h * 0.58),
      Path()
        ..moveTo(w * 0.28, 0)
        ..lineTo(w * 0.32, h),
      Path()
        ..moveTo(w * 0.72, 0)
        ..lineTo(w * 0.68, h),
      Path()
        ..moveTo(w * 0.1, h * 0.1)
        ..quadraticBezierTo(w * 0.5, h * 0.45, w * 0.9, h * 0.3),
    ];

    for (var r in roads) {
      canvas.drawPath(r, roadBorder);
      canvas.drawPath(r, minorRoad);
    }

    // Main Avenue
    final Path mainAvenue = Path()
      ..moveTo(0, h * 0.5)
      ..cubicTo(w * 0.3, h * 0.45, w * 0.65, h * 0.55, w, h * 0.48);
    canvas.drawPath(mainAvenue, roadBorder);
    canvas.drawPath(mainAvenue, majorRoad);

    // Calculate map anchor points
    final Offset pPoint = Offset(w * 0.32, h * 0.58);
    final Offset dPoint = Offset(w * 0.72, h * 0.28);

    // 4. Draw Taxi Route (Polyline)
    if (showRoute) {
      final Path routePath = Path();
      routePath.moveTo(pPoint.dx, pPoint.dy);
      routePath.cubicTo(
        w * 0.45,
        h * 0.58,
        w * 0.52,
        h * 0.35,
        dPoint.dx,
        dPoint.dy,
      );

      // Route Outer Glow / Shadow
      final Paint routeGlow = Paint()
        ..color = const Color(0xFFFFC107).withValues(alpha: 0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 10 * zoom
        ..strokeCap = StrokeCap.round;
      canvas.drawPath(routePath, routeGlow);

      // Route Main Line (Taxi Yellow)
      final Paint routeLine = Paint()
        ..color = const Color(0xFFFFB300)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5 * zoom
        ..strokeCap = StrokeCap.round;
      canvas.drawPath(routePath, routeLine);

      // Route dashed overlay
      final Paint routeDash = Paint()
        ..color = const Color(0xFF202020)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5 * zoom
        ..strokeCap = StrokeCap.round;
      canvas.drawPath(routePath, routeDash);

      // 5. Draw Animated Driver Cab Position if tracking
      if (driverProgress != null) {
        final double t = driverProgress!.clamp(0.0, 1.0);
        // Interpolate along route
        final Offset cabPos = Offset(
          pPoint.dx + (dPoint.dx - pPoint.dx) * t,
          pPoint.dy + (dPoint.dy - pPoint.dy) * t,
        );
        _drawCabIcon(canvas, cabPos, zoom);
      }
    }

    // 6. Draw Pickup Marker (Customer GPS pin)
    _drawPickupMarker(canvas, pPoint, pulseValue, zoom);

    // 7. Draw Destination Marker (Destination Flag / Pin)
    if (destination != null) {
      _drawDestinationMarker(canvas, dPoint, zoom);
    }
  }

  void _drawPickupMarker(
      Canvas canvas, Offset point, double pulse, double zoom) {
    // Pulse Ring
    final Paint pulsePaint = Paint()
      ..color = const Color(0xFFFFC107).withValues(alpha: (1.0 - pulse) * 0.5)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(point, (12 + (pulse * 18)) * zoom, pulsePaint);

    // Outer Circle
    final Paint outerPaint = Paint()
      ..color = Colors.black
      ..style = PaintingStyle.fill;
    canvas.drawCircle(point, 9 * zoom, outerPaint);

    // Core Indicator
    final Paint innerPaint = Paint()
      ..color = const Color(0xFFFFC107)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(point, 6 * zoom, innerPaint);

    // Center white dot
    final Paint centerDot = Paint()..color = Colors.white;
    canvas.drawCircle(point, 2.5 * zoom, centerDot);
  }

  void _drawDestinationMarker(Canvas canvas, Offset point, double zoom) {
    final double radius = 14 * zoom;

    // Pin Shadow
    final Paint shadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.25)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    canvas.drawCircle(point.translate(0, 3), radius, shadowPaint);

    // Pin Body (Dark with Yellow Accent)
    final Paint pinPaint = Paint()..color = const Color(0xFF202020);
    canvas.drawCircle(point, radius, pinPaint);

    final Paint borderPaint = Paint()
      ..color = const Color(0xFFFFC107)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5 * zoom;
    canvas.drawCircle(point, radius, borderPaint);

    // Inner icon dot
    final Paint dotPaint = Paint()..color = const Color(0xFFFFC107);
    canvas.drawCircle(point, 4 * zoom, dotPaint);
  }

  void _drawCabIcon(Canvas canvas, Offset point, double zoom) {
    final double size = 26 * zoom;

    // Cab Drop Shadow
    final Paint shadow = Paint()
      ..color = Colors.black.withValues(alpha: 0.3)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);
    canvas.drawCircle(point.translate(0, 4), size * 0.7, shadow);

    // Cab Badge Circle
    final Paint cabBg = Paint()..color = const Color(0xFFFFC107);
    canvas.drawCircle(point, size * 0.75, cabBg);

    final Paint cabBorder = Paint()
      ..color = const Color(0xFF202020)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2 * zoom;
    canvas.drawCircle(point, size * 0.75, cabBorder);

    // Cab Body Representation (Black roof)
    final Paint roofPaint = Paint()..color = const Color(0xFF202020);
    final Rect cabRect = Rect.fromCenter(
      center: point,
      width: size * 0.65,
      height: size * 0.42,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(cabRect, Radius.circular(3 * zoom)),
      roofPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _MapPainter oldDelegate) {
    return oldDelegate.pulseValue != pulseValue ||
        oldDelegate.driverProgress != driverProgress ||
        oldDelegate.zoom != zoom ||
        oldDelegate.destination != destination;
  }
}
