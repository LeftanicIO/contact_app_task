import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';

/// A simple wrapper around [TextFormField] so the three form fields in the
/// "add contact" sheet look exactly the same.
class AppTextField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final TextInputType keyboardType;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onChanged;
  final TextCapitalization textCapitalization;

  const AppTextField({
    super.key,
    required this.controller,
    required this.hint,
    this.keyboardType = TextInputType.text,
    this.validator,
    this.onChanged,
    this.textCapitalization = TextCapitalization.none,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      onChanged: onChanged,
      textCapitalization: textCapitalization,
      style: const TextStyle(
        fontSize: 16,
        color: AppColors.lightBlue,
      ),
      cursorColor: AppColors.gold,
      decoration: InputDecoration(hintText: hint),
    );
  }
}
