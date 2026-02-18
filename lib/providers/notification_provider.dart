import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class NotificationProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ✅ HATA DÜZELTİLDİ: NotificationsPage'in beklediği 'getNotifications' metodu
  Stream<List<QueryDocumentSnapshot>> getNotifications(String userId) {
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('notifications')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs);
  }

  // ✅ HATA DÜZELTİLDİ: Bildirimi okundu olarak işaretleme
  Future<void> markAsRead(String userId, String notificationId) async {
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('notifications')
          .doc(notificationId)
          .update({'isRead': true});
    } catch (e) {
      debugPrint("Bildirim okuma hatası: $e");
    }
  }

  // ✅ HATA DÜZELTİLDİ: Tüm bildirimleri okundu olarak işaretleme
  Future<void> markAllAsRead(String userId) async {
    try {
      final batch = _firestore.batch();
      final query = await _firestore
          .collection('users')
          .doc(userId)
          .collection('notifications')
          .where('isRead', isEqualTo: false)
          .get();

      for (var doc in query.docs) {
        batch.update(doc.reference, {'isRead': true});
      }
      await batch.commit();
      notifyListeners();
    } catch (e) {
      debugPrint("Tümünü okuma hatası: $e");
    }
  }
}