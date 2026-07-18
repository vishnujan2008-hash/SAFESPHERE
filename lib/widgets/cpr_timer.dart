import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class CprTimer extends StatefulWidget {
  const CprTimer({super.key});

  @override
  State<CprTimer> createState() => _CprTimerState();
}

class _CprTimerState extends State<CprTimer> with SingleTickerProviderStateMixin {
  bool _isRunning = false;
  Timer? _timer;
  int _compressionCount = 0;
  bool _isBreathPhase = false;
  
  late final AnimationController _pulseController;
  late final Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    // Animation controller running at 110 BPM (~545ms per compression cycle)
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 545),
    );
    _scaleAnimation = Tween<double>(begin: 0.9, end: 1.1).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  void _startCpr() {
    if (_isRunning) return;

    setState(() {
      _isRunning = true;
      _compressionCount = 0;
      _isBreathPhase = false;
    });

    _pulseController.repeat(reverse: true);

    // Metronome tick timer running at 110 BPM (545ms)
    _timer = Timer.periodic(const Duration(milliseconds: 545), (timer) {
      if (_isBreathPhase) return;

      setState(() {
        _compressionCount++;
        if (_compressionCount >= 30) {
          _triggerBreathPhase();
        }
      });

      // Haptic and audio feedback ticks
      HapticFeedback.mediumImpact();
      SystemSound.play(SystemSoundType.click);
    });
  }

  void _triggerBreathPhase() {
    setState(() {
      _isBreathPhase = true;
      _pulseController.stop();
    });

    // Provide 2 breaths (takes ~4-5 seconds)
    Future.delayed(const Duration(seconds: 5), () {
      if (mounted && _isRunning) {
        setState(() {
          _compressionCount = 0;
          _isBreathPhase = false;
          _pulseController.repeat(reverse: true);
        });
      }
    });
  }

  void _stopCpr() {
    if (!_isRunning) return;

    setState(() {
      _isRunning = false;
      _timer?.cancel();
      _timer = null;
      _pulseController.stop();
      _pulseController.value = 0.0;
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28.0),
        border: Border.all(color: const Color(0xFFF1F5F9), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withOpacity(0.04),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          // Visual Compression Pulse
          Container(
            height: 180,
            alignment: Alignment.center,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Pulsing Background Rings
                if (_isRunning && !_isBreathPhase)
                  ScaleTransition(
                    scale: _scaleAnimation,
                    child: Container(
                      width: 140,
                      height: 140,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xFFEF4444).withOpacity(0.12),
                      ),
                    ),
                  ),
                
                // Pulsing Center Core
                ScaleTransition(
                  scale: _isRunning && !_isBreathPhase ? _scaleAnimation : const AlwaysStoppedAnimation(1.0),
                  child: Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _isBreathPhase 
                          ? const Color(0xFF22C55E) // Green for Breaths
                          : const Color(0xFFEF4444), // Red for Compressions
                      boxShadow: [
                        BoxShadow(
                          color: (_isBreathPhase ? const Color(0xFF22C55E) : const Color(0xFFEF4444)).withOpacity(0.3),
                          blurRadius: 20,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Icon(
                      _isBreathPhase ? Icons.air_rounded : Icons.favorite_rounded,
                      color: Colors.white,
                      size: 40,
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          // Metronome Feedback Texts
          if (_isRunning) ...[
            if (_isBreathPhase) ...[
              const Text(
                'GIVE 2 BREATHS!',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF22C55E),
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 6.0),
              const Text(
                'Tilt head, pinch nose, and blow into mouth',
                style: TextStyle(fontSize: 13, color: Color(0xFF64748B), fontWeight: FontWeight.w600),
              ),
            ] else ...[
              Text(
                'COMPRESSION $_compressionCount / 30',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF1E293B),
                ),
              ),
              const SizedBox(height: 6.0),
              const Text(
                'Push hard and fast at the center of the chest',
                style: TextStyle(fontSize: 13, color: Color(0xFF64748B), fontWeight: FontWeight.w600),
              ),
            ],
          ] else ...[
            const Text(
              'CPR Metronome Helper',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: Color(0xFF1E293B),
              ),
            ),
            const SizedBox(height: 6.0),
            const Text(
              'Rhythm set to 110 compressions per minute',
              style: TextStyle(fontSize: 13, color: Color(0xFF64748B), fontWeight: FontWeight.w600),
            ),
          ],
          
          const SizedBox(height: 28.0),
          
          // Large Control Buttons
          SizedBox(
            width: double.infinity,
            height: 52,
            child: _isRunning
                ? ElevatedButton.icon(
                    onPressed: _stopCpr,
                    icon: const Icon(Icons.stop_rounded),
                    label: const Text('STOP HELPER'),
                    style: ElevatedButton.styleFrom(
                      foregroundColor: Colors.white,
                      backgroundColor: const Color(0xFF1E293B),
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                    ),
                  )
                : ElevatedButton.icon(
                    onPressed: _startCpr,
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: const Text('START METRONOME'),
                    style: ElevatedButton.styleFrom(
                      foregroundColor: Colors.white,
                      backgroundColor: const Color(0xFFEF4444),
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
