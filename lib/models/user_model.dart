class UserModel {
  final int? id;
  final String name;
  final String email;
  final String password;
  final String role; // 'Citizen', 'Police', 'Admin'
  final String phone;
  final String? profilePic;

  UserModel({
    this.id,
    required this.name,
    required this.email,
    required this.password,
    required this.role,
    required this.phone,
    this.profilePic,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'password': password,
      'role': role,
      'phone': phone,
      'profile_pic': profilePic,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'],
      name: map['name'],
      email: map['email'],
      password: map['password'],
      role: map['role'],
      phone: map['phone'],
      profilePic: map['profile_pic'],
    );
  }
}
