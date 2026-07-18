import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_compass/flutter_compass.dart';
import '../services/location_service.dart';

class CompassView extends StatefulWidget {
  const CompassView({super.key});

  @override
  State<CompassView> createState() => _CompassViewState();
}

class _CompassViewState extends State<CompassView> {
  final LocationService _locationService = LocationService();
  
  double _latitude = LocationService.defaultLat;
  double _longitude = LocationService.defaultLng;
  double _heading = 0.0;
  String _address = 'Locating position...';
  bool _loading = true;
  bool _compassAvailable = false;
  
  StreamSubscription<Position>? _positionStreamSub;
  StreamSubscription<CompassEvent>? _compassStreamSub;
  Timer? _compassCheckTimer;

  @override
  void initState() {
    super.initState();
    _startTrackingGPS();
    _startTrackingCompass();
  }

  Future<void> _startTrackingGPS() async {
    try {
      final pos = await _locationService.getCurrentPosition();
      if (pos != null) {
        if (mounted) {
          setState(() {
            _latitude = pos.latitude;
            _longitude = pos.longitude;
          });
        }
        
        final addr = await _locationService.getAddressFromLatLng(pos.latitude, pos.longitude);
        if (mounted) {
          setState(() {
            _address = addr;
            _loading = false;
          });
        }
      } else {
        if (mounted) {
          setState(() {
            _address = 'GPS location unavailable. Please check settings.';
            _loading = false;
          });
        }
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _address = 'GPS location unavailable.';
          _loading = false;
        });
      }
    }

    // Subscribe to position updates for real-time coordinates
    const LocationSettings settings = LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 5,
    );
    try {
      _positionStreamSub = Geolocator.getPositionStream(locationSettings: settings).listen(
        (Position pos) async {
          final addr = await _locationService.getAddressFromLatLng(pos.latitude, pos.longitude);
          if (mounted) {
            setState(() {
              _latitude = pos.latitude;
              _longitude = pos.longitude;
              _address = addr;
            });
          }
        },
        onError: (_) {},
      );
    } catch (_) {}
  }

  void _startTrackingCompass() {
    try {
      final compassStream = FlutterCompass.events;
      if (compassStream != null) {
        _compassStreamSub = compassStream.listen((event) {
          if (event.heading != null) {
            if (mounted) {
              setState(() {
                _heading = event.heading!;
                _compassAvailable = true;
              });
            }
          }
        }, onError: (_) {
          if (mounted) {
            setState(() {
              _compassAvailable = false;
            });
          }
        });
      } else {
        if (mounted) {
          setState(() {
            _compassAvailable = false;
          });
        }
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _compassAvailable = false;
        });
      }
    }

    // Timer to detect if no events are received within 2 seconds (e.g. desktop browsers)
    _compassCheckTimer = Timer(const Duration(seconds: 2), () {
      if (mounted && !_compassAvailable) {
        setState(() {
          _compassAvailable = false;
        });
      }
    });
  }

  void _copyGpsDetails() {
    final text = 'GPS Coordinates: $_latitude, $_longitude\nAddress: $_address';
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('GPS coordinates and address copied!'),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  void dispose() {
    _positionStreamSub?.cancel();
    _compassStreamSub?.cancel();
    _compassCheckTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24.0),
        border: Border.all(color: const Color(0xFFF1F5F9), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withOpacity(0.03),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'GPS & COMPASS',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF64748B),
                  letterSpacing: 0.5,
                ),
              ),
              IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                icon: const Icon(Icons.content_copy_rounded, size: 18, color: Color(0xFF2563EB)),
                onPressed: _copyGpsDetails,
              ),
            ],
          ),
          const SizedBox(height: 16.0),
          Row(
            children: [
              // Compass Dial
              SizedBox(
                width: 100,
                height: 100,
                child: CustomPaint(
                  painter: CompassDialPainter(heading: _compassAvailable ? _heading : 0.0),
                ),
              ),
              const SizedBox(width: 20.0),
              // Coordinates Display
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildCoordinateRow('Latitude', _latitude.toStringAsFixed(6)),
                    const SizedBox(height: 8.0),
                    _buildCoordinateRow('Longitude', _longitude.toStringAsFixed(6)),
                    const SizedBox(height: 8.0),
                    Row(
                      children: [
                        const Icon(Icons.compass_calibration_rounded, size: 14, color: Color(0xFFEF4444)),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            _compassAvailable
                                ? 'Heading: ${_heading.toStringAsFixed(0)}°'
                                : 'Compass unavailable on this device',
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFEF4444),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16.0),
          const Divider(color: Color(0xFFF1F5F9), height: 1),
          const SizedBox(height: 14.0),
          // Address Display
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.location_on_rounded, size: 18, color: Color(0xFF2563EB)),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'CURRENT ADDRESS',
                      style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Color(0xFF64748B)),
                    ),
                    const SizedBox(height: 4),
                    _loading
                        ? const SizedBox(
                            width: 100,
                            height: 12,
                            child: LinearProgressIndicator(
                              backgroundColor: Color(0xFFF1F5F9),
                              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF2563EB)),
                            ),
                          )
                        : Text(
                            _address,
                            style: const TextStyle(
                              fontSize: 13,
                              color: Color(0xFF1E293B),
                              fontWeight: FontWeight.w600,
                              height: 1.35,
                            ),
                          ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCoordinateRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF64748B)),
        ),
        Text(
          value,
          style: const TextStyle(fontSize: 12, fontFamily: 'monospace', fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
        ),
      ],
    );
  }
}

