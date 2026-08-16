class UserModel {
  final int? id;
  final String username;
  final String password; // sudah dalam bentuk hash (SHA-256), bukan plain text
  final bool isAdmin;

  UserModel({
    this.id,
    required this.username,
    required this.password,
    this.isAdmin = false,
  });

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'username': username,
      'password': password,
      'is_admin': isAdmin ? 1 : 0,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'],
      username: map['username'] ?? '',
      password: map['password'] ?? '',
      isAdmin: (map['is_admin'] ?? 0) == 1,
    );
  }

  UserModel copyWith({bool? isAdmin}) {
    return UserModel(
      id: id,
      username: username,
      password: password,
      isAdmin: isAdmin ?? this.isAdmin,
    );
  }
}
