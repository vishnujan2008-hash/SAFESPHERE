import 'dart:math';
import 'package:flutter/material.dart';
import '../services/location_service.dart';

class InteractiveMap extends StatefulWidget {
  final List<NearbyPlace> places;
  final double userLat;
  final double userLng;
  final ValueChanged<NearbyPlace>? onPlaceSelected;

  const InteractiveMap({
    super.key,
    required this.places,
    required this.userLat,
    required this.userLng,
    this.onPlaceSelected,
  });

  @override
  State<InteractiveMap> createState() => _InteractiveMapState();
}

class _InteractiveMapState extends State<InteractiveMap> with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;
  NearbyPlace? _selectedPlace;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Map dimensions coordinates to canvas scale (centered on user)
    // We map a 10km x 10km grid (~0.09 degrees lat/lng) to a 1000x1000 virtual box.
    const double mapRange = 0.08; 

    return Stack(
      children: [
        // The Interactive Map Canvas
        InteractiveViewer(
          maxScale: 4.0,
          minScale: 0.5,
          boundaryMargin: const EdgeInsets.all(500),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final double size = max(constraints.maxWidth, constraints.maxHeight) * 2;
              
              return GestureDetector(
                onTapUp: (details) {
                  // Find if user tapped near any marker
                  final RenderBox box = context.findRenderObject() as RenderBox;
                  final localPos = details.localPosition;
                  
                  NearbyPlace? tappedPlace;
                  double minDistance = 30.0; // hit box radius in logical pixels

                  for (final place in widget.places) {
                    final double dx = size / 2 + ((place.longitude - widget.userLng) / mapRange) * size;
                    final double dy = size / 2 - ((place.latitude - widget.userLat) / mapRange) * size;
                    final markerPos = Offset(dx, dy);
                    final dist = (localPos - markerPos).distance;
                    if (dist < minDistance) {
                      minDistance = dist;
                      tappedPlace = place;
                    }
                  }

                  if (tappedPlace != null) {
                    setState(() {
                      _selectedPlace = tappedPlace;
                    });
                    if (widget.onPlaceSelected != null) {
                      widget.onPlaceSelected!(tappedPlace);
                    }
                  } else {
                    setState(() {
                      _selectedPlace = null;
                    });
                  }
                },
                child: SizedBox(
                  width: size,
                  height: size,
                  child: AnimatedBuilder(
                    animation: _pulseController,
                    builder: (context, child) {
                      return CustomPaint(
                        painter: MapPainter(
                          places: widget.places,
                          userLat: widget.userLat,
                          userLng: widget.userLng,
                          mapRange: mapRange,
                          pulseValue: _pulseController.value,
                          selectedPlace: _selectedPlace,
                        ),
                      );
                    },
                  ),
                ),
              );
            },
          ),
        ),
        
        // Custom Legend Overlay
        Positioned(
          top: 16,
          right: 16,
          child: Card(
            color: Colors.white.withOpacity(0.95),
            elevation: 3,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildLegendItem(Icons.local_hospital_rounded, Colors.red, 'Hospitals'),
                  _buildLegendItem(Icons.security_rounded, Colors.blue, 'Police'),
                  _buildLegendItem(Icons.local_fire_department_rounded, Colors.orange, 'Fire'),
                  _buildLegendItem(Icons.medical_services_rounded, Colors.cyan, 'Pharmacies'),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLegendItem(IconData icon, Color color, String label) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Icon(icon, color: color, size: 16),
          const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF475569)),
          ),
        ],
      ),
    );
  }
}

class MapPainter extends CustomPainter {
  final List<NearbyPlace> places;
  final double userLat;
  final double userLng;
  final double mapRange;
  final double pulseValue;
  final NearbyPlace? selectedPlace;

