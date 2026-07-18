import 'package:flutter/material.dart';
import '../models/safety_item.dart';
import '../screens/nearby_screen.dart';
import '../screens/medical_id_screen.dart';
import '../screens/category_detail_screen.dart';

class QuickActionBar extends StatelessWidget {
  final VoidCallback onSosTap;

  const QuickActionBar({
    super.key,
    required this.onSosTap,
  });

  void _navigateToNearby(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const NearbyScreen()),
    );
  }

  void _navigateToMedicalID(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const MedicalIDScreen()),
    );
  }

  void _navigateToCategory(BuildContext context, SafetyCategory category) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => CategoryDetailScreen(category: category)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(24.0),
          topRight: Radius.circular(24.0),
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withOpacity(0.06),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 8.0),
      child: SafeArea(
        top: false,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildActionItem(
              context: context,
              icon: Icons.sos_rounded,
              label: 'SOS',
              color: const Color(0xFFEF4444),
              onTap: onSosTap,
              isLarge: true,
            ),
            _buildActionItem(
              context: context,
              icon: Icons.share_location_rounded,
              label: 'Nearby',
              color: const Color(0xFF2563EB),
              onTap: () => _navigateToNearby(context),
            ),
            _buildActionItem(
              context: context,
              icon: Icons.local_hospital_rounded,
              label: 'Hospital',
              color: const Color(0xFF22C55E),
              onTap: () => _navigateToCategory(context, SafetyCategory.medicalResources),
            ),
            _buildActionItem(
              context: context,
              icon: Icons.security_rounded,
              label: 'Police',
              color: const Color(0xFF3B82F6),
              onTap: () => _navigateToCategory(context, SafetyCategory.emergencyNumbers),
            ),
            _buildActionItem(
              context: context,
              icon: Icons.local_fire_department_rounded,
              label: 'Fire',
              color: const Color(0xFFF59E0B),
              onTap: () => _navigateToCategory(context, SafetyCategory.emergencyNumbers),
            ),
            _buildActionItem(
              context: context,
              icon: Icons.badge_rounded,
              label: 'Med ID',
              color: const Color(0xFF8B5CF6),
              onTap: () => _navigateToMedicalID(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionItem({
    required BuildContext context,
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
    bool isLarge = false,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16.0),
        child: Container(
          width: isLarge ? 56 : 52,
          padding: const EdgeInsets.symmetric(vertical: 4.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: EdgeInsets.all(isLarge ? 10.0 : 8.0),
                decoration: BoxDecoration(
                  color: isLarge ? color : color.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(isLarge ? 16.0 : 12.0),
                ),
                child: Icon(
                  icon,
                  color: isLarge ? Colors.white : color,
                  size: isLarge ? 22 : 18,
                ),
              ),
              const SizedBox(height: 5.0),
              Text(
                label,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: isLarge ? const Color(0xFFEF4444) : const Color(0xFF475569),
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
