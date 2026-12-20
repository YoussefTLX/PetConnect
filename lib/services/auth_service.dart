
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
class AuthService {

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  Future<UserCredential> register(
      String email, String password) async {

    return await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  Future<UserCredential> login(
      String email, String password) async {

    return await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  Future<void> logout() async {
    await _auth.signOut();
  }
  Future<void> saveUserProfile({
    required String userId,
    required String name,
    required String email,
    required String role,
  }) async {
    await _firestore.collection('users').doc(userId).set({
      'name': name,
      'email': email,
      'role': role,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }
  Future<String?> getUserRole(String userId) async {
    DocumentSnapshot userDoc =
    await _firestore.collection('users').doc(userId).get();

    if (!userDoc.exists) {
      return null;
    }

    return userDoc.get('role') as String?;
  }
}