  MapPainter({
    required this.places,
    required this.userLat,
    required this.userLng,
    required this.mapRange,
    required this.pulseValue,
    this.selectedPlace,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final double centerX = size.width / 2;
    final double centerY = size.height / 2;

    // Draw Background Grid/Base
    final Paint bgPaint = Paint()..color = const Color(0xFFF1F5F9);
    canvas.drawRect(Offset.zero & size, bgPaint);

    // Draw grid lines
    final Paint gridPaint = Paint()
      ..color = const Color(0xFFE2E8F0)
      ..strokeWidth = 1.0;
    const int gridCount = 20;
    final double gridSpacing = size.width / gridCount;
    for (int i = 0; i <= gridCount; i++) {
      canvas.drawLine(Offset(i * gridSpacing, 0), Offset(i * gridSpacing, size.height), gridPaint);
      canvas.drawLine(Offset(0, i * gridSpacing), Offset(size.width, i * gridSpacing), gridPaint);
    }

    // Draw Parks / Green Zones (Custom generated for visuals)
    final Paint parkPaint = Paint()
      ..color = const Color(0xFFDCFCE7)
      ..style = PaintingStyle.fill;
    final rand = Random(42);
    for (int i = 0; i < 8; i++) {
      final double px = rand.nextDouble() * size.width;
      final double py = rand.nextDouble() * size.height;
      final double radius = 80 + rand.nextDouble() * 120;
      canvas.drawCircle(Offset(px, py), radius, parkPaint);
    }

    // Draw Water Bodies (Lake/River)
    final Paint waterPaint = Paint()
      ..color = const Color(0xFFE0F2FE)
      ..style = PaintingStyle.fill;
    final Path riverPath = Path();
    riverPath.moveTo(0, size.height * 0.2);
    riverPath.quadraticBezierTo(size.width * 0.4, size.height * 0.15, size.width * 0.6, size.height * 0.55);
    riverPath.quadraticBezierTo(size.width * 0.75, size.height * 0.85, size.width, size.height * 0.9);
    riverPath.lineTo(size.width, size.height);
    riverPath.lineTo(size.width * 0.9, size.height);
    riverPath.quadraticBezierTo(size.width * 0.65, size.height * 0.8, size.width * 0.5, size.height * 0.45);
    riverPath.quadraticBezierTo(size.width * 0.35, size.height * 0.1, 0, size.height * 0.1);
    riverPath.close();
    canvas.drawPath(riverPath, waterPaint);

    // Draw Major Roads (Intersections crossing center)
    final Paint roadPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 24.0
      ..style = PaintingStyle.stroke;
    final Paint roadBorderPaint = Paint()
      ..color = const Color(0xFFCBD5E1)
      ..strokeWidth = 26.0
      ..style = PaintingStyle.stroke;

    // Horizontal and vertical crossing lines
    final roadPaths = [
      Path()..moveTo(0, centerY)..lineTo(size.width, centerY),
      Path()..moveTo(centerX, 0)..lineTo(centerX, size.height),
      Path()..moveTo(0, centerY * 0.4)..lineTo(size.width, centerY * 1.6),
    ];

    for (final path in roadPaths) {
      canvas.drawPath(path, roadBorderPaint);
      canvas.drawPath(path, roadPaint);
    }

    // Draw User Location (Pulsing Shield Blue Circle)
    final Paint userPulsePaint = Paint()
      ..color = const Color(0xFF2563EB).withOpacity((1.0 - pulseValue) * 0.4)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(centerX, centerY), 16.0 + pulseValue * 28.0, userPulsePaint);

    final Paint userCorePaint = Paint()
      ..color = const Color(0xFF2563EB)
      ..style = PaintingStyle.fill;
    final Paint userBorderPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 3.0
      ..style = PaintingStyle.stroke;
    canvas.drawCircle(Offset(centerX, centerY), 12.0, userCorePaint);
    canvas.drawCircle(Offset(centerX, centerY), 12.0, userBorderPaint);

    // Draw Place Pins
    for (final place in places) {
      // Map place lat/lng to canvas offset
      final double dx = centerX + ((place.longitude - userLng) / mapRange) * size.width;
      final double dy = centerY - ((place.latitude - userLat) / mapRange) * size.height;
      final placeOffset = Offset(dx, dy);

      // Color coding by safety type
      Color markerColor = const Color(0xFF64748B);
      if (place.type.contains('Hospital') || place.type.contains('Trauma')) {
        markerColor = const Color(0xFFEF4444); // Red
      } else if (place.type.contains('Police')) {
        markerColor = const Color(0xFF2563EB); // Blue
      } else if (place.type.contains('Fire')) {
        markerColor = const Color(0xFFF59E0B); // Orange
      } else if (place.type.contains('Pharmacy') || place.type.contains('Blood')) {
        markerColor = const Color(0xFF06B6D4); // Cyan
      }

      // Draw Marker Selection Highlight Glow
      final bool isSelected = selectedPlace?.name == place.name;
      if (isSelected) {
        final Paint selectionGlow = Paint()
          ..color = markerColor.withOpacity(0.3)
          ..style = PaintingStyle.fill;
        canvas.drawCircle(placeOffset, 24.0, selectionGlow);
      }

      // Draw Marker Pin body
      final Paint pinPaint = Paint()
        ..color = markerColor
        ..style = PaintingStyle.fill;
      canvas.drawCircle(placeOffset, 10.0, pinPaint);

      // White inner ring
      final Paint pinInnerPaint = Paint()
        ..color = Colors.white
        ..style = PaintingStyle.fill;
      canvas.drawCircle(placeOffset, 5.0, pinInnerPaint);

      // Label names (drawn slightly offset to avoid overlapping)
      final textPainter = TextPainter(
        text: TextSpan(
          text: place.name.split(' ').first + ' (' + place.distance.toString() + 'km)',
          style: TextStyle(
            color: const Color(0xFF1E293B),
            fontSize: 10.5,
            fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
            backgroundColor: Colors.white.withOpacity(0.85),
          ),
        ),
        textDirection: TextDirection.ltr,
      );
      textPainter.layout();
      textPainter.paint(canvas, Offset(dx - textPainter.width / 2, dy - 24));
    }
  }

  @override
  bool shouldRepaint(covariant MapPainter oldDelegate) {
    return oldDelegate.pulseValue != pulseValue || oldDelegate.selectedPlace != selectedPlace;
  }
}
