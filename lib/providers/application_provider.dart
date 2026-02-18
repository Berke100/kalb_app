import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/application.dart';
import '../models/job.dart';

class ApplicationProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  // --- 📊 İSTATİSTİK METOTLARI ---

  /// Belirli bir ilana yapılan toplam başvuru sayısını canlı (Stream) olarak getirir.
  /// EmployerJobsPage içindeki hata bu metotla çözülür.
  Stream<int> getApplicationCount(String jobId) {
    return _firestore
        .collection('applications')
        .where('jobId', isEqualTo: jobId)
        .snapshots()
        .map((snapshot) => snapshot.docs.length);
  }

  // --- 🎓 ÖĞRENCİ METOTLARI ---

  /// Öğrencinin kendi başvurularını tarih sırasına göre canlı dinler.
  Stream<List<Application>> getUserApplications(String studentId) {
    return _firestore
        .collection('applications')
        .where('studentId', isEqualTo: studentId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => Application.fromFirestore(doc)).toList());
  }

  /// Kullanıcı bu işe daha önce başvurdu mu kontrol eder.
  Future<bool> hasUserApplied(String jobId, String studentId) async {
    final snap = await _firestore
        .collection('applications')
        .where('jobId', isEqualTo: jobId)
        .where('studentId', isEqualTo: studentId)
        .limit(1)
        .get();
    return snap.docs.isNotEmpty;
  }

  /// İş ilanı detay sayfasından başvuru yapar.
  Future<void> applyToJob(Job job, String userId, String userName) async {
    _isLoading = true;
    notifyListeners();

    try {
      if (await hasUserApplied(job.id, userId)) return;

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

        // İşverene bildirim gönder (Alt koleksiyon yapısı)
        DocumentReference empNotifyRef = _firestore
            .collection('users')
            .doc(job.employerId)
            .collection('notifications')
            .doc();

        transaction.set(empNotifyRef, {
          'title': 'Yeni Başvuru! 📝',
          'body': '"${job.title}" ilanı için ${userName.toUpperCase()} başvurdu.',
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

  // --- 💼 İŞVEREN METOTLARI ---

  /// Bir ilana gelen başvuruları İşveren Paneli için canlı dinler.
  Stream<List<Application>> getApplicationsForJob(String jobId) {
    return _firestore
        .collection('applications')
        .where('jobId', isEqualTo: jobId)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => Application.fromFirestore(doc)).toList());
  }

  /// İşverenin öğrenciyi kabul etmesi veya reddetmesi.
  Future<void> updateApplicationStatus(String applicationId, String status) async {
    try {
      await _firestore.collection('applications').doc(applicationId).update({
        'status': status,
      });
      notifyListeners();
    } catch (e) {
      debugPrint("Durum güncelleme hatası: $e");
      rethrow;
    }
  }

  // --- 🏁 FİNALİZASYON ---

  /// İşi başarıyla tamamlar ve öğrencinin cüzdanına parayı aktarır.
  Future<void> completeJob({
    required String applicationId,
    required String jobId,
    required String studentId,
    required String wage,
  }) async {
    try {
      // Ücreti double formatına temizleyerek çevir (₺ sembolü vb. varsa temizler)
      final double miktar = double.tryParse(wage.replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0.0;

      await _firestore.runTransaction((transaction) async {
        DocumentReference appRef = _firestore.collection('applications').doc(applicationId);
        DocumentReference jobRef = _firestore.collection('jobs').doc(jobId);
        DocumentReference walletRef = _firestore.collection('wallets').doc(studentId);

        // 1. Durumları güncelle
        transaction.update(appRef, {'status': 'completed'});
        transaction.update(jobRef, {'status': 'completed'}); 

        // 2. Öğrenci cüzdanına parayı ekle
        transaction.set(walletRef, {
          'balance': FieldValue.increment(miktar),
          'lastUpdate': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));

        // 3. Cüzdan hareketlerine (transactions) gelir kaydı ekle
        DocumentReference historyRef = walletRef.collection('transactions').doc();
        transaction.set(historyRef, {
          'description': 'İş Tamamlandı Ödemesi',
          'amount': miktar,
          'createdAt': FieldValue.serverTimestamp(),
          'type': 'transfer_received', // Cüzdan sayfasıyla uyumlu tip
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