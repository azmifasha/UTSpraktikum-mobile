class User {
  final String username;
  final String password;
  final String? name;
  final String? photoUrl;

  User({
    required this.username,
    required this.password,
    this.name,
    this.photoUrl,
  });

  Map<String, dynamic> toJson() {
    return {
      'username': username,
      'password': password,
      'name': name,
      'photoUrl': photoUrl,
    };
  }

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      username: json['username'] as String,
      password: json['password'] as String,
      name: json['name'] as String?,
      photoUrl: json['photoUrl'] as String?,
    );
  }
}
