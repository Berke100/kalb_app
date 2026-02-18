import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import '../../../providers/job_provider.dart';
import '../../widgets/kalb_dialog.dart';
import '../chat/chat_page.dart';

class EmployerApplicationsPage extends StatelessWidget {
  final String jobId;
  final String jobWage;
  
  const EmployerApplicationsPage({
    super.key, 
    required this.jobId, 
    required this.jobWage
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          children: const [
            Text(
              "BAŞVURU YÖNETİMİ", 
              style: TextStyle(color: Colors.black, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.2)
            ),
            SizedBox(height: 2),
            Text(
              "Adayları Değerlendir ve Onayla", 
              style: TextStyle(color: Colors.grey, fontSize: 10, fontWeight: FontWeight.w500)
            ),
          ],
        ),
        centerTitle: true,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: Colors.grey.shade100, height: 1),
        ),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('applications')
            .where('jobId', isEqualTo: jobId)
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text("Hata: ${snapshot.error}", style: const TextStyle(fontSize: 11)));
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Colors.black, strokeWidth: 2));
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return _buildEmptyState();
          }

          final docs = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 20),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final data = docs[index].data() as Map<String, dynamic>;
              final String docId = docs[index].id;
              return _buildApplicationCard(context, data, docId);
            },
          );
        },
      ),
    );
  }

  Widget _buildApplicationCard(BuildContext context, Map<String, dynamic> app, String docId) {
    final jp = context.read<JobProvider>();
    final String status = app['status'] ?? 'pending';
    final bool isPending = status == 'pending';

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade100),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 15, offset: const Offset(0, 8))
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  _buildProfileAvatar(app['studentName']),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          app['studentName']?.toUpperCase() ?? 'İSİMSİZ ÖĞRENCİ',
                          style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13, letterSpacing: -0.2),
                        ),
                        const SizedBox(height: 4),
                        _buildStatusChip(status),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => _navigateToChat(context, app),
                    icon: const Icon(Icons.chat_bubble_outline_rounded, color: Colors.black, size: 20),
                    style: IconButton.styleFrom(backgroundColor: Colors.grey.shade50),
                  ),
                ],
              ),
            ),
            if (isPending) _buildActionButtons(context, jp, app, docId),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileAvatar(String? name) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Center(
        child: Text(
          name?.substring(0, 1).toUpperCase() ?? "P",
          style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18),
        ),
      ),
    );
  }

  Widget _buildStatusChip(String status) {
    Color color;
    String label;
    
    switch(status) {
      case 'completed': label = "TAMAMLANDI"; color = Colors.green; break;
      case 'rejected': label = "REDDEDİLDİ"; color = Colors.red; break;
      case 'accepted': label = "KABUL EDİLDİ"; color = Colors.blue; break;
      default: label = "ONAY BEKLİYOR"; color = Colors.orange;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(color: color, fontSize: 8, fontWeight: FontWeight.w900, letterSpacing: 0.5),
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context, JobProvider jp, Map<String, dynamic> app, String docId) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      child: Row(
        children: [
          Expanded(
            child: TextButton(
              onPressed: () => _handleStatusUpdate(docId, 'rejected'),
              style: TextButton.styleFrom(foregroundColor: Colors.red.shade400),
              child: const Text("REDDET", style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900)),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: ElevatedButton(
              onPressed: () => _processPayment(context, jp, app, docId),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: const Text("ONAYLA VE ÖDE", style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 0.5)),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _processPayment(BuildContext context, JobProvider jp, Map<String, dynamic> app, String docId) async {
    try {
      final double amount = double.tryParse(jobWage.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0.0;
      
      await jp.completePayment(
        studentId: app['studentId'],
        jobId: jobId,
        jobTitle: app['jobTitle'] ?? "Görev",
        amount: amount,
      );
      
      await _handleStatusUpdate(docId, 'completed');

      if (context.mounted) {
        KalbDialog.show(
          context: context, 
          title: "ÖDEME BAŞARILI", 
          message: "Öğrenciye ödemesi yapıldı ve iş süreci başarıyla kapatıldı."
        );
      }
    } catch (e) {
      debugPrint("Ödeme Hatası: $e");
    }
  }

  void _navigateToChat(BuildContext context, Map<String, dynamic> app) {
    // ✅ receiverId hatasını önlemek için parametrelerin ChatPage constructor'ı ile eşleştiğinden emin ol
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ChatPage(
          receiverId: app['studentId'] ?? "", 
          receiverName: app['studentName'] ?? "Öğrenci",
          jobTitle: app['jobTitle'] ?? "İş Detayı",
        ),
      ),
    );
  }

  Future<void> _handleStatusUpdate(String docId, String status) async {
    await FirebaseFirestore.instance
        .collection('applications')
        .doc(docId)
        .update({'status': status});
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(color: Colors.grey.shade50, shape: BoxShape.circle),
            child: Icon(Icons.people_outline_rounded, size: 32, color: Colors.grey.shade300),
          ),
          const SizedBox(height: 20),
          const Text(
            "HENÜZ BAŞVURU YOK", 
            style: TextStyle(color: Colors.black, fontWeight: FontWeight.w900, fontSize: 11, letterSpacing: 1)
          ),
          const SizedBox(height: 4),
          const Text("İlanın yayınlandığında adaylar burada görünecek.", style: TextStyle(color: Colors.grey, fontSize: 11)),
        ],
      ),
    );
  }
}