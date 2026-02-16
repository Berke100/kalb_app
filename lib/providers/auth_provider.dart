import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb; 
import 'package:cloud_firestore/cloud_firestore.dart';
import '../core/enums/user_role.dart';
import '../models/user.dart';

class AuthProvider extends ChangeNotifier {
  final fb.FirebaseAuth _auth = fb.FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  fb.User? _user; 
  User? _userModel; 
  UserRole? _role;
  String? _userName;
  bool _isLoading = true; 
  String? _error;

  AuthProvider() {
    _auth.authStateChanges().listen(_onAuthChanged);
  }

  // --- Getters ---
  fb.User? get user => _user;
  User? get userModel => _userModel; 
  UserRole? get role => _role;
  String? get userName => _userName;
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _user != null;
  String? get error => _error;
  String? get userId => _user?.uid;

  Future<void> _onAuthChanged(fb.User? user) async {
    _isLoading = true;
    notifyListeners();

    _user = user;
    if (user != null) {
      await fetchUserData();
    } else {
      _clearLocalData();
    }
    
    _isLoading = false;
    notifyListeners();
  }

  void _clearLocalData() {
    _user = null;
    _role = null;
    _userName = null;
    _userModel = null;
    _error = null;
  }

  Future<void> fetchUserData() async {
    if (_user == null) return;
    try {
      final doc = await _firestore.collection('users').doc(_user!.uid).get();
      if (doc.exists) {
        _userModel = User.fromFirestore(doc); 
        final data = doc.data()!;
        _userName = data['fullName'] ?? data['name'] ?? "Kullanıcı";
        
        String? roleName = data['role'];
        _role = UserRole.values.firstWhere(
          (e) => e.name == roleName,
          orElse: () => UserRole.student,
        );
      }
    } catch (e) {
      debugPrint('Veri yükleme hatası: $e');
      _error = "Veriler alınırken bir hata oluştu.";
    }
    notifyListeners();
  }

  // --- 🌟 6. MADDE: PUANLAMA SİSTEMİ (LOGIC) ---
  // Bu metod, hedef kullanıcının puanlarını atomik olarak günceller.
  Future<void> submitRating(String targetUserId, double rating) async {
    try {
      final userDoc = _firestore.collection('users').doc(targetUserId);

      await _firestore.runTransaction((transaction) async {
        DocumentSnapshot snapshot = await transaction.get(userDoc);

        if (!snapshot.exists) {
          throw Exception("Kullanıcı bulunamadı!");
        }

        Map<String, dynamic> data = snapshot.data() as Map<String, dynamic>;
        
        // Mevcut değerleri al, yoksa default değerler kullan
        double currentTotalStars = (data['totalStars'] as num?)?.toDouble() ?? 0.0;
        int currentReviewCount = data['reviewCount'] ?? 0;

        // Transaction ile güvenli güncelleme
        transaction.update(userDoc, {
          'totalStars': currentTotalStars + rating,
          'reviewCount': currentReviewCount + 1,
        });
      });
      
      // Kendi verimizi de tazeleyelim (Eğer kendimize bakıyorsak veya global state için)
      await fetchUserData(); 
    } catch (e) {
      debugPrint("Puanlama hatası: $e");
      rethrow;
    }
  }

  Future<bool> login({required String email, required String password}) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      await _auth.signInWithEmailAndPassword(
        email: email, 
        password: password
      ).timeout(const Duration(seconds: 15));

      await fetchUserData();
      return true;
    } on fb.FirebaseAuthException catch (e) {
      _error = _getFirebaseErrorMessage(e.code);
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> register({
    required String fullName,
    required String email,
    required String password,
    required UserRole role,
  }) async {
    // --- 🛡️ KAĞAN'IN 1. MADDESİ İÇİN ÖN HAZIRLIK ---
    // if (!email.endsWith('.edu.tr')) {
    //   _error = "Sadece .edu.tr uzantılı üniversite e-postası ile kayıt olabilirsiniz.";
    //   return false;
    // }

    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      fb.UserCredential credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      ).timeout(const Duration(seconds: 20));

      await _firestore.collection('users').doc(credential.user!.uid).set({
        'fullName': fullName,
        'email': email,
        'role': role.name,
        'wallet': 0.0,
        'isVerified': false, // Varsayılan olarak onaysız başlar
        'totalStars': 0.0,
        'reviewCount': 0,
        'createdAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      await fetchUserData();
      return true;
    } on fb.FirebaseAuthException catch (e) {
      _error = _getFirebaseErrorMessage(e.code);
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    try {
      _isLoading = true;
      notifyListeners();
      await _auth.signOut();
      _clearLocalData();
      _isLoading = false;
      notifyListeners(); 
    } catch (e) {
      debugPrint("Çıkış hatası: $e");
    }
  }

  String _getFirebaseErrorMessage(String code) {
    switch (code) {
      case 'user-not-found': return 'Bu e-posta ile kayıtlı bir kullanıcı bulunamadı.';
      case 'wrong-password': return 'Hatalı şifre girdiniz.';
      case 'invalid-email': return 'Geçersiz bir e-posta adresi girdiniz.';
      case 'email-already-in-use': return 'Bu e-posta adresi zaten kullanımda.';
      case 'network-request-failed': return 'İnternet bağlantınızı kontrol edin.';
      case 'too-many-requests': return 'Çok fazla deneme yaptınız. Lütfen sonra deneyin.';
      default: return 'Bir kimlik doğrulama hatası oluştu.';
    }
  }
}