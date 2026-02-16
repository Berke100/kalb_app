import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/notification_model.dart';

class NotificationProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  int _unreadCount = 0;
  int get unreadCount => _unreadCount;

  // 🔔 Bildirimleri dinle ve okunmamış sayısını güncelle
  void listenToNotifications(String userId) {
    _firestore
        .collection('users')
        .doc(userId)
        .collection('notifications')
        .where('isRead', isEqualTo: false)
        .snapshots()
        .listen((snapshot) {
      _unreadCount = snapshot.docs.length;
      notifyListeners();
    });
  }

  // ✅ Tümünü okundu işaretle
  Future<void> markAllAsRead(String userId) async {
    final docs = await _firestore
        .collection('users')
        .doc(userId)
        .collection('notifications')
        .where('isRead', isEqualTo: false)
        .get();

    for (var doc in docs.docs) {
      await doc.reference.update({'isRead': true});
    }
  }
}