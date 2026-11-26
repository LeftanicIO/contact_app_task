/// A single contact in the app.
///
/// It is a very small "model" class: it only stores data and knows how to
/// convert itself to/from JSON so we can save it with shared_preferences.
class Contact {
  final String id;
  final String name;
  final String email;
  final String phone;

  /// Path of the picture saved on the phone (null = no picture picked).
  final String? imagePath;

  const Contact({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    this.imagePath,
  });

  /// Used when saving the contact list to the phone.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'imagePath': imagePath,
    };
  }

  /// Used when reading the saved list back.
  factory Contact.fromJson(Map<String, dynamic> json) {
    return Contact(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      imagePath: json['imagePath'] as String?,
    );
  }
}
