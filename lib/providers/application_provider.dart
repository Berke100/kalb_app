import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/application.dart';
import '../models/job.dart';

class ApplicationProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  List<Application> _applications = [];
  List<Application> get applications => _applications;
  
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  /// 🎓 ÖĞRENCİ: Kendi başvurularını anlık dinler
  /// ✅ RÖTUŞ: UI'daki 'userApplicationsStream' hatasını çözmek için isim eşlendi.
  Stream<List<Application>> userApplicationsStream(String studentId) {
    return _firestore
        .collection('applications')
        .where('studentId', isEqualTo: studentId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => Application.fromFirestore(doc)).toList());
  }

  /// 💼 İŞVEREN: İlana gelen başvuruları canlı dinlemek için
  Stream<List<Application>> jobApplicationsStream(String jobId) {
    return _firestore
        .collection('applications')
        .where('jobId', isEqualTo: jobId)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => Application.fromFirestore(doc)).toList());
  }

  /// 🔍 Kullanıcı bu işe başvurdu mu?
  Future<bool> hasUserApplied(String jobId, String studentId) async {
    final snap = await _firestore
        .collection('applications')
        .where('jobId', isEqualTo: jobId)
        .where('studentId', isEqualTo: studentId)
        .limit(1)
        .get();
    return snap.docs.isNotEmpty;
  }

  /// 📝 YENİ BAŞVURU YAP
  Future<void> applyToJob(Job job, String userId, String userName) async {
    _isLoading = true;
    notifyListeners();

    try {
      if (await hasUserApplied(job.id, userId)) {
        _isLoading = false;
        notifyListeners();
        return;
      }

      final doc = _firestore.collection('applications').doc();

      final applicationData = {
        'id': doc.id,
        'jobId': job.id,
        'jobTitle': job.title,           
        'employerName': job.employerName, 
        'studentName': userName,         
        'wage': job.wage,                
        'studentId': userId,
        'employerId': job.employerId,
        'status': 'pending',
        'createdAt': FieldValue.serverTimestamp(),
      };

      await _firestore.runTransaction((transaction) async {
        transaction.set(doc, applicationData);

        DocumentReference empNotifyRef = _firestore
            .collection('users')
            .doc(job.employerId)
            .collection('notifications')
            .doc();

        transaction.set(empNotifyRef, {
          'title': 'Yeni Başvuru! 📝',
          'body': '"${job.title}" ilanı için yeni bir başvuru aldınız.',
          'timestamp': FieldValue.serverTimestamp(),
          'isRead': false,
          'type': 'application',
        });
      });
      
    } catch (e) {
      debugPrint("Başvuru hatası: $e");
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// ⚙️ DURUM GÜNCELLE (Kabul Et / Reddet)
  Future<void> updateApplicationStatus({
    required String applicationId,
    required String status, 
  }) async {
    try {
      await _firestore.collection('applications').doc(applicationId).update({
        'status': status,
      });
      notifyListeners();
    } catch (e) {
      debugPrint("Durum güncelleme hatası: $e");
    }
  }

  /// 🏁 İŞİ TAMAMLA VE ÖDEME YAP
  Future<void> completeJob({
    required String applicationId,
    required String jobId,
    required String studentId,
    required String wage,
  }) async {
    try {
      final double miktar = double.tryParse(wage.replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0.0;

      await _firestore.runTransaction((transaction) async {
        DocumentReference appRef = _firestore.collection('applications').doc(applicationId);
        DocumentReference jobRef = _firestore.collection('jobs').doc(jobId);
        DocumentReference walletRef = _firestore.collection('wallets').doc(studentId);

        transaction.update(appRef, {'status': 'completed'});
        transaction.update(jobRef, {'status': 'completed'}); 

        transaction.set(walletRef, {
          'balance': FieldValue.increment(miktar),
          'lastUpdate': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));

        DocumentReference historyRef = walletRef.collection('transactions').doc();
        transaction.set(historyRef, {
          'description': 'İş Tamamlandı Ödemesi',
          'amount': miktar,
          'createdAt': FieldValue.serverTimestamp(),
          'type': 'income',
          'status': 'success',
        });
      });

      notifyListeners();
    } catch (e) {
      debugPrint("Ödeme hatası: $e");
      rethrow;
    }
  }
}