class Validators {
  Validators._();

  static String? name(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter a name';
    }
    return null;
  }

  static String? email(String? value) {
    final String text = (value ?? '').trim();
    if (text.isEmpty) {
      return 'Please enter an email';
    }

    final RegExp pattern = RegExp(r'^[\w.+-]+@[\w-]+\.[\w.-]+$');
    if (!pattern.hasMatch(text)) {
      return 'Please enter a valid email';
    }
    return null;
  }

  static String? phone(String? value) {
    final String text = (value ?? '').trim();
    if (text.isEmpty) {
      return 'Please enter a phone number';
    }
    if (text.length < 6) {
      return 'Phone number is too short';
    }
    return null;
  }
}
