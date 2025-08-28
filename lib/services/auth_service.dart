import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  User? getCurrentUser() {
    return _auth.currentUser;
  }

  Future<User?> signIn(String email, String password) async {
    final result = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );

    // Don’t block sign-in if Firestore fails
    await _saveUserData(result.user);
    return result.user;
  }

  Future<User?> signUp(String email, String password) async {
    final result = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    await _saveUserData(result.user);
    return result.user;
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  Future<void> _saveUserData(User? user) async {
    if (user == null) return;

    try {
      final userDoc = _firestore.collection("users").doc(user.uid);

      final docSnapshot = await userDoc.get();
      if (!docSnapshot.exists) {
        await userDoc.set({
          "uid": user.uid,
          "email": user.email,
          "name": user.displayName ?? "",
          "createdAt": FieldValue.serverTimestamp(),
          "vouchers": [],
        });
      }
    } catch (e) {
      print("🔥 Firestore save failed: $e"); // login won’t crash anymore
    }
  }
}
