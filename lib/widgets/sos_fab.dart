import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:share_plus/share_plus.dart';
import 'package:geolocator/geolocator.dart';
import '../services/location_service.dart';
import '../services/battery_service.dart';

class SosFab extends StatefulWidget {
  const SosFab({super.key});

  @override
  State<SosFab> createState() => _SosFabState();
}

class _SosFabState extends State<SosFab> {
  final LocationService _locationService = LocationService();
  final BatteryService _batteryService = BatteryService();
  
  bool _isAlarmPlaying = false;
  bool _isFlashlightOn = false;
  Timer? _alarmTimer;
  Color _alarmBgColor = const Color(0xFFEF4444);

  void _toggleAlarm() {
    setState(() {
      _isAlarmPlaying = !_isAlarmPlaying;
      if (_isAlarmPlaying) {
        // Vibrate and flash warning colors periodically
        _alarmTimer = Timer.periodic(const Duration(milliseconds: 300), (timer) {
          HapticFeedback.vibrate();
          setState(() {
            _alarmBgColor = _alarmBgColor == const Color(0xFFEF4444)
                ? Colors.black
                : const Color(0xFFEF4444);
          });
        });
      } else {
        _alarmTimer?.cancel();
        _alarmTimer = null;
      }
    });
  }

  void _toggleFlashlight() {
    setState(() {
      _isFlashlightOn = !_isFlashlightOn;
    });
    // System trigger haptic feedback
    HapticFeedback.lightImpact();
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(_isFlashlightOn ? 'Screen flashlight activated (White Screen)' : 'Flashlight deactivated'),
        duration: const Duration(milliseconds: 1500),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  void dispose() {
    _alarmTimer?.cancel();
    super.dispose();
  }

  Future<void> _makeCall(String serviceName, String number) async {
    // Show confirmation dialog before placing call
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Call $serviceName?'),
        content: Text('Are you sure you want to dial $number? This is an emergency dispatch line.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel', style: TextStyle(color: Color(0xFF64748B), fontWeight: FontWeight.w600)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
              foregroundColor: Colors.white,
              elevation: 0,
            ),
            child: const Text('Call Now', style: TextStyle(fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final cleanNumber = number.replaceAll(RegExp(r'[^\d]'), '');
      final uri = Uri.parse('tel:$cleanNumber');
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
      } else {
        _showSnackBar('Could not place call to $number');
      }
    }
  }

  Future<void> _shareLiveLocation(String medium) async {
    Position? pos;
    try {
      pos = await _locationService.getCurrentPosition();
    } catch (_) {}

    final lat = pos?.latitude ?? LocationService.defaultLat;
    final lng = pos?.longitude ?? LocationService.defaultLng;
    final mapsLink = 'https://www.google.com/maps/search/?api=1&query=$lat,$lng';
    
    final message = 'EMERGENCY: I need help. My current GPS location: $mapsLink';

    if (medium == 'copy') {
      await Clipboard.setData(ClipboardData(text: mapsLink));
      _showSnackBar('Location link copied to clipboard!');
      return;
    }

    Uri shareUri;
    switch (medium) {
      case 'whatsapp':
        shareUri = Uri.parse('https://api.whatsapp.com/send?text=${Uri.encodeComponent(message)}');
        break;
      case 'telegram':
        shareUri = Uri.parse('https://t.me/share/url?url=${Uri.encodeComponent(mapsLink)}&text=${Uri.encodeComponent(message)}');
        break;
      default:
        // SMS, Email, or Share sheet
        await Share.share(message);
        return;
    }

    if (await canLaunchUrl(shareUri)) {
      await launchUrl(shareUri, mode: LaunchMode.externalApplication);
    } else {
      await Share.share(message);
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: _batteryService.isBatterySaverEnabled,
      builder: (context, batterySaver, _) {
        final double fabSize = batterySaver ? 64.0 : 56.0;
        
        return Stack(
          children: [
            // Floating Action Button
            Positioned(
              bottom: 84.0, // Floating above the quick action bottom bar
              right: 16.0,
              child: SizedBox(
                width: fabSize,
                height: fabSize,
                child: FloatingActionButton(
                  onPressed: () => _showEmergencyActionSheet(context),
                  backgroundColor: const Color(0xFFEF4444), // Danger Red
                  foregroundColor: Colors.white,
                  shape: const CircleBorder(),
                  elevation: 6,
                  child: const Icon(
                    Icons.sos_rounded,
                    size: 26,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ),

            // Full-screen screen flashlight overlay
            if (_isFlashlightOn)
              Positioned.fill(
                child: GestureDetector(
                  onTap: _toggleFlashlight,
                  child: Container(
                    color: Colors.white,
                    alignment: Alignment.center,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Icon(Icons.lightbulb_outline_rounded, size: 80, color: Color(0xFFF59E0B)),
                        SizedBox(height: 16),
                        Text(
                          'SCREEN FLASHLIGHT ACTIVE\nTap anywhere to turn off',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Color(0xFF64748B),
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

            // Siren Flashing alarm HUD
            if (_isAlarmPlaying)
              Positioned.fill(
                child: GestureDetector(
                  onTap: _toggleAlarm,
                  child: Container(
                    color: _alarmBgColor.withOpacity(0.9),
                    alignment: Alignment.center,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Icon(Icons.campaign_rounded, size: 100, color: Colors.white),
                        SizedBox(height: 24),
                        Text(
                          'EMERGENCY SIREN IN PROGRESS\nTap to stop alarm',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  void _showEmergencyActionSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(32.0),
              topRight: Radius.circular(32.0),
            ),
          ),
          padding: const EdgeInsets.fromLTRB(20.0, 12.0, 20.0, 32.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Bottom sheet drag handle
              Container(
                width: 40,
                height: 5,
                decoration: BoxDecoration(
                  color: const Color(0xFFE2E8F0),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              const SizedBox(height: 20),
              // SOS Header Title
              const Text(
                'EMERGENCY ACTIONS',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFFEF4444),
                  letterSpacing: 1.0,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Instant shortcuts for emergency help',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF64748B),
                ),
              ),
              const SizedBox(height: 24),
              // Emergency Dispatchers
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                childAspectRatio: 2.1,
                mainAxisSpacing: 12.0,
                crossAxisSpacing: 12.0,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  _buildEmergencyButton('ERSS 112', '112', Icons.phone_in_talk_rounded, const Color(0xFFEF4444)),
                  _buildEmergencyButton('Police 100', '100', Icons.security_rounded, const Color(0xFF2563EB)),
                  _buildEmergencyButton('Ambulance 108', '108', Icons.local_hospital_rounded, const Color(0xFF22C55E)),
                  _buildEmergencyButton('Fire 101', '101', Icons.local_fire_department_rounded, const Color(0xFFF59E0B)),
                ],
              ),
              const SizedBox(height: 20),
              const Divider(color: Color(0xFFF1F5F9), height: 1),
              const SizedBox(height: 20),
              // Utilities row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildUtilityItem(
                    icon: _isAlarmPlaying ? Icons.notifications_active_rounded : Icons.notifications_off_rounded,
                    label: 'Siren Alarm',
                    color: const Color(0xFF6366F1),
                    onTap: () {
                      Navigator.pop(context);
                      _toggleAlarm();
                    },
                  ),
                  _buildUtilityItem(
                    icon: _isFlashlightOn ? Icons.flashlight_on_rounded : Icons.flashlight_off_rounded,
                    label: 'Flashlight',
                    color: const Color(0xFF06B6D4),
                    onTap: () {
                      Navigator.pop(context);
                      _toggleFlashlight();
                    },
                  ),
                  _buildUtilityItem(
                    icon: Icons.share_location_rounded,
                    label: 'Share GPS',
                    color: const Color(0xFF10B981),
                    onTap: () {
                      Navigator.pop(context);
                      _showLocationShareSheet();
                    },
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildEmergencyButton(String label, String number, IconData icon, Color color) {
    return Material(
      color: color.withOpacity(0.08),
      borderRadius: BorderRadius.circular(16.0),
      child: InkWell(
        onTap: () {
          Navigator.pop(context);
          _makeCall(label, number);
        },
        borderRadius: BorderRadius.circular(16.0),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 10.0),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8.0),
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: Colors.white, size: 18),
              ),
              const SizedBox(width: 10.0),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      label.split(' ').first,
                      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: Color(0xFF1E293B)),
                    ),
                    Text(
                      number,
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: color),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildUtilityItem({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Column(
      children: [
        IconButton(
          onPressed: onTap,
          icon: Icon(icon, color: color, size: 24),
          style: IconButton.styleFrom(
            backgroundColor: color.withOpacity(0.08),
            padding: const EdgeInsets.all(16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          ),
        ),
        const SizedBox(height: 8.0),
        Text(
          label,
          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFF475569)),
        ),
      ],
    );
  }

  void _showLocationShareSheet() {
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
            children: [
              Container(
                width: 40,
                height: 5,
                decoration: BoxDecoration(color: const Color(0xFFE2E8F0), borderRadius: BorderRadius.circular(10)),
              ),
              const SizedBox(height: 20),
              const Text(
                'SHARE LIVE LOCATION',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: Color(0xFF1E293B)),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildShareOption('whatsapp', 'WhatsApp', Icons.chat_bubble_outline_rounded, const Color(0xFF22C55E)),
                  _buildShareOption('telegram', 'Telegram', Icons.send_rounded, const Color(0xFF06B6D4)),
                  _buildShareOption('sms', 'SMS / All', Icons.textsms_rounded, const Color(0xFF2563EB)),
                  _buildShareOption('copy', 'Copy Link', Icons.content_copy_rounded, const Color(0xFF64748B)),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildShareOption(String key, String label, IconData icon, Color color) {
    return Column(
      children: [
        IconButton(
          onPressed: () {
            Navigator.pop(context);
            _shareLiveLocation(key);
          },
          icon: Icon(icon, color: color, size: 24),
          style: IconButton.styleFrom(
            backgroundColor: color.withOpacity(0.08),
            padding: const EdgeInsets.all(16),
            shape: const CircleBorder(),
          ),
        ),
        const SizedBox(height: 8.0),
        Text(
          label,
          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFF475569)),
        ),
      ],
    );
  }
}
