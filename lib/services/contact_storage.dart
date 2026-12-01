import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/contact.dart';

class ContactStorage {
  ContactStorage._();

  static const String _key = 'contacts';

  static Future<List<Contact>> loadContacts() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? raw = prefs.getString(_key);

    if (raw == null || raw.isEmpty) {
      return <Contact>[];
    }

    try {
      final List<dynamic> decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((dynamic item) => Contact.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return <Contact>[];
    }
  }

  static Future<void> saveContacts(List<Contact> contacts) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String raw = jsonEncode(
      contacts.map((Contact contact) => contact.toJson()).toList(),
    );
    await prefs.setString(_key, raw);
  }
}
