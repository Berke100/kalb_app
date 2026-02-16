import 'package:firebase_auth/firebase_auth.dart' as auth;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart'; // debugPrint için
import '../models/user.dart';

class AuthService {
  final auth.FirebaseAuth _firebaseAuth = auth.FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // 📝 Kayıt Ol ve Firestore'a Kaydet
  Future<bool> register({
    required String email,
    required String password,
    required String name,
    required String role,
  }) async {
    try {
      // 1. Firebase Auth ile hesap oluştur
      auth.UserCredential result = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      auth.User? firebaseUser = result.user;

      if (firebaseUser != null) {
        // 2. Senin User sınıfını oluştur
        User newUser = User(
          id: firebaseUser.uid,
          name: name,
          email: email,
          role: role,
          wallet: 0.0, // Başlangıç bakiyesi
        );

        // 3. Firestore 'users' koleksiyonuna yaz
        await _db.collection('users').doc(firebaseUser.uid).set(newUser.toMap());
        return true;
      }
      return false;
    } catch (e) {
      print("Kayıt Hatası: $e");
      return false;
    }
  }

  // 🔑 Giriş Yap
  Future<User?> login({required String email, required String password}) async {
    try {
      auth.UserCredential result = await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      
      if (result.user != null) {
        // Firestore'dan kullanıcı verisini senin User modelinle çek
        DocumentSnapshot doc = await _db.collection('users').doc(result.user!.uid).get();
        return User.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      print("Giriş Hatası: $e");
      return null;
    }
  }
  Future<void> logout() async {
    try {
      await _firebaseAuth.signOut();
    } catch (e) {
      debugPrint("AuthService Çıkış Hatası: $e");
    }
  }
}