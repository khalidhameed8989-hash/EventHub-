class UserModel {
  final String uid;
  final String name;
  final String email;
  final String role; // 'Student' or 'Organizer'

  const UserModel({
    required this.uid,
    required this.name,
    required this.email,
    this.role = 'Student',
  });

  bool get isOrganizer => role == 'Organizer';

  factory UserModel.fromMap(Map<String, dynamic> map, String uid) {
    return UserModel(
      uid: uid,
      name: map['name'] as String? ?? '',
      email: map['email'] as String? ?? '',
      role: map['role'] as String? ?? 'Student',
    );
  }

  Map<String, dynamic> toMap() => {
        'name': name,
        'email': email,
        'role': role,
      };
}
