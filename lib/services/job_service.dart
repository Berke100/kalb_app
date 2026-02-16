import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/job.dart';

class JobService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // 📝 Yeni İlan Yayınla (İşveren için)
  Future<void> addJob(Job job) async {
    try {
      // Senin toFirestore() metodunu kullanıyoruz
      await _firestore.collection('jobs').add(job.toFirestore());
    } catch (e) {
      print("İlan yayınlanırken hata oluştu: $e");
    }
  }

  // 📡 Aktif İlanları Dinle (Öğrenci Listesi/Haritası için)
  Stream<List<Job>> streamActiveJobs() {
    return _firestore
        .collection('jobs')
        .where('status', isEqualTo: 'active')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Job.fromFirestore(doc)) // Senin factory metodun
            .toList());
  }

  // 🛠️ İlan Durumunu Güncelle (Aktif/Pasif)
  Future<void> updateJobStatus(String jobId, String newStatus) async {
    await _firestore.collection('jobs').doc(jobId).update({'status': newStatus});
  }
}