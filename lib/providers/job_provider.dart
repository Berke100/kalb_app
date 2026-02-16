import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geolocator/geolocator.dart';
import '../models/job.dart';
import '../services/location_service.dart';
import '../core/utils/distance_utils.dart';

class JobProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  List<Job> _jobs = [];
  List<Job> get jobs => _jobs;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  Position? _userPosition;
  Position? get userPosition => _userPosition;

  JobProvider() {
    loadUserLocation();
  }

  // 📍 Konum Yükleme
  Future<void> loadUserLocation() async {
    try {
      _userPosition = await LocationService.getCurrentPosition();
      notifyListeners();
    } catch (e) {
      debugPrint("❌ Konum alınamadı: $e");
    }
  }

  // 🎓 ÖĞRENCİ: İlanları Canlı Dinle & Mesafeye Göre Sırala
  Stream<List<Job>> jobsStream({String? category}) {
    return _firestore
        .collection('jobs')
        .snapshots()
        .map((snapshot) {
      List<Job> fetchedJobs = snapshot.docs
          .map((e) => Job.fromFirestore(e))
          .where((job) => 
            job.status.toLowerCase() == 'active' || 
            job.status == 'Aktif') 
          .toList();

      if (category != null && category != 'Tümü') {
        fetchedJobs = fetchedJobs.where((j) => j.category == category).toList();
      }

      if (_userPosition != null) {
        for (int i = 0; i < fetchedJobs.length; i++) {
          final dist = calculateDistanceKm(
            _userPosition!.latitude,
            _userPosition!.longitude,
            fetchedJobs[i].latitude,
            fetchedJobs[i].longitude,
          );
          
          fetchedJobs[i] = fetchedJobs[i].copyWith(
            distanceKm: double.parse(dist.toStringAsFixed(2)),
          );
        }
        fetchedJobs.sort((a, b) => (a.distanceKm ?? 999).compareTo(b.distanceKm ?? 999));
      }
      return fetchedJobs;
    });
  }

  // 💰 ÖDEME TAMAMLAMA (Wallets Koleksiyonu ile Senkron)
  Future<void> completePayment({
    required String studentId, 
    required String jobId, 
    required String jobTitle,
    required double amount,
  }) async {
    try {
      final batch = _firestore.batch();
      DocumentReference walletRef = _firestore.collection('wallets').doc(studentId);
      
      batch.update(walletRef, {
        'balance': FieldValue.increment(amount),
        'lastUpdate': FieldValue.serverTimestamp(),
      });

      DocumentReference txRef = walletRef.collection('transactions').doc();
      batch.set(txRef, {
        'amount': amount,
        'type': 'income',
        'status': 'success',
        'description': '$jobTitle - İş Ödemesi',
        'createdAt': FieldValue.serverTimestamp(),
      });

      DocumentReference jobRef = _firestore.collection('jobs').doc(jobId);
      batch.update(jobRef, {'status': 'completed'});

      await batch.commit();
      notifyListeners();
    } catch (e) {
      debugPrint("Ödeme hatası: $e");
      rethrow;
    }
  }

  // 💼 İŞVEREN: Yeni İlan Ekle
  Future<void> addJob(Job job, String employerName) async {
    try {
      _isLoading = true;
      notifyListeners();
      final docRef = _firestore.collection('jobs').doc();
      final newJob = job.copyWith(id: docRef.id, employerName: employerName);
      await docRef.set(newJob.toFirestore());
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  // 💼 İŞVEREN: İlanlarını Getir (EmployerJobPage'in beklediği fonksiyon)
  Future<void> fetchJobsByEmployer(String employerId) async {
    _isLoading = true;
    notifyListeners();
    try {
      final snapshot = await _firestore
          .collection('jobs')
          .where('employerId', isEqualTo: employerId)
          .get();
      _jobs = snapshot.docs.map((e) => Job.fromFirestore(e)).toList();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // 💼 İŞVEREN: İlan Durumunu Değiştir (Aktif/Pasif)
  Future<void> toggleJobStatus(String jobId, bool isCurrentlyActive) async {
    try {
      final statusString = isCurrentlyActive ? 'passive' : 'active';
      await _firestore.collection('jobs').doc(jobId).update({'status': statusString});
      
      int index = _jobs.indexWhere((j) => j.id == jobId);
      if (index != -1) {
        _jobs[index] = _jobs[index].copyWith(status: statusString);
        notifyListeners();
      }
    } catch (e) {
      debugPrint("Durum güncelleme hatası: $e");
    }
  }

  // 💼 İŞVEREN: İlanı Sil
  Future<void> deleteJob(String jobId) async {
    try {
      await _firestore.collection('jobs').doc(jobId).delete();
      _jobs.removeWhere((j) => j.id == jobId);
      notifyListeners();
    } catch (e) {
      debugPrint("İlan silinirken hata oluştu: $e");
    }
  }
}