class User {
  const User({
    required this.id,
    required this.username,
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.image,
  });

  final int id;
  final String username;
  final String email;
  final String firstName;
  final String lastName;

  /// Avatar URL.
  final String image;

  // Convenience for the Profile screen, e.g. "Emily Johnson".
  String get fullName => '$firstName $lastName';
}
