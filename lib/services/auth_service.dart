import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_model.dart';

class AuthService {
  final _auth = FirebaseAuth.instance;
  final _users = FirebaseFirestore.instance.collection('users');

  Future<void> login(String email, String password) =>
      _auth.signInWithEmailAndPassword(email: email, password: password);

  Future<void> register(
      String name, String email, String password, String role) async {
    final cred = await _auth.createUserWithEmailAndPassword(
        email: email, password: password);
    final user =
        UserModel(uid: cred.user!.uid, name: name, email: email, role: role);
    try {
      await _users.doc(user.uid).set(user.toMap());
    } catch (_) {
      await cred.user!.delete(); // don't leave an account without a profile
      rethrow;
    }
  }

  Future<UserModel?> currentProfile() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return null;
    final doc = await _users.doc(uid).get();
    return doc.exists ? UserModel.fromMap(doc.data()!, uid) : null;
  }

  Future<void> logout() => _auth.signOut();
}
