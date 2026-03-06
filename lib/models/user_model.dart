// legacy user representation used by the existing UI code.
// kept for backwards compatibility with earlier screens/providers.
enum UserRole {
  admin,
  professor,
  internalStudent,
  externalStudent,
  guest,
}

class User {
  final String id;
  final String email;
  final String name;
  final UserRole role;
  final String? department;
  final String? roomNumber;
  final bool isAvailable;

  User({
    required this.id,
    required this.email,
    required this.name,
    required this.role,
    this.department,
    this.roomNumber,
    this.isAvailable = true,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? '',
      email: json['email'] ?? '',
      name: json['name'] ?? '',
      role: UserRole.values.firstWhere(
        (e) => e.toString() == 'UserRole.${json['role']}',
        orElse: () => UserRole.guest,
      ),
      department: json['department'],
      roomNumber: json['roomNumber'],
      isAvailable: json['isAvailable'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'name': name,
      'role': role.toString().split('.').last,
      'department': department,
      'roomNumber': roomNumber,
      'isAvailable': isAvailable,
    };
  }
}

/// Lightweight user model tailored for Firestore storage.
///
/// Fields mirror the requirements of the authentication system and
/// simplify serialization/deserialization when reading/writing
/// documents.
class UserModel {
  final String uid;
  final String name;
  final String email;
  final String role; // 'admin','professor','student','guest'
  final String department;
  final bool isActive;

  UserModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.role,
    required this.department,
    this.isActive = true,
  });

  /// Constructs a [UserModel] from a Firestore document snapshot or map.
  ///
  /// Example usage:
  ///
  /// ```dart
  /// final doc = await FirebaseFirestore.instance.collection('users').doc(uid).get();
  /// final user = UserModel.fromFirestore(doc.data()!);
  /// ```
  factory UserModel.fromFirestore(Map<String, dynamic> data) {
    return UserModel(
      uid: data['uid'] as String? ?? '',
      name: data['name'] as String? ?? '',
      email: data['email'] as String? ?? '',
      role: data['role'] as String? ?? 'guest',
      department: data['department'] as String? ?? '',
      isActive: data['isActive'] as bool? ?? true,
    );
  }

  /// Converts the model to a map suitable for storing in Firestore.
  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'role': role,
      'department': department,
      'isActive': isActive,
    };
  }
}
