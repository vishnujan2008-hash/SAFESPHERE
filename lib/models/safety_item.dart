import 'package:flutter/material.dart';
import '../services/localization_service.dart';

enum SafetyCategory {
  emergencyNumbers,
  medicalResources,
  womenSafety,
  childSafety,
  disasterGuide,
  firstAid,
  cyberSafety,
  mentalHealth,
  missingPersons,
  governmentServices,
}

extension SafetyCategoryExtension on SafetyCategory {
  String get displayName {
    return LocalizationService().translate('cat_$name');
  }

  IconData get icon {
    switch (this) {
      case SafetyCategory.emergencyNumbers:
        return Icons.phone_in_talk_rounded;
      case SafetyCategory.medicalResources:
        return Icons.local_hospital_rounded;
      case SafetyCategory.womenSafety:
        return Icons.female_rounded;
      case SafetyCategory.childSafety:
        return Icons.child_care_rounded;
      case SafetyCategory.disasterGuide:
        return Icons.thunderstorm_rounded;
      case SafetyCategory.firstAid:
        return Icons.medical_services_rounded;
      case SafetyCategory.cyberSafety:
        return Icons.security_rounded;
      case SafetyCategory.mentalHealth:
        return Icons.psychology_rounded;
      case SafetyCategory.missingPersons:
        return Icons.person_search_rounded;
      case SafetyCategory.governmentServices:
        return Icons.gavel_rounded;
    }
  }

  Color get color {
    switch (this) {
      case SafetyCategory.emergencyNumbers:
        return const Color(0xFFEF4444); // Danger Red
      case SafetyCategory.medicalResources:
        return const Color(0xFF22C55E); // Accent Green
      case SafetyCategory.womenSafety:
        return const Color(0xFFEC4899); // Pink Accent
      case SafetyCategory.childSafety:
        return const Color(0xFF8B5CF6); // Purple Accent
      case SafetyCategory.disasterGuide:
        return const Color(0xFFF59E0B); // Warning Orange
      case SafetyCategory.firstAid:
        return const Color(0xFF10B981); // Emerald Green
      case SafetyCategory.cyberSafety:
        return const Color(0xFF06B6D4); // Cyan Security
      case SafetyCategory.mentalHealth:
        return const Color(0xFF3B82F6); // Soft Blue
      case SafetyCategory.missingPersons:
        return const Color(0xFF6366F1); // Indigo
      case SafetyCategory.governmentServices:
        return const Color(0xFF64748B); // Slate Grey
    }
  }
}

class SafetyItem {
  final String id;
  final SafetyCategory category;
  final String title; // Service, Disaster, Emergency, Threat, etc.
  final String? subtitle; // Description, Signs, Symptoms, Department, Category, etc.
  final String? contactNumber; // Emergency Number, Phone, Contact Number, Helpline, etc.
  final String? website; // Official Website, Website, etc.
  final String? appName; // Mobile App, App, etc.
  final bool is24x7; // Available 24x7
  final String? whenToCall; // When to Call, Purpose, etc.
  final String? officialOrg; // Official Organization, Department, etc.
  final String? immediateAction; // Immediate Action
  final String? doNotDo; // Do NOT Do
  final String? officialPdfUrl; // Official PDF Guide, Official Guide PDF, etc.
  final String? complaintPortal; // Complaint Portal

  const SafetyItem({
    required this.id,
    required this.category,
    required this.title,
    this.subtitle,
    this.contactNumber,
    this.website,
    this.appName,
    this.is24x7 = false,
    this.whenToCall,
    this.officialOrg,
    this.immediateAction,
    this.doNotDo,
    this.officialPdfUrl,
    this.complaintPortal,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'category': category.index,
      'title': title,
      'subtitle': subtitle,
      'contactNumber': contactNumber,
      'website': website,
      'appName': appName,
      'is24x7': is24x7,
      'whenToCall': whenToCall,
      'officialOrg': officialOrg,
      'immediateAction': immediateAction,
      'doNotDo': doNotDo,
      'officialPdfUrl': officialPdfUrl,
      'complaintPortal': complaintPortal,
    };
  }

  factory SafetyItem.fromJson(Map<String, dynamic> json) {
    return SafetyItem(
      id: json['id'] as String,
      category: SafetyCategory.values[json['category'] as int],
      title: json['title'] as String,
      subtitle: json['subtitle'] as String?,
      contactNumber: json['contactNumber'] as String?,
      website: json['website'] as String?,
      appName: json['appName'] as String?,
      is24x7: json['is24x7'] as bool? ?? false,
      whenToCall: json['whenToCall'] as String?,
      officialOrg: json['officialOrg'] as String?,
      immediateAction: json['immediateAction'] as String?,
      doNotDo: json['doNotDo'] as String?,
      officialPdfUrl: json['officialPdfUrl'] as String?,
      complaintPortal: json['complaintPortal'] as String?,
    );
  }
}
