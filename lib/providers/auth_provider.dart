import 'dart:io';
import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:crypto/crypto.dart';

import '../core/enums/user_role.dart';
import '../models/user.dart';

class AuthProvider extends ChangeNotifier {
  final fb.FirebaseAuth _auth = fb.FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  fb.User? _user;
  User? _userModel;
  UserRole? _role;
  String? _userName;

  bool _isLoading = true;
  bool _isUploading = false;
  String? _error;

  AuthProvider() {
    _auth.authStateChanges().listen(_onAuthChanged);
  }

  // ================= GETTERS =================
  fb.User? get user => _user;
  User? get userModel => _userModel;
  UserRole? get role => _role;
  String? get userName => _userName;
  bool get isLoading => _isLoading;
  bool get isUploading => _isUploading;
  bool get isLoggedIn => _user != null;
  String? get error => _error;
  String? get userId => _user?.uid;

  bool get isKycVerified => _userModel?.isVerified ?? false;
  bool get isEmailVerified => _user?.emailVerified ?? false;

  // ================= AUTH STATE =================
  Future<void> _onAuthChanged(fb.User? user) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    _user = user;

    if (user != null) {
      // Kullanıcı oturum açtığında verileri çekmeyi dene
      await fetchUserData();
    } else {
      _clearLocalData();
    }

