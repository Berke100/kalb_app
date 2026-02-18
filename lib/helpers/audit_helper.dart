
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuditHelper {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<void> logAction({
    required String action,
    required Map<String, dynamic> data,
  }) async {
    await _firestore.collection('logs').add({
      'uid': _auth.currentUser?.uid,
      'action': action,
      'data': data,
      'timestamp': FieldValue.serverTimestamp(),
    });
  }
}
