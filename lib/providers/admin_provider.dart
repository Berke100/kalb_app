import 'package:flutter/material.dart'; // ChangeNotifier için eklendi
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminProvider with ChangeNotifier { // 👈 'with ChangeNotifier' eklendi, hata buradan kaynaklanıyordu
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  bool _isProcessing = false;
  bool get isProcessing => _isProcessing;

  // İşlem durumunu güncellemek için yardımcı metod
  void _setProcessing(bool value) {
    _isProcessing = value;
    notifyListeners();
  }

  // ================= KULLANICI ONAYLA =================
  Future<void> approveUser(String uid) async {
    try {
      _setProcessing(true);
      
      await _firestore.collection('users').doc(uid).update({
        'isVerified': true,
      });

      await _firestore.collection('pending_verifications').doc(uid).delete();
      
      _setProcessing(false);
    } catch (e) {
      _setProcessing(false);
      rethrow;
    }
  }

  // ================= KULLANICIYI REDDET =================
  Future<void> rejectUser(String uid, String reason) async {
    try {
      _setProcessing(true);

      // 1. Kullanıcının belge durumunu sıfırla
      await _firestore.collection('users').doc(uid).update({
        'isDocUploaded': false,
        'isVerified': false,
      });

      // 2. Bekleyenler listesinden kaldır
      await _firestore.collection('pending_verifications').doc(uid).delete();

      // 3. Loglara reddetme sebebini kaydet
      await _firestore.collection('logs').add({
        'type': 'VERIFICATION_REJECTED',
        'targetUid': uid,
        'reason': reason,
        'timestamp': FieldValue.serverTimestamp(),
      });

      _setProcessing(false);
    } catch (e) {
      _setProcessing(false);
      rethrow;
    }
  }
}