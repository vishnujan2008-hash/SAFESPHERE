import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/emergency_contact.dart';

class ContactService {
  static final ContactService _instance = ContactService._internal();
  factory ContactService() => _instance;
  ContactService._internal();

  static const String _key = 'safesphere_contacts';
  final ValueNotifier<List<EmergencyContact>> contacts = ValueNotifier<List<EmergencyContact>>([]);

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_key) ?? [];
    contacts.value = list.map((item) {
      return EmergencyContact.fromJson(jsonDecode(item) as Map<String, dynamic>);
    }).toList();
  }

  Future<void> saveContact(EmergencyContact contact) async {
    final prefs = await SharedPreferences.getInstance();
    final current = List<EmergencyContact>.from(contacts.value);
    
    final index = current.indexWhere((c) => c.id == contact.id);
    if (index >= 0) {
      current[index] = contact;
    } else {
      current.add(contact);
    }

    final jsonList = current.map((c) => jsonEncode(c.toJson())).toList();
    await prefs.setStringList(_key, jsonList);
    contacts.value = current;
  }

  Future<void> deleteContact(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final current = List<EmergencyContact>.from(contacts.value);
    
    current.removeWhere((c) => c.id == id);

    final jsonList = current.map((c) => jsonEncode(c.toJson())).toList();
    await prefs.setStringList(_key, jsonList);
    contacts.value = current;
  }
}
