import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/incident_report.dart';

class IncidentService {
  static final IncidentService _instance = IncidentService._internal();
  factory IncidentService() => _instance;
  IncidentService._internal();

  static const String _key = 'safesphere_incidents';
  final ValueNotifier<List<IncidentReport>> reports = ValueNotifier<List<IncidentReport>>([]);

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_key) ?? [];
    reports.value = list.map((item) {
      return IncidentReport.fromJson(jsonDecode(item) as Map<String, dynamic>);
    }).toList();
  }

  Future<void> saveReport(IncidentReport report) async {
    final prefs = await SharedPreferences.getInstance();
    final current = List<IncidentReport>.from(reports.value);
    
    final index = current.indexWhere((r) => r.id == report.id);
    if (index >= 0) {
      current[index] = report;
    } else {
      current.add(report);
    }

    final jsonList = current.map((r) => jsonEncode(r.toJson())).toList();
    await prefs.setStringList(_key, jsonList);
    reports.value = current;
  }

  Future<void> deleteReport(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final current = List<IncidentReport>.from(reports.value);
    
    current.removeWhere((r) => r.id == id);

    final jsonList = current.map((r) => jsonEncode(r.toJson())).toList();
    await prefs.setStringList(_key, jsonList);
    reports.value = current;
  }
}
