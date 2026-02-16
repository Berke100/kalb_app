import 'package:cloud_firestore/cloud_firestore.dart';

enum ApplicationStatus { pending, accepted, rejected, completed }

class Application {
  final String id;
  final String jobId;
  final String jobTitle;
  final String studentId;
  final String employerId;
  final ApplicationStatus status;
  final DateTime createdAt;

  Application({
    required this.id,
    required this.jobId,
    required this.jobTitle,
    required this.studentId,
    required this.employerId,
    required this.status,
    required this.createdAt,
  });

  factory Application.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return Application(
      id: doc.id,
      jobId: data['jobId'] ?? '',
      jobTitle: data['jobTitle'] ?? 'İsimsiz İş',
      studentId: data['studentId'] ?? '',
      employerId: data['employerId'] ?? '',
      status: ApplicationStatus.values.firstWhere(
        (e) => e.name == (data['status'] ?? 'pending'),
        orElse: () => ApplicationStatus.pending,
      ),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'jobId': jobId,
      'jobTitle': jobTitle,
      'studentId': studentId,
      'employerId': employerId,
      'status': status.name,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }
}