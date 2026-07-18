import 'package:flutter/material.dart';
import '../models/safety_item.dart';
import 'category_detail_screen.dart';
import '../widgets/custom_card.dart';

class WidgetPreviewScreen extends StatelessWidget {
  final VoidCallback onSosTrigger;

  const WidgetPreviewScreen({
    super.key,
    required this.onSosTrigger,
  });

  void _navigateToCategory(BuildContext context, SafetyCategory category) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => CategoryDetailScreen(category: category)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Home Screen Widget',
          style: TextStyle(color: Color(0xFF1E293B), fontWeight: FontWeight.w800, fontSize: 18),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Color(0xFF1E293B), size: 20),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Interactive Widget Preview',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Color(0xFF1E293B)),
            ),
            const SizedBox(height: 6),
            const Text(
              'Add this widget to your mobile home screen to access critical emergency actions instantly without opening the app.',
              style: TextStyle(fontSize: 13, color: Color(0xFF64748B), height: 1.45, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 28),
            
            // Simulated Phone Screen Background
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFF1E293B), // Dark slate phone wallpaper look
                borderRadius: BorderRadius.circular(32),
                border: Border.all(color: const Color(0xFF475569), width: 6),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
              child: Column(
                children: [
                  // Widget Card
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.95),
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.15),
                          blurRadius: 16,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Header
                        Row(
                          children: [
                            Container(
                              width: 20,
                              height: 20,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(color: const Color(0xFFE2E8F0)),
                              ),
                              child: ClipOval(
                                child: Image.asset('assets/logo.jpg', fit: BoxFit.cover),
                              ),
                            ),
                            const SizedBox(width: 6),
                            const Text(
                              'SafeSphere QuickHelp',
                              style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Color(0xFF475569)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        // Buttons
                        Row(
                          children: [
                            // 1. SOS Button
                            Expanded(
                              child: InkWell(
                                onTap: () {
                                  // Close screen, trigger SOS overlay
                                  Navigator.pop(context);
                                  onSosTrigger();
                                },
                                borderRadius: BorderRadius.circular(12),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(vertical: 10),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFEF4444),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Column(
                                    children: const [
                                      Icon(Icons.sos_rounded, color: Colors.white, size: 20),
                                      SizedBox(height: 4),
                                      Text('SOS HELP', style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w900)),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            // 2. Hospital Button
                            Expanded(
                              child: InkWell(
                                onTap: () => _navigateToCategory(context, SafetyCategory.medicalResources),
                                borderRadius: BorderRadius.circular(12),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(vertical: 10),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF22C55E).withOpacity(0.08),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: const Color(0xFF22C55E).withOpacity(0.2)),
                                  ),
                                  child: Column(
                                    children: const [
                                      Icon(Icons.local_hospital_rounded, color: Color(0xFF22C55E), size: 20),
                                      SizedBox(height: 4),
                                      Text('HOSPITALS', style: TextStyle(color: Color(0xFF22C55E), fontSize: 9, fontWeight: FontWeight.w800)),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            // 3. Numbers Button
                            Expanded(
                              child: InkWell(
                                onTap: () => _navigateToCategory(context, SafetyCategory.emergencyNumbers),
                                borderRadius: BorderRadius.circular(12),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(vertical: 10),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF2563EB).withOpacity(0.08),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: const Color(0xFF2563EB).withOpacity(0.2)),
                                  ),
                                  child: Column(
                                    children: const [
                                      Icon(Icons.phone_in_talk_rounded, color: Color(0xFF2563EB), size: 20),
                                      SizedBox(height: 4),
                                      Text('NUMBERS', style: TextStyle(color: Color(0xFF2563EB), fontSize: 9, fontWeight: FontWeight.w800)),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 48),
                  // Mock app icons on wallpaper
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildMockIcon(Icons.chat_rounded, 'Messages'),
                      _buildMockIcon(Icons.photo_library_rounded, 'Photos'),
                      _buildMockIcon(Icons.call_rounded, 'Phone'),
                      _buildMockIcon(Icons.chrome_reader_mode_rounded, 'Browser'),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),
            
            // Instructions
            CustomCard(
              margin: EdgeInsets.zero,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    'How to Add Widget',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: Color(0xFF1E293B)),
                  ),
                  SizedBox(height: 8),
                  Text(
                    '1. Long-press an empty space on your phone home screen.\n2. Tap the + or Widgets option.\n3. Scroll down and search for WiseBuddy.\n4. Select the SafeSphere Widget and drag it to your screen.',
                    style: TextStyle(fontSize: 12.5, color: Color(0xFF475569), height: 1.45, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildMockIcon(IconData icon, String label) {
    return Column(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: Colors.white24,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: Colors.white, size: 20),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 9, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}
