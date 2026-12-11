import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final GoogleSignIn _googleSignIn = GoogleSignIn.instance;

  bool _googleInitialized = false;

  // Authentication state
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Current logged-in user
  User? get currentUser => _auth.currentUser;

  // Initialize Google Sign-In
  Future<void> _initializeGoogleSignIn() async {
    if (!_googleInitialized && !kIsWeb) {
      await _googleSignIn.initialize();
      _googleInitialized = true;
    }
  }

  // Save user profile to Firestore
  Future<void> _saveUserProfile(User user) async {
    await _firestore.collection('users').doc(user.uid).set({
      'uid': user.uid,
      'name': user.displayName ?? '',
      'email': user.email ?? '',
      'photoUrl': user.photoURL ?? '',
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  // EMAIL SIGN UP
  Future<UserCredential> signUpWithEmail({
    required String name,
    required String email,
    required String password,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    final user = credential.user;

    if (user != null) {
      await user.updateDisplayName(name.trim());
      await user.reload();

      final updatedUser = _auth.currentUser;

      if (updatedUser != null) {
        await _saveUserProfile(updatedUser);
      }
    }

    return credential;
  }

  // EMAIL LOGIN
  Future<UserCredential> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    if (credential.user != null) {
      await _saveUserProfile(credential.user!);
    }

    return credential;
  }

  // GOOGLE LOGIN
  Future<UserCredential> signInWithGoogle() async {
    late UserCredential credential;

    if (kIsWeb) {
      final provider = GoogleAuthProvider();

      credential = await _auth.signInWithPopup(provider);
    } else {
      await _initializeGoogleSignIn();

      final googleUser = await _googleSignIn.authenticate();

      final googleAuth = googleUser.authentication;

      final oauthCredential = GoogleAuthProvider.credential(
        idToken: googleAuth.idToken,
      );

      credential = await _auth.signInWithCredential(oauthCredential);
    }

    if (credential.user != null) {
      await _saveUserProfile(credential.user!);
    }

    return credential;
  }

  // LOGOUT
  Future<void> signOut() async {
    await _auth.signOut();

    if (!kIsWeb && _googleInitialized) {
      await _googleSignIn.signOut();
    }
  }
}