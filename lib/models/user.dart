class User {
  final String id;
  final String password;
  final String role;
  final double balance;

  User({
    required this.id,
    required this.password,
    required this.role,
    required this.balance,
  });

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'],
      password: map['password'],
      role: map['role'],
      balance: map['balance'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'password': password,
      'role': role,
      'balance': balance,
    };
  }
}