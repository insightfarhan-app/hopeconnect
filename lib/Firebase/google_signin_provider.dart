import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter/material.dart';

class GoogleSignInProvider extends ChangeNotifier {
  final googleSignIn = GoogleSignIn();

  GoogleSignInAccount? _user;
  GoogleSignInAccount get user => _user!;

  Future googleLogin() async {
    try {
      final googleUser = await googleSignIn.signIn();
      if (googleUser == null) return;

      _user = googleUser;

      final googleAuth = await googleUser.authentication;

      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // Sign in Firebase
      UserCredential userCredential = await FirebaseAuth.instance
          .signInWithCredential(credential);

      User? user = userCredential.user;

      if (user != null) {
        // 🔹 Save FCM token
        await _saveUserToken(user);
      }

      notifyListeners();
    } catch (e) {
      debugPrint("Google login failed: $e");
    }
  }

  Future<void> _saveUserToken(User user) async {
    try {
      String? token = await FirebaseMessaging.instance.getToken();

      if (token != null) {
        await FirebaseFirestore.instance
            .collection('userTokens')
            .doc(user.uid)
            .set({
              'userId': user.uid,
              'token': token,
              'createdAt': FieldValue.serverTimestamp(),
            });
        debugPrint("✅ Token saved for Google user: $token");
      } else {
        debugPrint("⚠️ No FCM token retrieved for user: ${user.uid}");
      }
    } catch (e) {
      debugPrint("❌ Failed to save user token: $e");
    }
  }

  Future logout() async {
    await googleSignIn.disconnect();
    FirebaseAuth.instance.signOut();
  }
}
