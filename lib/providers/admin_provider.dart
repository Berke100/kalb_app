import 'package:cloud_firestore/cloud_firestore.dart';

class AdminProvider {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Kullanıcıyı Onayla
  Future<void> approveUser(String uid) async {
    await _firestore.collection('users').doc(uid).update({
      'isVerified': true,
    });

    await _firestore.collection('pending_verifications').doc(uid).delete();
  }

  // ✅ YENİ: Kullanıcıyı Reddet
  Future<void> rejectUser(String uid, String reason) async {
    // 1. Kullanıcının belge durumunu sıfırla
    await _firestore.collection('users').doc(uid).update({
      'isDocUploaded': false,
      'isVerified': false,
      // 'docUrl': FieldValue.delete(), // İstersen eski belgeyi silebilirsin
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
  }
}