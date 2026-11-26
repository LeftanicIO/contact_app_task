import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/contact.dart';

/// Saves and loads the contact list on the phone.
///
/// The whole list is stored as one JSON string, which is the easiest way for a
/// small app: no database, no tables.
class ContactStorage {
  ContactStorage._();

  static const String _key = 'contacts';

  /// Reads the saved contacts. Returns an empty list the first time.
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
      // If the saved data is broken, start with an empty list instead of crashing.
      return <Contact>[];
    }
  }

  /// Overwrites the saved list with the given contacts.
  static Future<void> saveContacts(List<Contact> contacts) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String raw = jsonEncode(
      contacts.map((Contact contact) => contact.toJson()).toList(),
    );
    await prefs.setString(_key, raw);
  }
}
