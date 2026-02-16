import 'package:cloud_firestore/cloud_firestore.dart';

class ApplicationService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<void> sendApplication({
    required String jobId,
    required String studentId,
    required String studentName,
    required String jobTitle,
  }) async {
    await _db.collection('applications').add({
      'jobId': jobId,
      'studentId': studentId,
      'studentName': studentName,
      'jobTitle': jobTitle,
      'status': 'pending', // 'pending', 'accepted', 'rejected'
      'createdAt': FieldValue.serverTimestamp(),
    });
  }
}