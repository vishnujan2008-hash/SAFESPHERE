import 'dart:async';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:share_plus/share_plus.dart';
import '../services/location_service.dart';
import '../widgets/interactive_map.dart';
import '../widgets/custom_card.dart';
import '../widgets/shimmer_loading.dart';

class NearbyScreen extends StatefulWidget {
  const NearbyScreen({super.key});

  @override
  State<NearbyScreen> createState() => _NearbyScreenState();
}

class _NearbyScreenState extends State<NearbyScreen> {
  final LocationService _locationService = LocationService();
  
  bool _isMapMode = false;
  bool _loading = true;
  LocationPermission? _permissionStatus;
  Position? _currentPosition;
  List<NearbyPlace> _places = [];
  String _errorMessage = '';
  StreamSubscription<Position>? _positionSubscription;

  @override
  void dispose() {
    _positionSubscription?.cancel();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _checkPermissionsAndGetLocation();
  }

  Future<void> _checkPermissionsAndGetLocation() async {
    setState(() {
      _loading = true;
      _errorMessage = '';
    });

    try {
      final permission = await Geolocator.checkPermission();
      setState(() {
        _permissionStatus = permission;
      });

      if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
        setState(() {
          _loading = false;
        });
        return;
      }

      await _fetchLocationAndPlaces();
    } catch (e) {
      setState(() {
        _loading = false;
        _errorMessage = 'Failed to load location permissions. Please check device settings.';
      });
    }
  }

  Future<void> _requestLocationPermission() async {
    setState(() {
      _loading = true;
    });

    try {
      final permission = await Geolocator.requestPermission();
      setState(() {
        _permissionStatus = permission;
      });

      if (permission == LocationPermission.whileInUse || permission == LocationPermission.always) {
        await _fetchLocationAndPlaces();
      } else {
        setState(() {
          _loading = false;
        });
      }
    } catch (_) {
      setState(() {
        _loading = false;
        _errorMessage = 'An error occurred while requesting location permissions.';
      });
    }
  }

  Future<void> _fetchLocationAndPlaces() async {
    setState(() {
      _loading = true;
    });
    
    final pos = await _locationService.getCurrentPosition();
    if (pos != null) {
      final nearby = await _locationService.getNearbyPlaces(pos.latitude, pos.longitude);
      if (mounted) {
        setState(() {
          _currentPosition = pos;
          _places = nearby;
          _loading = false;
        });
      }
      
      // Start listening to continuous user movement
      _positionSubscription?.cancel();
      _positionSubscription = _locationService.getPositionStream().listen((newPos) async {
        final newNearby = await _locationService.getNearbyPlaces(newPos.latitude, newPos.longitude);
        if (mounted) {
          setState(() {
            _currentPosition = newPos;
            _places = newNearby;
          });
        }
      });
    } else {
      if (mounted) {
        setState(() {
          _loading = false;
          _errorMessage = 'GPS location could not be loaded. Please check if your device location services are enabled.';
        });
      }
    }
  }

  Future<void> _callPlace(String number) async {
    final cleanNumber = number.split('/').first.trim().replaceAll(RegExp(r'[^\d]'), '');
    final uri = Uri.parse('tel:$cleanNumber');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not place call to $number')),
      );
    }
  }

  Future<void> _navigatePlace(NearbyPlace place) async {
    // Generate a navigation link targeting maps apps
    final String query = Uri.encodeComponent('${place.name}, ${place.address}');
    final appleUrl = Uri.parse('https://maps.apple.com/?q=$query');
    final googleUrl = Uri.parse('https://www.google.com/maps/search/?api=1&query=$query');

    // Launch Google Maps link, falls back to web browser maps naturally
    if (await canLaunchUrl(googleUrl)) {
      await launchUrl(googleUrl, mode: LaunchMode.externalApplication);
    } else if (await canLaunchUrl(appleUrl)) {
      await launchUrl(appleUrl, mode: LaunchMode.externalApplication);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not launch system maps')),
      );
    }
  }

  void _shareLocation(NearbyPlace place) {
    final link = 'https://www.google.com/maps/search/?api=1&query=${place.latitude},${place.longitude}';
    Share.share('Emergency Service Location: ${place.name}\nAddress: ${place.address}\nNavigate: $link');
  }

  @override
  Widget build(BuildContext context) {
    final Color primaryColor = const Color(0xFF2563EB); // Primary Blue
    
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Nearby Services',
          style: TextStyle(color: Color(0xFF1E293B), fontWeight: FontWeight.w800, fontSize: 18),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Color(0xFF1E293B), size: 20),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          if (_permissionStatus == LocationPermission.whileInUse || _permissionStatus == LocationPermission.always)
            IconButton(
              icon: Icon(_isMapMode ? Icons.view_list_rounded : Icons.map_rounded, color: primaryColor),
              onPressed: () {
                setState(() {
                  _isMapMode = !_isMapMode;
                });
              },
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(child: ShimmerCardList(count: 3));
    }

    if (_errorMessage.isNotEmpty) {
      return Center(child: Text(_errorMessage));
    }

    // Permission screens
    if (_permissionStatus == LocationPermission.denied) {
      return _buildPermissionRequestWidget(
        title: 'Location Access Needed',
        desc: 'SafeSphere needs your GPS location to automatically map and sort the nearest hospitals, police stations, and fire services.',
        buttonText: 'Grant Access',
        onTap: _requestLocationPermission,
      );
    }

    if (_permissionStatus == LocationPermission.deniedForever) {
      return _buildPermissionRequestWidget(
        title: 'Location Permissions Blocked',
        desc: 'SafeSphere cannot scan for nearby hospitals or police stations because location permissions are permanently disabled. Please go to system settings and grant location access manually.',
        buttonText: 'Open App Settings',
        onTap: () => Geolocator.openAppSettings(),
      );
    }

    // Granted screens
    if (_places.isEmpty) {
      return const Center(child: Text('No emergency services found nearby.'));
    }

    if (_isMapMode) {
      return InteractiveMap(
        places: _places,
        userLat: _currentPosition?.latitude ?? LocationService.defaultLat,
        userLng: _currentPosition?.longitude ?? LocationService.defaultLng,
        onPlaceSelected: (place) {
          _showPlaceDetailBottomSheet(place);
        },
      );
    }

    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      itemCount: _places.length,
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      itemBuilder: (context, index) {
        return _buildPlaceCard(_places[index]);
      },
    );
  }

  Widget _buildPermissionRequestWidget({
    required String title,
    required String desc,
    required String buttonText,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.all(28.0),
      child: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFF2563EB).withOpacity(0.06),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.my_location_rounded, size: 48, color: Color(0xFF2563EB)),
              ),
              const SizedBox(height: 24.0),
              Text(
                title,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Color(0xFF1E293B)),
              ),
              const SizedBox(height: 8.0),
              Text(
                desc,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 14, color: Color(0xFF64748B), height: 1.45, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 32.0),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: onTap,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2563EB),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: Text(buttonText, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPlaceCard(NearbyPlace place) {
    // Get colors matching categories
    Color typeColor = const Color(0xFF64748B);
    IconData typeIcon = Icons.location_on_rounded;
    if (place.type.contains('Hospital') || place.type.contains('Trauma')) {
      typeColor = const Color(0xFFEF4444);
      typeIcon = Icons.local_hospital_rounded;
    } else if (place.type.contains('Police')) {
      typeColor = const Color(0xFF2563EB);
      typeIcon = Icons.security_rounded;
    } else if (place.type.contains('Fire')) {
      typeColor = const Color(0xFFF59E0B);
      typeIcon = Icons.local_fire_department_rounded;
    } else if (place.type.contains('Pharmacy') || place.type.contains('Blood')) {
      typeColor = const Color(0xFF06B6D4);
      typeIcon = Icons.medical_services_rounded;
    }

    return CustomCard(
      padding: const EdgeInsets.all(18.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: typeColor.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(typeIcon, color: typeColor, size: 20),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      place.name,
                      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: Color(0xFF1E293B)),
                    ),
                    const SizedBox(height: 4.0),
                    Row(
                      children: [
                        const Icon(Icons.directions_walk_rounded, size: 14, color: Color(0xFF64748B)),
                        const SizedBox(width: 2.0),
                        Text(
                          '${place.distance} km away • Est: ${place.travelTime}',
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF64748B)),
                        ),
                        const SizedBox(width: 8.0),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.amber.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.star_rounded, size: 10, color: Colors.amber),
                              const SizedBox(width: 2),
                              Text(
                                place.rating.toString(),
                                style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: Colors.amber),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12.0),
          Text(
            place.address,
            style: const TextStyle(fontSize: 13, color: Color(0xFF475569), fontWeight: FontWeight.w500, height: 1.35),
          ),
          const SizedBox(height: 16.0),
          Row(
            children: [
              if (place.phone != null)
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _callPlace(place.phone!),
                    icon: const Icon(Icons.call_rounded, size: 14),
                    label: const Text('Call'),
                    style: ElevatedButton.styleFrom(
                      foregroundColor: Colors.white,
                      backgroundColor: const Color(0xFF2563EB),
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
                    ),
                  ),
                ),
              if (place.phone != null) const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _navigatePlace(place),
                  icon: const Icon(Icons.navigation_rounded, size: 14),
                  label: const Text('Navigate'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF2563EB),
                    side: const BorderSide(color: Color(0xFFD9F1FF), width: 1.5),
                    backgroundColor: const Color(0xFFF0F9FF),
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                icon: const Icon(Icons.share_rounded, size: 16),
                color: const Color(0xFF64748B),
                style: IconButton.styleFrom(
                  backgroundColor: const Color(0xFFF8FAFC),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                    side: const BorderSide(color: Color(0xFFE2E8F0)),
                  ),
                  padding: const EdgeInsets.all(8),
                ),
                onPressed: () => _shareLocation(place),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showPlaceDetailBottomSheet(NearbyPlace place) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(32.0),
              topRight: Radius.circular(32.0),
            ),
          ),
          padding: const EdgeInsets.fromLTRB(20.0, 16.0, 20.0, 32.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 5,
                  decoration: BoxDecoration(color: const Color(0xFFE2E8F0), borderRadius: BorderRadius.circular(10)),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                place.name,
                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: Color(0xFF1E293B)),
              ),
              const SizedBox(height: 6.0),
              Text(
                '${place.type} • ${place.distance} km away • ${place.travelTime}',
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF64748B)),
              ),
              const SizedBox(height: 12.0),
              Text(
                place.address,
                style: const TextStyle(fontSize: 13, color: Color(0xFF475569), fontWeight: FontWeight.w600, height: 1.35),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  if (place.phone != null)
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.pop(context);
                          _callPlace(place.phone!);
                        },
                        icon: const Icon(Icons.call_rounded, size: 14),
                        label: const Text('Call'),
                        style: ElevatedButton.styleFrom(
                          foregroundColor: Colors.white,
                          backgroundColor: const Color(0xFF2563EB),
                          elevation: 0,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                        ),
                      ),
                    ),
                  if (place.phone != null) const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        _navigatePlace(place);
                      },
                      icon: const Icon(Icons.navigation_rounded, size: 14),
                      label: const Text('Navigate'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF2563EB),
                        side: const BorderSide(color: Color(0xFFD9F1FF), width: 1.5),
                        backgroundColor: const Color(0xFFF0F9FF),
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
