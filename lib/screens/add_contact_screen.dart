import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lottie/lottie.dart';
import 'package:path_provider/path_provider.dart';

import '../core/theme/app_colors.dart';
import '../models/contact.dart';
import '../utils/validators.dart';
import '../widgets/app_text_field.dart';

/// The "add contact" sheet that slides up from the bottom of the home screen.
///
/// It shows a live preview of the contact, three fields and the "Enter user"
/// button. When the user taps save, [onSave] is called with the new contact.
class AddContactSheet extends StatefulWidget {
  final void Function(Contact contact) onSave;

  const AddContactSheet({super.key, required this.onSave});

  @override
  State<AddContactSheet> createState() => _AddContactSheetState();
}

class _AddContactSheetState extends State<AddContactSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  /// Local path of the picture the user picked (null = no picture yet).
  String? _imagePath;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  /// Opens the gallery and copies the chosen picture into the app folder.
  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? picked = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1000,
      imageQuality: 85,
    );

    if (picked == null) {
      return; // The user closed the gallery without choosing anything.
    }

    // Copy the file so it is still available after the app restarts.
    final Directory appFolder = await getApplicationDocumentsDirectory();
    final String newPath =
        '${appFolder.path}/contact_${DateTime.now().millisecondsSinceEpoch}.jpg';
    await File(picked.path).copy(newPath);

    if (!mounted) return;
    setState(() {
      _imagePath = newPath;
    });
  }

  /// Checks the form, builds the contact and closes the sheet.
  void _saveContact() {
    if (!_formKey.currentState!.validate()) {
      return; // Show the red error messages and stop.
    }

    final Contact contact = Contact(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: _nameController.text.trim(),
      email: _emailController.text.trim(),
      phone: _phoneController.text.trim(),
      imagePath: _imagePath,
    );

    widget.onSave(contact);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.darkBlue,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      // "viewInsets.bottom" moves the content up when the keyboard opens.
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildPreview(),
                const SizedBox(height: 20),
                AppTextField(
                  controller: _nameController,
                  hint: 'Enter User Name',
                  textCapitalization: TextCapitalization.words,
                  validator: Validators.name,
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 12),
                AppTextField(
                  controller: _emailController,
                  hint: 'Enter User Email',
                  keyboardType: TextInputType.emailAddress,
                  validator: Validators.email,
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 12),
                AppTextField(
                  controller: _phoneController,
                  hint: 'Enter User Phone',
                  keyboardType: TextInputType.phone,
                  validator: Validators.phone,
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  height: 56,
                  child: ElevatedButton(
                    onPressed: _saveContact,
                    child: const Text('Enter user'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// The card at the top: picture on the left, entered data on the right.
  Widget _buildPreview() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        GestureDetector(
          onTap: _pickImage,
          child: Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: AppColors.darkBlue,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.gold, width: 2),
            ),
            clipBehavior: Clip.antiAlias,
            child: _imagePath == null
                // Animation shown while there is no picture.
                ? Lottie.asset(
                    'assets/animations/image_picker.json',
                    fit: BoxFit.contain,
                    errorBuilder:
                        (BuildContext context, Object error, StackTrace? stack) {
                      return const Icon(
                        Icons.add_a_photo_outlined,
                        size: 40,
                        color: AppColors.gold,
                      );
                    },
                  )
                : Image.file(File(_imagePath!), fit: BoxFit.cover),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _previewText(
                _nameController.text.isEmpty
                    ? 'User Name'
                    : _nameController.text,
                isName: true,
              ),
              const Divider(color: AppColors.gold, height: 18),
              _previewText(
                _emailController.text.isEmpty
                    ? 'example@email.com'
                    : _emailController.text,
              ),
              const Divider(color: AppColors.gold, height: 18),
              _previewText(
                _phoneController.text.isEmpty
                    ? '+200000000000'
                    : _phoneController.text,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _previewText(String text, {bool isName = false}) {
    return Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontSize: isName ? 16 : 14,
        fontWeight: isName ? FontWeight.w500 : FontWeight.normal,
        color: AppColors.lightBlue,
      ),
    );
  }
}
