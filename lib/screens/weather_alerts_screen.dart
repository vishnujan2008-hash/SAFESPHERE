import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:geolocator/geolocator.dart';
import '../services/location_service.dart';
import '../services/localization_service.dart';
import '../widgets/custom_card.dart';
import '../widgets/shimmer_loading.dart';

class WeatherAlertsScreen extends StatefulWidget {
  const WeatherAlertsScreen({super.key});

  @override
  State<WeatherAlertsScreen> createState() => _WeatherAlertsScreenState();
}

class _WeatherAlertsScreenState extends State<WeatherAlertsScreen> {
  final LocationService _locationService = LocationService();
  final LocalizationService _loc = LocalizationService();

  bool _loading = true;
  String _errorMessage = '';
  List<Map<String, dynamic>> _alerts = [];
  String _resolvedAddress = '';

  @override
  void initState() {
    super.initState();
    _fetchLiveAlerts();
  }

  Future<void> _fetchLiveAlerts() async {
    setState(() {
      _loading = true;
      _errorMessage = '';
      _alerts = [];
    });

    try {
      final pos = await _locationService.getCurrentPosition();
      if (pos == null) {
        setState(() {
          _loading = false;
          _errorMessage = _loc.translate('gps_not_loaded');
        });
        return;
      }

      // Reverse geocode to know the country/city name for filters
      final address = await _locationService.getAddressFromLatLng(pos.latitude, pos.longitude);
      _resolvedAddress = address;

      final List<Map<String, dynamic>> fetchedAlerts = [];

      // 1. Query UN/EC GDACS GeoJSON feed for global disasters
      try {
        final gdacsUrl = Uri.parse('https://www.gdacs.org/xml/gdacs.geojson');
        final response = await http.get(gdacsUrl).timeout(const Duration(seconds: 5));
        if (response.statusCode == 200) {
          final data = json.decode(response.body);
          final features = data['features'] as List<dynamic>? ?? [];

          for (var feature in features) {
            final props = feature['properties'] as Map<String, dynamic>? ?? {};
            final geom = feature['geometry'] as Map<String, dynamic>? ?? {};
            final coords = geom['coordinates'] as List<dynamic>? ?? [];

            if (coords.length >= 2) {
              final double eventLng = (coords[0] as num).toDouble();
              final double eventLat = (coords[1] as num).toDouble();

              // Calculate distance to the disaster center
              final double distanceInMeters = Geolocator.distanceBetween(
                pos.latitude,
                pos.longitude,
                eventLat,
                eventLng,
              );
              final double distanceInKm = distanceInMeters / 1000;

              final country = props['country']?.toString() ?? '';
              final eventName = props['eventname']?.toString() ?? 'Natural Disaster';
              final eventType = props['eventtype']?.toString() ?? '';
              final severity = props['severity']?.toString() ?? 'Green';
              final description = props['description']?.toString() ?? '';

              // Filter alerts within 500km OR matching country name in geocoded location
              final bool matchesCountry = country.isNotEmpty &&
                  address.toLowerCase().contains(country.toLowerCase());

              if (distanceInKm < 500 || matchesCountry) {
                Color color = const Color(0xFF3B82F6); // Blue for Green
                String severityLabel = 'Watch';
                
                if (severity.toLowerCase() == 'red') {
                  color = const Color(0xFFEF4444);
                  severityLabel = 'Critical';
                } else if (severity.toLowerCase() == 'orange') {
                  color = const Color(0xFFF59E0B);
                  severityLabel = 'Warning';
                }

                String action = 'Monitor local news broadcasts. Keep emergency food, water, and power banks ready. Follow instructions from local emergency management authorities.';
                if (eventType.toLowerCase() == 'eq') {
                  action = 'DROP, COVER, and HOLD ON! Protect your head. If indoors, stay inside. If outdoors, move to an open area away from power lines and buildings.';
                } else if (eventType.toLowerCase() == 'fl') {
                  action = 'Move to higher ground immediately. Avoid walking or driving through flood waters. Secure your home and keep fresh water supplies ready.';
                } else if (eventType.toLowerCase() == 'tc') {
                  action = 'Stay indoors in a safe room away from windows. Keep your emergency kit with food, water, and flashlight close. Secure loose outdoor objects.';
                }

                fetchedAlerts.add({
                  'title': '$severityLabel Alert: $eventName ($eventType)',
                  'type': eventType.toUpperCase(),
                  'severity': severityLabel,
                  'desc': description.isNotEmpty ? description : 'Active natural disaster detected within range.',
                  'action': action,
                  'source': 'Global Disaster Alert System (GDACS)',
                  'date': props['pubdate'] != null
                      ? props['pubdate'].toString().replaceAll('T', ' ').split('.').first
                      : 'Active',
                  'color': color,
                });
              }
            }
          }
        }
      } catch (_) {}

      // 2. Query Open-Meteo Weather Forecast for extreme weather warning codes
      try {
        final weatherUrl = Uri.parse(
            'https://api.open-meteo.com/v1/forecast?latitude=${pos.latitude}&longitude=${pos.longitude}&current=weather_code&timezone=auto');
        final response = await http.get(weatherUrl).timeout(const Duration(seconds: 4));
        if (response.statusCode == 200) {
          final wData = json.decode(response.body);
          final current = wData['current'] as Map<String, dynamic>?;
          if (current != null) {
            final int wCode = current['weather_code'] as int? ?? 0;

            // Danger WMO codes mapping:
            // 95, 96, 99: Thunderstorms
            // 82: Violent rain showers
            // 65: Heavy rain
            // 75: Heavy snow
            if (wCode == 95 || wCode == 96 || wCode == 99) {
              fetchedAlerts.add({
                'title': 'Weather Advisory: Active Thunderstorm & Lightning Danger',
                'type': 'Lightning / Convective',
                'severity': 'Advisory',
                'desc': 'Local meteorological code ($wCode) reports active thunderstorm cells forming. Strong wind gusts and high-density lightning strikes are expected.',
                'action': 'Stay indoors. Disconnect electrical appliances. Avoid metal poles, open fields, and standing under tall trees.',
                'source': 'Open-Meteo Meteorological Service',
                'date': 'Now',
                'color': const Color(0xFFF59E0B),
              });
            } else if (wCode == 82) {
              fetchedAlerts.add({
                'title': 'Yellow Watch: Violent Rain Showers',
                'type': 'Weather / Flash Flood',
                'severity': 'Watch',
                'desc': 'Violent rain showers ($wCode) detected at your location. Rapid runoff may trigger flash flooding in low-lying sectors.',
                'action': 'Stay away from drains, storm channels, and river banks. Move to higher floors if water levels rise.',
                'source': 'Open-Meteo Meteorological Service',
                'date': 'Now',
                'color': const Color(0xFF3B82F6),
              });
            } else if (wCode == 65) {
              fetchedAlerts.add({
                'title': 'Yellow Alert: Heavy Rainfall Warning',
                'type': 'Weather / Rain',
                'severity': 'Warning',
                'desc': 'Continuous heavy rain is falling. High risk of localized road waterlogging and severe visibility restrictions.',
                'action': 'Avoid driving or wading through waterlogged streets. Verify local drainage channels.',
                'source': 'Open-Meteo Meteorological Service',
                'date': 'Now',
                'color': const Color(0xFFF59E0B),
              });
            } else if (wCode == 75) {
              fetchedAlerts.add({
                'title': 'Orange Warning: Heavy Snowfall Alert',
                'type': 'Weather / Snow',
                'severity': 'Warning',
                'desc': 'Heavy snow accumulation is occurring. Extremely low temperatures and icy streets might make transport dangerous.',
                'action': 'Limit outdoor travel. Dress in warm layers. Check heating facilities and emergency fuel.',
                'source': 'Open-Meteo Meteorological Service',
                'date': 'Now',
                'color': const Color(0xFFF59E0B),
              });
            }
          }
        }
      } catch (_) {}

      if (mounted) {
        setState(() {
          _alerts = fetchedAlerts;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _loading = false;
          _errorMessage = 'An error occurred while loading live disaster bulletins.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: Text(
          _loc.translate('weather_alerts'),
          style: const TextStyle(color: Color(0xFF1E293B), fontWeight: FontWeight.w800, fontSize: 18),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Color(0xFF1E293B), size: 20),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: Color(0xFF2563EB)),
            onPressed: _fetchLiveAlerts,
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
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(28.0),
          child: Text(
            _errorMessage,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xFFEF4444), fontWeight: FontWeight.w600, fontSize: 14),
          ),
        ),
      );
    }

    if (_alerts.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(32.0),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFF22C55E).withOpacity(0.06),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.gpp_good_rounded, size: 48, color: Color(0xFF22C55E)),
              ),
              const SizedBox(height: 24.0),
              Text(
                _loc.translate('no_alerts'),
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 14, color: Color(0xFF64748B), height: 1.45, fontWeight: FontWeight.w600),
              ),
              if (_resolvedAddress.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  'Location: $_resolvedAddress',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8), fontWeight: FontWeight.w500),
                ),
              ],
            ],
          ),
        ),
      );
    }

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Live banner
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: Color(0xFFEF4444),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                const Text(
                  'LIVE BULLETINS FOR YOUR REGION',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF475569),
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Warnings list
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _alerts.length,
            itemBuilder: (context, index) {
              final alert = _alerts[index];
              final color = alert['color'] as Color;

              return CustomCard(
                border: Border.all(color: color.withOpacity(0.2), width: 1.5),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: color.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            alert['severity'].toString().toUpperCase(),
                            style: TextStyle(color: color, fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 0.5),
                          ),
                        ),
                        Text(
                          alert['date'].toString(),
                          style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8), fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      alert['title'].toString(),
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: Color(0xFF1E293B), height: 1.25),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      alert['desc'].toString(),
                      style: const TextStyle(fontSize: 13, color: Color(0xFF475569), height: 1.4, fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFF1F5F9)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'SAFETY INSTRUCTION',
                            style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: Color(0xFF64748B), letterSpacing: 0.5),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            alert['action'].toString(),
                            style: const TextStyle(fontSize: 12.5, color: Color(0xFF1E293B), fontWeight: FontWeight.w600, height: 1.4),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const Icon(Icons.source_rounded, size: 12, color: Color(0xFF94A3B8)),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            'Source: ' + alert['source'].toString(),
                            style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8), fontWeight: FontWeight.w600),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
