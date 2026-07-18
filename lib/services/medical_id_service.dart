import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/medical_id.dart';

class MedicalIDService {
  static final MedicalIDService _instance = MedicalIDService._internal();
  factory MedicalIDService() => _instance;
  MedicalIDService._internal();

  static const String _key = 'safesphere_medical_id';
  final ValueNotifier<MedicalID> medicalID = ValueNotifier<MedicalID>(const MedicalID());

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(_key);
    if (jsonStr != null) {
      try {
        medicalID.value = MedicalID.fromJson(jsonDecode(jsonStr) as Map<String, dynamic>);
      } catch (_) {
        medicalID.value = const MedicalID();
      }
    } else {
      medicalID.value = const MedicalID();
    }
  }

  Future<void> saveMedicalID(MedicalID profile) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(profile.toJson()));
    medicalID.value = profile;
  }

  Future<void> clearMedicalID() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
    medicalID.value = const MedicalID();
  }
}
