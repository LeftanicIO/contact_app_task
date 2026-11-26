/// Small validation functions used by the "add contact" form.
///
/// They live in their own file so they are easy to read and easy to test.
class Validators {
  Validators._();

  /// The name cannot be empty.
  static String? name(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter a name';
    }
    return null;
  }

  /// The email must look like "something@something.something".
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

  /// The phone cannot be empty and must have at least 6 characters.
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
