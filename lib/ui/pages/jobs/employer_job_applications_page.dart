import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../models/job.dart';
import '../../../providers/application_provider.dart';
import '../../widgets/kalb_dialog.dart';
import '../../widgets/kalb_empty_state.dart';
import '../chat/chat_detail_page.dart'; 
import '../../widgets/pin_entry_dialog.dart';
import '../../../providers/auth_provider.dart';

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
      body: StreamBuilder<List<dynamic>>(
        // ✅ GÜNCELLENDİ: Provider'daki yeni isimlendirme kullanıldı
        stream: ap.getApplicationsForJob(job.id),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Colors.black, strokeWidth: 2));
          }
          
          final apps = snapshot.data ?? [];

          if (apps.isEmpty) {
            return const KalbEmptyState(
              title: "HENÜZ BAŞVURU YOK",
              subtitle: "Bu ilan için henüz bir başvuru yapılmadı.\nİlanın öne çıkması için bekleyebilirsin.",
              icon: Icons.person_search_rounded,
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 12),
            itemCount: apps.length,
            itemBuilder: (context, index) {
              final app = apps[index];
              return _buildApplicationCard(context, app, ap);
            },
          );
        },
      ),
    );
  }

  Widget _buildApplicationCard(BuildContext context, dynamic app, ApplicationProvider ap) {
    // Application modelindeki status'e göre UI değişimi
    bool isPending = app.status == 'pending';
    bool isAccepted = app.status == 'approved' || app.status == 'accepted';
    bool isCompleted = app.status == 'completed';
    bool isRejected = app.status == 'rejected';

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFF5F5F5)),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.01), blurRadius: 10, offset: const Offset(0, 4))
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
                      (app.studentName ?? "İSİMSİZ ÖĞRENCİ").toUpperCase(), 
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
                        receiverId: app.studentId, 
                        receiverName: app.studentName ?? "Öğrenci",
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
            _buildInfoBadge("İŞ TAMAMLANDI VE ÖDENDİ ✅", Colors.green)
          else if (isRejected)
            _buildInfoBadge("BAŞVURU REDDEDİLDİ", Colors.red)
          else
            Row(
              children: [
                if (isPending)
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => ap.updateApplicationStatus(app.id, 'rejected'),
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
                        _showPaymentFlow(context, app, ap);
                      } else {
                        ap.updateApplicationStatus(app.id, 'approved');
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isAccepted ? const Color(0xFF2ECC71) : Colors.black,
                      minimumSize: const Size(0, 52),
                    ),
                    child: Text(
                      isAccepted ? "İŞİ BİTİR VE ÖDEME YAP" : "BAŞVURUYU KABUL ET",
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

  Widget _buildInfoBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      width: double.infinity,
      decoration: BoxDecoration(color: color.withOpacity(0.05), borderRadius: BorderRadius.circular(12)),
      child: Center(
        child: Text(text, 
          style: TextStyle(color: color, fontWeight: FontWeight.w900, fontSize: 10, letterSpacing: 0.5))
      ),
    );
  }

  // ✅ GÜNCELLENDİ: Ödeme yaparken PIN soran güvenli akış
  void _showPaymentFlow(BuildContext context, dynamic app, ApplicationProvider ap) {
    final auth = context.read<AuthProvider>();

    // PIN Kontrolü
    if (auth.userModel?.transactionPin == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Lütfen önce işlem PIN'i belirleyin."))
      );
      return;
    }

    KalbDialog.show(
      context: context,
      title: "ÖDEME ONAYI",
      message: "${app.studentName} kişisine ₺${job.wage} tutarında ödeme yapılacaktır. Onaylıyor musunuz?",
      onPressed: () {
        Navigator.pop(context); // İlk diyaloğu kapat
        
        // 🛡️ PIN Sorgusu
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => PinEntryDialog(
            onConfirm: (pin) async {
              if (auth.verifyPin(pin)) {
                await ap.completeJob(
                  applicationId: app.id,
                  jobId: job.id,
                  studentId: app.studentId,
                  wage: job.wage,
                );
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Ödeme başarıyla gönderildi!"), backgroundColor: Colors.green),
                  );
                }
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Hatalı PIN!"), backgroundColor: Colors.red),
                );
              }
            },
          ),
        );
      },
    );
  }
}