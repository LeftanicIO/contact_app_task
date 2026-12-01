import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

import '../core/theme/app_colors.dart';
import '../models/contact.dart';
import '../services/contact_storage.dart';
import '../widgets/contact_card.dart';
import 'add_contact_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Contact> _contacts = <Contact>[];

  bool _isLoading = true;

  String? _removingId;

  bool _undoRequested = false;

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

  void _addContact(Contact contact) {
    setState(() {
      _contacts.add(contact);
    });
    _saveContacts();
    _showMessage('Contact added');
  }

  void _deleteContact(Contact contact) {
    if (_removingId != null) return;

    final int index = _contacts.indexWhere(
      (Contact item) => item.id == contact.id,
    );
    _undoRequested = false;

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

    Future<void>.delayed(const Duration(milliseconds: 220), () {
      if (!mounted) return;

      if (_undoRequested) return;
      setState(() {
        _contacts.removeWhere((Contact item) => item.id == contact.id);
        _removingId = null;
      });
      _saveContacts();
    });
  }

  void _undoDelete(Contact contact, int index) {
    _undoRequested = true;
    setState(() {
      _removingId = null;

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
          duration: Duration(seconds: action == null ? 2 : 4),
          action: action,
        ),
      );
  }

  void _openContactSheet({Contact? contact}) {
    if (_removingId != null) return;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AddContactSheet(
        contact: contact,
        onSave: contact == null ? _addContact : _updateContact,
      ),
    );
  }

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
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: Image.asset('assets/logo/route_logo.png', height: 36),
            ),
            Expanded(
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

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Lottie.asset(
            'assets/animations/empty_list.json',
            width: 240,
            height: 240,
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
