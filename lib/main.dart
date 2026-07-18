import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'services/bookmark_service.dart';
import 'services/battery_service.dart';
import 'services/contact_service.dart';
import 'services/medical_id_service.dart';
import 'services/incident_service.dart';
import 'services/localization_service.dart';
import 'screens/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize all databases and reactive service layers
  await BookmarkService().init();
  await BatteryService().init();
  await ContactService().init();
  await MedicalIDService().init();
  await IncidentService().init();
  await LocalizationService().init();

  runApp(const SafeSphereApp());
}

class SafeSphereApp extends StatelessWidget {
  const SafeSphereApp({super.key});

  @override
  Widget build(BuildContext context) {
    final loc = LocalizationService();
    
    return ValueListenableBuilder<String>(
      valueListenable: loc.locale,
      builder: (context, activeLocale, _) {
        return ValueListenableBuilder<bool>(
          valueListenable: BatteryService().isBatterySaverEnabled,
          builder: (context, batterySaver, _) {
            return MaterialApp(
              title: 'SafeSphere',
              debugShowCheckedModeBanner: false,
              theme: ThemeData(
                useMaterial3: true,
                scaffoldBackgroundColor: batterySaver ? Colors.black : const Color(0xFFF8FAFC),
                colorScheme: ColorScheme.fromSeed(
                  seedColor: const Color(0xFF2563EB), // Primary Blue
                  primary: const Color(0xFF2563EB),
                  secondary: const Color(0xFF22C55E), // Accent Green
                  error: const Color(0xFFEF4444), // Danger Red
                  surface: batterySaver ? const Color(0xFF1E293B) : Colors.white,
                  brightness: batterySaver ? Brightness.dark : Brightness.light,
                ),
                textTheme: GoogleFonts.plusJakartaSansTextTheme(
                  Theme.of(context).textTheme,
                ).apply(
                  bodyColor: batterySaver ? const Color(0xFFF1F5F9) : const Color(0xFF1E293B),
                  displayColor: batterySaver ? const Color(0xFFF1F5F9) : const Color(0xFF1E293B),
                ),
                appBarTheme: AppBarTheme(
                  backgroundColor: batterySaver ? Colors.black : Colors.white,
                  foregroundColor: batterySaver ? Colors.white : const Color(0xFF1E293B),
                  elevation: 0,
                  scrolledUnderElevation: 1,
                  shadowColor: const Color(0xFF0F172A).withOpacity(0.04),
                  iconTheme: IconThemeData(color: batterySaver ? Colors.white : const Color(0xFF1E293B)),
                ),
                cardTheme: CardThemeData(
                  color: batterySaver ? const Color(0xFF0F172A) : Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24.0),
                  ),
                ),
                iconTheme: IconThemeData(
                  color: batterySaver ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                ),
              ),
              home: const SplashScreen(),
            );
          },
        );
      },
    );
  }
}
