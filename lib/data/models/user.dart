class User {
  final String id;
  final String username;
  final String email;
  final String? bio;
  final String? photoUrl;

  User({
    required this.id,
    required this.username,
    required this.email,
    this.bio,
    this.photoUrl,
  });

  User copyWith({
    String? id,
    String? username,
    String? email,
    String? bio,
    String? photoUrl,
  }) {
    return User(
      id: id ?? this.id,
      username: username ?? this.username,
      email: email ?? this.email,
      bio: bio ?? this.bio,
      photoUrl: photoUrl ?? this.photoUrl,
    );
  }
}
