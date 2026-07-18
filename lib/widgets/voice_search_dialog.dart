import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/safety_item.dart';
import '../screens/category_detail_screen.dart';
import '../screens/medical_id_screen.dart';
import '../screens/contacts_screen.dart';
import '../screens/checklists_screen.dart';
import '../screens/weather_alerts_screen.dart';
import '../screens/incident_screen.dart';

class VoiceSearchDialog extends StatefulWidget {
  final ValueChanged<String>? onSearchTextSet;

  const VoiceSearchDialog({
    super.key,
    this.onSearchTextSet,
  });

  static void show(BuildContext context, {ValueChanged<String>? onSearchTextSet}) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Voice Search',
      barrierColor: Colors.black54,
      transitionDuration: const Duration(milliseconds: 250),
      pageBuilder: (context, animation, secondaryAnimation) {
        return ScaleTransition(
          scale: animation,
          child: VoiceSearchDialog(onSearchTextSet: onSearchTextSet),
        );
      },
    );
  }

  @override
  State<VoiceSearchDialog> createState() => _VoiceSearchDialogState();
}

class _VoiceSearchDialogState extends State<VoiceSearchDialog> with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;
  late final Animation<double> _scaleAnimation;
  String _statusText = 'Listening...';
  String _recognizedText = '';
  bool _isListening = true;

  final List<String> _suggestions = [
    'Snake Bite',
    'Fire Outbreak',
    'Electric Shock',
    'Heart Attack',
    'Nearest Hospital',
    'Police Control',
    'Medical ID Card',
    'CPR Metronome',
  ];

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);
    _scaleAnimation = Tween<double>(begin: 0.9, end: 1.15).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    // Simulate listening delay
    Timer(const Duration(seconds: 4), () {
      if (mounted && _isListening && _recognizedText.isEmpty) {
        setState(() {
          _statusText = 'Try speaking or tap a command below:';
          _isListening = false;
        });
      }
    });
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  void _handleCommand(String command) {
    setState(() {
      _recognizedText = command;
      _statusText = 'Command recognized!';
      _isListening = false;
    });

    HapticFeedback.heavyImpact();
    SystemSound.play(SystemSoundType.click);

    Future.delayed(const Duration(milliseconds: 800), () {
      if (!mounted) return;
      Navigator.of(context).pop(); // Close dialog

      final cmdLower = command.toLowerCase();

      // VOICE ROUTING ENGINE
      if (cmdLower.contains('hospital') || cmdLower.contains('medical') && !cmdLower.contains('id')) {
        Navigator.push(context, MaterialPageRoute(builder: (context) => const CategoryDetailScreen(category: SafetyCategory.medicalResources)));
      } else if (cmdLower.contains('police')) {
        Navigator.push(context, MaterialPageRoute(builder: (context) => const CategoryDetailScreen(category: SafetyCategory.emergencyNumbers)));
      } else if (cmdLower.contains('fire')) {
        Navigator.push(context, MaterialPageRoute(builder: (context) => const CategoryDetailScreen(category: SafetyCategory.emergencyNumbers)));
      } else if (cmdLower.contains('id') || cmdLower.contains('card')) {
        Navigator.push(context, MaterialPageRoute(builder: (context) => const MedicalIDScreen()));
      } else if (cmdLower.contains('contact')) {
        Navigator.push(context, MaterialPageRoute(builder: (context) => const ContactsScreen()));
      } else if (cmdLower.contains('checklist')) {
        Navigator.push(context, MaterialPageRoute(builder: (context) => const ChecklistsScreen()));
      } else if (cmdLower.contains('weather') || cmdLower.contains('alert') || cmdLower.contains('storm')) {
        Navigator.push(context, MaterialPageRoute(builder: (context) => const WeatherAlertsScreen()));
      } else if (cmdLower.contains('incident') || cmdLower.contains('report')) {
        Navigator.push(context, MaterialPageRoute(builder: (context) => const IncidentScreen()));
      } else if (cmdLower.contains('cpr') || cmdLower.contains('metronome') || cmdLower.contains('compress')) {
        // CPR timer is directly on the Home Screen, we can navigate home and alert or just notify.
        // We will default to popping to home.
        Navigator.of(context).popUntil((route) => route.isFirst);
      } else {
        // Fallback: Set active search filter
        if (widget.onSearchTextSet != null) {
          widget.onSearchTextSet!(command);
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'SPEAK TO SAFESPHERE',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w900,
                color: Color(0xFFEF4444),
                letterSpacing: 1.0,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              _statusText,
              style: const TextStyle(fontSize: 14, color: Color(0xFF64748B), fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 32),
            
            // Pulsing Mic Button
            SizedBox(
              height: 120,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  if (_isListening)
                    ScaleTransition(
                      scale: _scaleAnimation,
                      child: Container(
                        width: 90,
                        height: 90,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0xFFEF4444).withOpacity(0.12),
                        ),
                      ),
                    ),
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        _isListening = true;
                        _statusText = 'Listening...';
                        _recognizedText = '';
                      });
                    },
                    child: Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xFFEF4444),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFEF4444).withOpacity(0.35),
                            blurRadius: 16,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.mic_rounded,
                        color: Colors.white,
                        size: 32,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            
            if (_recognizedText.isNotEmpty) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '"$_recognizedText"',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E293B),
                  ),
                ),
              ),
            ],
            
            const SizedBox(height: 32),
            const Divider(color: Color(0xFFF1F5F9), height: 1),
            const SizedBox(height: 16),
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'SUGGESTED COMMANDS',
                style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Color(0xFF94A3B8), letterSpacing: 0.5),
              ),
            ),
            const SizedBox(height: 10),
            
            // Suggestions Grid/Wrap
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _suggestions.map((sug) {
                return InkWell(
                  onTap: () => _handleCommand(sug),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Text(
                      sug,
                      style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: Color(0xFF475569)),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}