    _isLoading = false;
    notifyListeners();
  }

  void _clearLocalData() {
    _user = null;
    _userModel = null;
    _role = null;
    _userName = null;
    _error = null;
  }

  // ================= USER DATA =================
  Future<void> fetchUserData() async {
    if (_user == null) return;

    print("--- DEBUG: Firestore Veri Çekme Başladı (UID: ${_user!.uid}) ---");

    try {
      // Zaman aşımını 20 saniyeye çıkardık (yavaş bağlantılar ve API gecikmeleri için)
      final doc = await _firestore
          .collection('users')
          .doc(_user!.uid)
          .get()
          .timeout(const Duration(seconds: 20));

      print("--- DEBUG: Döküman Firestore'dan Döndü. Mevcut mu?: ${doc.exists} ---");

      if (!doc.exists) {
        _error = "Kullanıcı kaydı bulunamadı.";
        print("--- DEBUG: HATA - Firestore'da bu UID ile döküman yok! ---");
        notifyListeners();
        return;
      }

      _userModel = User.fromFirestore(doc);
      final data = doc.data()!;

      // Firestore'daki 'fullName' alanını kontrol et
      _userName = data['fullName'] ?? "Kullanıcı";

      final roleName = data['role'];
      _role = UserRole.values.firstWhere(
        (e) => e.name == roleName,
        orElse: () => UserRole.student,
      );
      
      _error = null; // Başarılıysa hatayı temizle
    } catch (e) {
      _error = "Veritabanı bağlantı hatası: API veya Yetki sorunu.";
      print("--- DEBUG: KRİTİK HATA - fetchUserData: $e ---");
    }

    notifyListeners();
  }

  // ================= LOGIN =================
  Future<bool> login({
    required String email,
    required String password,
  }) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      print("--- DEBUG: Login Deneniyor: $email ---");

      // Giriş işlemi
      await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      ).timeout(const Duration(seconds: 15));

      print("--- DEBUG: FirebaseAuth Başarılı, Kullanıcı Verisi Çekiliyor... ---");
      
      // Kullanıcı verisini hemen çekmeye çalış
      await fetchUserData();

      // Eğer fetchUserData hata set etmişse (döküman yoksa vb.) login başarısız sayılsın
      if (_error != null) {
        return false;
      }

      return true;

    } on fb.FirebaseAuthException catch (e) {
      _error = _firebaseError(e.code);
      print("--- DEBUG: Auth Hatası: ${e.code} ---");
      return false;
    } catch (e) {
      _error = "Bağlantı zaman aşımına uğradı.";
      print("--- DEBUG: Beklenmedik Hata: $e ---");
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ================= PIN SECURITY =================
  String _hashPin(String pin) =>
      sha256.convert(utf8.encode(pin)).toString();

  Future<void> setTransactionPin(String pin) async {
    if (_user == null) return;

    try {
      _isLoading = true;
      notifyListeners();

      final hashedPin = _hashPin(pin);

      await _firestore.collection('users').doc(_user!.uid).update({
        'transactionPin': hashedPin,
        'pinCreatedAt': FieldValue.serverTimestamp(),
      });

      await fetchUserData();
    } catch (e) {
      _error = "PIN kaydedilemedi.";
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  bool verifyPin(String enteredPin) {
    final hashed = _hashPin(enteredPin);
    return _userModel?.transactionPin == hashed;
  }

  // ================= REGISTER =================
  Future<bool> register({
    required String fullName,
    required String email,
    required String password,
    required UserRole role,
  }) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final credential = await _auth
          .createUserWithEmailAndPassword(
            email: email,
            password: password,
          )
          .timeout(const Duration(seconds: 20));

      await credential.user!.sendEmailVerification();

      // Kayıt anında Firestore dökümanını oluştur
      await _firestore.collection('users').doc(credential.user!.uid).set({
        'uid': credential.user!.uid,
        'fullName': fullName,
        'email': email,
        'role': role.name,
        'wallet': 0.0,
        'walletLocked': 0.0,
        'isVerified': false,
        'isDocUploaded': false,
        'totalStars': 0.0,
        'reviewCount': 0,
        'transactionPin': null,
        'createdAt': FieldValue.serverTimestamp(),
      });

      return true;
    } on fb.FirebaseAuthException catch (e) {
      _error = _firebaseError(e.code);
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ================= KYC UPLOAD =================
  Future<void> uploadVerificationDoc({
    File? file,
    Uint8List? webBytes,
    String? fileName,
  }) async {
    if (_user == null) return;

    try {
      _isUploading = true;
      _error = null;
      notifyListeners();

      final uid = _user!.uid;
      final generatedName =
          fileName ?? DateTime.now().millisecondsSinceEpoch.toString();

      final ref =
          _storage.ref().child('verifications/$uid/$generatedName');

      if (kIsWeb) {
        if (webBytes == null) {
          throw Exception("Web dosya verisi yok");
        }
        await ref.putData(webBytes);
      } else {
        if (file == null) {
          throw Exception("Mobil dosya yok");
        }
        await ref.putFile(file);
      }

      final downloadUrl = await ref.getDownloadURL();

      await _firestore.collection('users').doc(uid).update({
        'isDocUploaded': true,
        'docUrl': downloadUrl,
        'isVerified': false,
        'kycUpdatedAt': FieldValue.serverTimestamp(),
      });

      await _firestore.collection('pending_verifications').doc(uid).set({
        'uid': uid,
        'docUrl': downloadUrl,
        'createdAt': FieldValue.serverTimestamp(),
      });

      await fetchUserData();
    } catch (e) {
      _error = "Belge yüklenirken hata oluştu.";
    } finally {
      _isUploading = false;
      notifyListeners();
    }
  }

  // ================= LOGOUT =================
  Future<void> logout() async {
    try {
      _isLoading = true;
      notifyListeners();

      await _auth.signOut();
      _clearLocalData();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  String _firebaseError(String code) {
    switch (code) {
      case 'user-not-found':
        return 'Kullanıcı bulunamadı.';
      case 'wrong-password':
        return 'Hatalı şifre.';
      case 'network-request-failed':
        return 'İnternet bağlantısını kontrol edin.';
      case 'email-already-in-use':
        return 'Bu e-posta zaten kayıtlı.';
      case 'invalid-credential':
        return 'Giriş bilgileri geçersiz.';
      case 'too-many-requests':
        return 'Çok fazla deneme yapıldı. Lütfen bekleyin.';
      default:
        return 'Bir hata oluştu ($code).';
    }
  }
}