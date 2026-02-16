import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import '../../../models/job.dart';
import '../../../providers/job_provider.dart';
import '../../widgets/kalb_dialog.dart';
import '../home/chat_page.dart';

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
              "BAŞVURULAR", 
              style: TextStyle(color: Colors.black, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.2)
            ),
            SizedBox(height: 2),
            Text(
              "Adayları Değerlendir", 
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
        // 📡 Bu ilana (jobId) gelen tüm başvuruları canlı dinle
        stream: FirebaseFirestore.instance
            .collection('applications')
            .where('jobId', isEqualTo: jobId)
            .orderBy('createdAt', descending: true) // Yeni başvurular en üstte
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
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade100, width: 1),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4))
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: Colors.grey.shade50,
                child: const Icon(Icons.person_outline_rounded, color: Colors.black, size: 20),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      app['studentName'] ?? 'İsimsiz Öğrenci',
                      style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14, letterSpacing: -0.5),
                    ),
                    const SizedBox(height: 2),
                    _buildStatusText(status),
                  ],
                ),
              ),
              // 💬 Sohbet Butonu
              IconButton(
                icon: const Icon(Icons.chat_bubble_outline_rounded, size: 20, color: Colors.black),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ChatPage(
                      receiverId: app['studentId'],
                      receiverName: app['studentName'] ?? "Öğrenci",
                      jobTitle: app['jobTitle'] ?? "İş Detayı",
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (isPending) ...[
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Divider(height: 1, thickness: 0.5),
            ),
            Row(
              children: [
                // ❌ REDDET
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _handleStatusUpdate(docId, 'rejected'),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: Colors.grey.shade200),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: const Text("REDDET", style: TextStyle(color: Colors.grey, fontSize: 10, fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(width: 12),
                // ✅ ONAYLA VE ÖDE
                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    onPressed: () async {
                      try {
                        // 💰 JobProvider üzerinden ödemeyi gerçekleştir
                        final double amount = double.tryParse(jobWage.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0.0;
                        
                        await jp.completePayment(
                          studentId: app['studentId'],
                          jobId: jobId,
                          jobTitle: app['jobTitle'] ?? "Görev",
                          amount: amount,
                        );
                        
                        // Başvuru durumunu 'completed' olarak güncelle
                        await _handleStatusUpdate(docId, 'completed');

                        if (context.mounted) {
                          KalbDialog.show(
                            context: context, 
                            title: "İŞLEM BAŞARILI", 
                            message: "Ödeme yapıldı ve süreç tamamlandı."
                          );
                        }
                      } catch (e) {
                        debugPrint("Ödeme Hatası: $e");
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: const Text("ONAYLA VE ÖDE", style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStatusText(String status) {
    String text = "Onay Bekliyor";
    Color color = Colors.orange;

    if (status == 'completed') {
      text = "Tamamlandı";
      color = Colors.green;
    } else if (status == 'rejected') {
      text = "Reddedildi";
      color = Colors.red;
    } else if (status == 'accepted') {
      text = "Kabul Edildi";
      color = Colors.blue;
    }

    return Text(text, style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w600));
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
          Icon(Icons.people_outline_rounded, size: 40, color: Colors.grey.shade100),
          const SizedBox(height: 16),
          const Text("Henüz başvuru bulunmuyor.", style: TextStyle(color: Colors.grey, fontSize: 13)),
        ],
      ),
    );
  }
}