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

  /// Id of the contact that is currently fading out after a delete tap.
  String? _removingId;

  /// True when Undo was tapped before the fade-out finished.
  bool _undoRequested = false;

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
    _showMessage('Contact added');
  }

  void _deleteContact(Contact contact) {
    // Ignore taps while another card is still fading out.
    if (_removingId != null) return;

    // Remember where the contact was, so Undo can put it back in place.
    final int index = _contacts.indexWhere(
      (Contact item) => item.id == contact.id,
    );
    _undoRequested = false;

    // 1. Fade the card out (the itemBuilder animates it).
    setState(() {
      _removingId = contact.id;
    });
    _showMessage(
      'Contact deleted',
      action: SnackBarAction(
        label: 'Undo',
        textColor: AppColors.darkBlue,
        onPressed: () => _undoDelete(contact, index),
      ),
    );

    // 2. After the animation, really remove it from the list and save.
    Future<void>.delayed(const Duration(milliseconds: 220), () {
      if (!mounted) return;
      // The user pressed Undo while the card was still fading.
      if (_undoRequested) return;
      setState(() {
        _contacts.removeWhere((Contact item) => item.id == contact.id);
        _removingId = null;
      });
      _saveContacts();
    });
  }

  /// Puts a deleted contact back, at the position it had before.
  void _undoDelete(Contact contact, int index) {
    _undoRequested = true;
    setState(() {
      _removingId = null;
      // If the fade already finished the contact is gone, so add it back.
      final bool stillThere = _contacts.any(
        (Contact item) => item.id == contact.id,
      );
      if (!stillThere) {
        final int safeIndex = index < 0 || index > _contacts.length
            ? _contacts.length
            : index;
        _contacts.insert(safeIndex, contact);
      }
    });
    _saveContacts();
    _showMessage('Contact restored');
  }

  /// Small gold message at the bottom of the screen.
  void _showMessage(String text, {SnackBarAction? action}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            text,
            style: const TextStyle(color: AppColors.darkBlue),
          ),
          backgroundColor: AppColors.gold,
          behavior: SnackBarBehavior.floating,
          // Keep it on screen a little longer when there is an Undo button.
          duration: Duration(seconds: action == null ? 2 : 4),
          action: action,
        ),
      );
  }

  void _openContactSheet({Contact? contact}) {
    // Ignore taps while a card is still fading out after a delete.
    if (_removingId != null) return;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled:
          true, // Needed so the sheet can grow with the keyboard.
      // Keeps the top of a tall (keyboard open) sheet below the status bar.
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AddContactSheet(
        // null = add a new contact, a contact = edit that one.
        contact: contact,
        onSave: contact == null ? _addContact : _updateContact,
      ),
    );
  }

  /// Called by the sheet when an existing contact is saved.
  void _updateContact(Contact contact) {
    setState(() {
      final int index = _contacts.indexWhere(
        (Contact item) => item.id == contact.id,
      );
      if (index != -1) {
        _contacts[index] = contact;
      }
    });
    _saveContacts();
    _showMessage('Contact updated');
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
              child: Image.asset('assets/logo/route_logo.png', height: 36),
            ),
            Expanded(
              // Fades between the empty state and the grid when a contact is
              // added or deleted.
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: _buildBody(),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: _buildFab(),
    );
  }

  /// Gold "+" while there is room, red trash when the list is full
  /// (the mockup shows a red delete button in the full-list state).
  Widget _buildFab() {
    if (_contacts.length >= _maxContacts) {
      return FloatingActionButton(
        onPressed: _confirmDeleteAll,
        backgroundColor: AppColors.red,
        foregroundColor: AppColors.white,
        child: const Icon(Icons.delete_outline, size: 28),
      );
    }

    return FloatingActionButton(
      onPressed: _openContactSheet,
      child: const Icon(Icons.add, size: 28),
    );
  }

  /// Asks before wiping the whole list (the red trash button).
  Future<void> _confirmDeleteAll() async {
    final bool? answer = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.darkBlue,
          title: const Text(
            'Delete all contacts?',
            style: TextStyle(color: AppColors.gold),
          ),
          content: const Text(
            'This removes every contact from the list.',
            style: TextStyle(color: AppColors.lightBlue),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text(
                'Delete all',
                style: TextStyle(color: AppColors.red),
              ),
            ),
          ],
        );
      },
    );

    if (answer != true) return;
    if (!mounted) return;

    setState(() {
      _contacts = <Contact>[];
      _removingId = null;
    });
    _saveContacts();
    _showMessage('All contacts deleted');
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
            // If the animation cannot be loaded, show the static illustration.
            errorBuilder:
                (BuildContext context, Object error, StackTrace? stack) {
                  return Image.asset(
                    'assets/images/empty_state.png',
                    width: 240,
                  );
                },
          ),
          const SizedBox(height: 24),
          const Text(
            'There is No Contacts Added Here',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16, color: AppColors.lightBlue),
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
        final bool isRemoving = _removingId == contact.id;

        // Each card fades and grows in a little when it is first added.
        // The key keeps the animation from restarting on every rebuild.
        return TweenAnimationBuilder<double>(
          key: ValueKey<String>(contact.id),
          tween: Tween<double>(begin: 0.0, end: 1.0),
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
          builder: (BuildContext context, double value, Widget? child) {
            return Opacity(
              opacity: value,
              child: Transform.scale(scale: 0.94 + 0.06 * value, child: child),
            );
          },
          // When Delete is tapped the card fades and shrinks before it is
          // actually removed from the list (see _deleteContact).
          child: AnimatedOpacity(
            opacity: isRemoving ? 0.0 : 1.0,
            duration: const Duration(milliseconds: 200),
            child: AnimatedScale(
              scale: isRemoving ? 0.9 : 1.0,
              duration: const Duration(milliseconds: 200),
              child: ContactCard(
                contact: contact,
                onTap: () => _openContactSheet(contact: contact),
                onDelete: () => _deleteContact(contact),
              ),
            ),
          ),
        );
      },
    );
  }
}
