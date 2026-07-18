import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class BatteryService {
  static final BatteryService _instance = BatteryService._internal();
  factory BatteryService() => _instance;
  BatteryService._internal();

  static const String _key = 'safesphere_battery_saver';
  final ValueNotifier<bool> isBatterySaverEnabled = ValueNotifier<bool>(false);

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    isBatterySaverEnabled.value = prefs.getBool(_key) ?? false;
  }

  Future<void> toggleBatterySaver() async {
    final prefs = await SharedPreferences.getInstance();
    final newValue = !isBatterySaverEnabled.value;
    await prefs.setBool(_key, newValue);
    isBatterySaverEnabled.value = newValue;
  }
}
