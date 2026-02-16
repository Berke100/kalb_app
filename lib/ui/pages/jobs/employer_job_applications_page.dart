import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../models/job.dart';
import '../../../providers/application_provider.dart';
import '../../widgets/kalb_dialog.dart';
import '../../widgets/kalb_empty_state.dart';
import '../chat/chat_detail_page.dart'; 

class EmployerJobApplicationsPage extends StatelessWidget {
  final Job job;
  const EmployerJobApplicationsPage({super.key, required this.job});

  @override
  Widget build(BuildContext context) {
    final ap = context.read<ApplicationProvider>();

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
          children: [
            const Text("BAŞVURULAR", style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
            Text(job.title.toUpperCase(), style: const TextStyle(color: Colors.grey, fontSize: 9, fontWeight: FontWeight.bold)),
          ],
        ),
        centerTitle: true,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('applications')
            .where('jobId', isEqualTo: job.id)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Colors.black, strokeWidth: 2));
          }
          
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const KalbEmptyState(
              title: "HENÜZ BAŞVURU YOK",
              subtitle: "Bu ilan için henüz bir başvuru yapılmadı.\nİlanın öne çıkması için bekleyebilirsin.",
              icon: Icons.person_search_rounded,
            );
          }

          final docs = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 12),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final data = docs[index].data() as Map<String, dynamic>;
              final String appId = docs[index].id;
              final String status = data['status'] ?? 'pending';

              return _buildApplicationCard(context, data, appId, status, ap);
            },
          );
        },
      ),
    );
  }

  Widget _buildApplicationCard(BuildContext context, Map<String, dynamic> app, String appId, String status, ApplicationProvider ap) {
    bool isPending = status == 'pending';
    bool isAccepted = status == 'accepted';
    bool isCompleted = status == 'completed';

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFF5F5F5)),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4))
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: const Color(0xFFF9F9F9),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.person_outline_rounded, color: Colors.black, size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      (app['studentName'] ?? "İSİMSİZ ÖĞRENCİ").toString().toUpperCase(), 
                      style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13, letterSpacing: -0.2)
                    ),
                    const SizedBox(height: 4),
                    const Text("SİSTEME KAYITLI ÖĞRENCİ", style: TextStyle(color: Colors.grey, fontSize: 9, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.chat_bubble_outline_rounded, size: 20, color: Colors.black87),
                onPressed: () {
                  Navigator.push(
                    context, 
                    MaterialPageRoute(
                      builder: (_) => ChatDetailPage(
                        receiverId: app['studentId'], 
                        receiverName: app['studentName'] ?? "Öğrenci", // ✅ Artık tanımlı
                        jobTitle: job.title,
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 20),
            child: Divider(height: 1, thickness: 1, color: Color(0xFFFAFAFA)),
          ),
          
          if (isCompleted)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              width: double.infinity,
              decoration: BoxDecoration(color: const Color(0xFFF0FDF4), borderRadius: BorderRadius.circular(12)),
              child: const Center(
                child: Text("İŞ TAMAMLANDI VE ÖDENDİ ✅", 
                  style: TextStyle(color: Colors.green, fontWeight: FontWeight.w900, fontSize: 10, letterSpacing: 0.5))
              ),
            )
          else
            Row(
              children: [
                if (isPending)
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => ap.updateApplicationStatus(applicationId: appId, status: 'rejected'),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Color(0xFFEEEEEE)),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: const Text("REDDET", style: TextStyle(color: Colors.grey, fontSize: 10, fontWeight: FontWeight.w900)),
                    ),
                  ),
                if (isPending) const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    onPressed: () {
                      if (isAccepted) {
                        _confirmPayment(context, appId, app['studentId'], ap);
                      } else {
                        ap.updateApplicationStatus(applicationId: appId, status: 'accepted');
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isAccepted ? const Color(0xFF2ECC71) : Colors.black,
                      minimumSize: const Size(0, 52),
                    ),
                    child: Text(
                      isAccepted ? "İŞİ ONAYLA VE ÖDE" : "BAŞVURUYU KABUL ET",
                      style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w900),
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  void _confirmPayment(BuildContext context, String appId, String studentId, ApplicationProvider ap) {
    KalbDialog.show(
      context: context,
      title: "ÖDEME ONAYI",
      message: "Öğrencinin işi bitirdiğini onaylıyor musunuz? ₺${job.wage} ödeme cüzdanınızdan aktarılacaktır.",
      onPressed: () async {
        Navigator.pop(context);
        await ap.completeJob(
          applicationId: appId,
          jobId: job.id,
          studentId: studentId,
          wage: job.wage,
        );
      },
    );
  }
}