class CompassDialPainter extends CustomPainter {
  final double heading;

  CompassDialPainter({required this.heading});

  @override
  void paint(Canvas canvas, Size size) {
    final double radius = size.width / 2;
    final Offset center = Offset(radius, radius);

    final Paint borderPaint = Paint()
      ..color = const Color(0xFFE2E8F0)
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;
    canvas.drawCircle(center, radius - 2, borderPaint);

    final Paint fillPaint = Paint()
      ..color = const Color(0xFFF8FAFC)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius - 4, fillPaint);

    // Save state before rotation
    canvas.save();
    canvas.translate(radius, radius);
    canvas.rotate(-heading * pi / 180);
    canvas.translate(-radius, -radius);

    // Draw Cardinal Letters
    _drawText(canvas, center, 'N', const Offset(0, -32), const Color(0xFFEF4444), true);
    _drawText(canvas, center, 'S', const Offset(0, 32), const Color(0xFF64748B), true);
    _drawText(canvas, center, 'E', const Offset(32, 0), const Color(0xFF64748B), true);
    _drawText(canvas, center, 'W', const Offset(-32, 0), const Color(0xFF64748B), true);

    // Minor ticks
    final Paint tickPaint = Paint()
      ..color = const Color(0xFFCBD5E1)
      ..strokeWidth = 1.0;
    for (int i = 0; i < 360; i += 30) {
      if (i % 90 == 0) continue;
      final double angle = i * pi / 180;
      final Offset start = Offset(radius + (radius - 12) * cos(angle), radius + (radius - 12) * sin(angle));
      final Offset end = Offset(radius + (radius - 6) * cos(angle), radius + (radius - 6) * sin(angle));
      canvas.drawLine(start, end, tickPaint);
    }

    canvas.restore();

    // Draw Red Indicator Needle pointing static UP
    final Paint needleRedPaint = Paint()
      ..color = Colors.red
      ..style = PaintingStyle.fill;
    final Path northNeedle = Path()
      ..moveTo(radius - 4, radius)
      ..lineTo(radius + 4, radius)
      ..lineTo(radius, 14)
      ..close();
    canvas.drawPath(northNeedle, needleRedPaint);

    final Paint needleSlatePaint = Paint()
      ..color = const Color(0xFF64748B)
      ..style = PaintingStyle.fill;
    final Path southNeedle = Path()
      ..moveTo(radius - 4, radius)
      ..lineTo(radius + 4, radius)
      ..lineTo(radius, radius * 2 - 14)
      ..close();
    canvas.drawPath(southNeedle, needleSlatePaint);

    // Center Cap
    canvas.drawCircle(center, 4.0, Paint()..color = Colors.white);
    canvas.drawCircle(center, 4.0, Paint()..color = const Color(0xFF1E293B)..strokeWidth = 1.5..style = PaintingStyle.stroke);
  }

  void _drawText(Canvas canvas, Offset center, String text, Offset offset, Color color, bool bold) {
    final textPainter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: bold ? 12.0 : 10.0,
          fontWeight: bold ? FontWeight.w900 : FontWeight.w700,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(center.dx + offset.dx - textPainter.width / 2, center.dy + offset.dy - textPainter.height / 2),
    );
  }

  @override
  bool shouldRepaint(covariant CompassDialPainter oldDelegate) {
    return oldDelegate.heading != heading;
  }
}
