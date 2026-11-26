import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

import '../core/theme/app_colors.dart';
import '../models/contact.dart';
import '../services/contact_storage.dart';
import '../widgets/contact_card.dart';
import 'add_contact_screen.dart';

/// The main screen of the app.
///
/// It shows the logo, the contact grid (or the empty state) and the "+" button.
/// All the data lives in the [_contacts] list; every change calls setState()
/// and saves the list with ContactStorage.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  /// The contacts currently shown on screen.
  List<Contact> _contacts = <Contact>[];

  /// True while we are reading the saved contacts from the phone.
  bool _isLoading = true;

  /// The mockup hides the "+" button when the list is full (6 contacts).
  static const int _maxContacts = 6;

  @override
  void initState() {
    super.initState();
    _loadContacts();
  }

  Future<void> _loadContacts() async {
    final List<Contact> saved = await ContactStorage.loadContacts();
    if (!mounted) return;
    setState(() {
      _contacts = saved;
      _isLoading = false;
    });
  }

  Future<void> _saveContacts() async {
    await ContactStorage.saveContacts(_contacts);
  }

  /// Called by the sheet when the user taps "Enter user".
  void _addContact(Contact contact) {
    setState(() {
      _contacts.add(contact);
    });
    _saveContacts();
  }

  void _deleteContact(Contact contact) {
    setState(() {
      _contacts.removeWhere((Contact item) => item.id == contact.id);
    });
    _saveContacts();
  }

  void _openAddSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true, // Needed so the sheet can grow with the keyboard.
      backgroundColor: Colors.transparent,
      builder: (_) => AddContactSheet(onSave: _addContact),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Logo in the top-left corner.
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: Image.asset(
                'assets/logo/route_logo.png',
                height: 36,
              ),
            ),
            Expanded(child: _buildBody()),
          ],
        ),
      ),
      // The "+" button disappears once the list is full.
      floatingActionButton: _contacts.length >= _maxContacts
          ? null
          : FloatingActionButton(
              onPressed: _openAddSheet,
              child: const Icon(Icons.add, size: 28),
            ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.gold),
      );
    }

    if (_contacts.isEmpty) {
      return _buildEmptyState();
    }

    return _buildContactGrid();
  }

  /// Shown when there are no contacts yet.
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Lottie.asset(
            'assets/animations/empty_list.json',
            width: 240,
            height: 240,
          ),
          const SizedBox(height: 24),
          const Text(
            'There is No Contacts Added Here',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              color: AppColors.lightBlue,
            ),
          ),
        ],
      ),
    );
  }

  /// Two columns of contact cards.
  Widget _buildContactGrid() {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _contacts.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 0.60,
      ),
      itemBuilder: (BuildContext context, int index) {
        final Contact contact = _contacts[index];
        return ContactCard(
          contact: contact,
          onDelete: () => _deleteContact(contact),
        );
      },
    );
  }
}
