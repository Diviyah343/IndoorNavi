import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';

class AuthService {
  final fb.FirebaseAuth _auth = fb.FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<fb.User?> signInWithEmailAndPassword(
      String email, String password) async {
    if (!email.endsWith('@college.edu.in') && !email.endsWith('@collegename.edu.in')) {
      throw Exception('Email must end with @college.edu.in');
    }

    final credential = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    return credential.user;
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  fb.User? getCurrentUser() {
    return _auth.currentUser;
  }

  Future<String?> getUserRole(String uid) async {
    final doc = await _firestore.collection('users').doc(uid).get();
    if (doc.exists) {
      return doc.data()?['role'] as String?;
    }
    return null;
  }

  Future<User> login(String email, String password) async {
    final fb.User? fbUser =
        await signInWithEmailAndPassword(email, password);
    if (fbUser == null) {
      throw Exception('Authentication returned no user');
    }

    String roleString = await getUserRole(fbUser.uid) ?? 'guest';
    print('DEBUG UID: ${fbUser.uid}');
    print('DEBUG Role: $roleString');

    UserRole roleEnum;
    switch (roleString) {
      case 'admin':
        roleEnum = UserRole.admin;
        break;
      case 'professor':
        roleEnum = UserRole.professor;
        break;
      case 'student':
        roleEnum = UserRole.internalStudent;
        break;
      case 'guest':
      default:
        roleEnum = UserRole.guest;
        break;
    }

    return User(
      id: fbUser.uid,
      email: fbUser.email ?? '',
      name: fbUser.displayName ?? '',
      role: roleEnum,
    );
  }

  Future<User> loginAsGuest() async {
    return User(
      id: 'guest-${DateTime.now().millisecondsSinceEpoch}',
      email: 'guest@example.com',
      name: 'Guest User',
      role: UserRole.guest,
    );
  }

  Future<void> saveUser(User user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_email', user.email);
    await prefs.setString('user_role', user.role.toString());
  }
}