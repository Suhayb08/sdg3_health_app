class AppUser {
  const AppUser({
    this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.passwordHash,
  });

  final int? id;
  final String firstName;
  final String lastName;
  final String email;
  final String passwordHash;

  Map<String, Object?> toMap() => {
    'id': id,
    'first_name': firstName,
    'last_name': lastName,
    'email': email.toLowerCase().trim(),
    'password_hash': passwordHash,
  };

  factory AppUser.fromMap(Map<String, Object?> map) => AppUser(
    id: map['id'] as int?,
    firstName: map['first_name'] as String,
    lastName: map['last_name'] as String,
    email: map['email'] as String,
    passwordHash: map['password_hash'] as String,
  );
}
