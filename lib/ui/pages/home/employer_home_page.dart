import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../models/job.dart';
import '../../../providers/job_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../widgets/kalb_dialog.dart'; // ✅ KalbDialog eklendi
import '../auth/login_page.dart';
import '../home/notifications_page.dart';
import '../jobs/job_create_page.dart';
import '../jobs/employer_job_applications_page.dart';

class EmployerHomePage extends StatelessWidget {
  const EmployerHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final jobProvider = context.watch<JobProvider>();
    
    // 🔥 7. MADDE: ONAY DURUMU KONTROLÜ
    final bool isVerified = auth.userModel?.isVerified ?? false;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: Image.asset('assets/images/k.png', height: 28),
        leading: IconButton(
          icon: const Icon(Icons.logout_outlined, color: Colors.black, size: 20),
          onPressed: () => _showLogoutDialog(context, auth),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none_rounded, color: Colors.black, size: 22),
            onPressed: () => Navigator.push(
              context, 
              MaterialPageRoute(builder: (_) => const NotificationsPage())
            ),
          ),
          const SizedBox(width: 8),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: Colors.grey.shade100, height: 1),
        ),
      ),
      body: StreamBuilder<List<Job>>(
        stream: jobProvider.jobsStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Colors.black, strokeWidth: 2));
          }

          if (!snapshot.hasData || snapshot.data == null) {
            return _buildEmptyState(context, isVerified);
          }

          final myJobs = snapshot.data!.where((j) => j.employerId == auth.userId).toList();

          if (myJobs.isEmpty) {
            return _buildEmptyState(context, isVerified);
          }

          return RefreshIndicator(
            onRefresh: () async => jobProvider.notifyListeners(),
            color: Colors.black,
            child: ListView.builder(
              padding: const EdgeInsets.only(top: 16, bottom: 100),
              itemCount: myJobs.length,
              itemBuilder: (context, index) {
                return _buildEmployerJobCard(context, myJobs[index], jobProvider);
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        // 🔥 7. MADDE: İLAN EKLEME KISITLAMASI
        onPressed: () {
          if (isVerified) {
            Navigator.push(context, MaterialPageRoute(builder: (context) => const JobCreatePage()));
          } else {
            KalbDialog.show(
              context: context,
              title: "HESAP ONAYLANMADI",
              message: "Yeni ilan yayınlayabilmek için profilinden esnaf belgeni/kimliğini doğrulamalı ve onay beklemelisin.",
            );
          }
        },
        backgroundColor: isVerified ? Colors.black : Colors.orange.shade800,
        elevation: 0, 
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        icon: Icon(isVerified ? Icons.add : Icons.lock_outline, color: Colors.white, size: 20),
        label: Text(
          isVerified ? "YENİ İLAN" : "HESABI DOĞRULA", 
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 12, letterSpacing: 1)
        ),
      ),
    );
  }

  Widget _buildEmployerJobCard(BuildContext context, Job job, JobProvider provider) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF0F0F0), width: 1.2),
      ),
      child: Column(
        children: [
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            title: Text(
              job.title.toUpperCase(),
              style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13, letterSpacing: 0.5),
            ),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(
                children: [
                  _statusBadge(job.status),
                  const SizedBox(width: 12),
                  Text(
                    "₺${job.wage}",
                    style: const TextStyle(color: Colors.black, fontWeight: FontWeight.w800, fontSize: 14),
                  ),
                ],
              ),
            ),
            trailing: const Icon(Icons.arrow_forward_ios, color: Colors.black12, size: 14),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => EmployerJobApplicationsPage(job: job))),
          ),
          const Divider(height: 1, color: Color(0xFFF5F5F5)),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildCardAction(
                  icon: Icons.people_outline,
                  label: "BAŞVURULAR",
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => EmployerJobApplicationsPage(job: job))),
                ),
                _buildCardAction(
                  icon: Icons.delete_outline,
                  label: "SİL",
                  color: Colors.red.shade700,
                  onTap: () => _showDeleteConfirm(context, provider, job.id),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _statusBadge(String status) {
    bool isActive = status.toLowerCase() == 'active' || status == 'aktif';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: isActive ? Colors.black : Colors.grey.shade100,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        isActive ? "YAYINDA" : "TAMAMLANDI",
        style: TextStyle(
          color: isActive ? Colors.white : Colors.grey.shade500, 
          fontSize: 8, 
          fontWeight: FontWeight.w900, 
          letterSpacing: 0.5
        ),
      ),
    );
  }

  Widget _buildCardAction({required IconData icon, required String label, required VoidCallback onTap, Color color = Colors.black87}) {
    return TextButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 16, color: color),
      label: Text(
        label, 
        style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 0.5)
      ),
    );
  }

  void _showDeleteConfirm(BuildContext context, JobProvider provider, String jobId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text("İLANI SİL", style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15)),
        content: const Text("Bu ilanı kalıcı olarak silmek istediğinizden emin misiniz?", style: TextStyle(fontSize: 13, color: Colors.grey)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("VAZGEÇ", style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold, fontSize: 12))),
          TextButton(
            onPressed: () {
              provider.deleteJob(jobId);
              Navigator.pop(context);
            },
            child: const Text("SİL", style: TextStyle(color: Colors.red, fontWeight: FontWeight.w900, fontSize: 12)),
          ),
        ],
      ),
    );
  }

  void _showLogoutDialog(BuildContext context, AuthProvider auth) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text("ÇIKIŞ YAP", style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15)),
        content: const Text("Hesabınızdan çıkış yapılacaktır.", style: TextStyle(fontSize: 13, color: Colors.grey)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("İPTAL", style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold, fontSize: 12))),
          TextButton(
            onPressed: () async {
              await auth.logout();
              if (context.mounted) {
                Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const LoginPage()), (r) => false);
              }
            },
            child: const Text("ÇIKIŞ YAP", style: TextStyle(color: Colors.black, fontWeight: FontWeight.w900, fontSize: 12)),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, bool isVerified) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.add_business_outlined, size: 64, color: Colors.grey.shade100),
          const SizedBox(height: 24),
          const Text(
            "HENÜZ BİR İLANINIZ YOK",
            style: TextStyle(color: Colors.black, fontWeight: FontWeight.w900, fontSize: 11, letterSpacing: 2),
          ),
          const SizedBox(height: 32),
          ElevatedButton(
            onPressed: () {
              if (isVerified) {
                Navigator.push(context, MaterialPageRoute(builder: (context) => const JobCreatePage()));
              } else {
                KalbDialog.show(
                  context: context,
                  title: "HESAP ONAYLANMADI",
                  message: "İlan oluşturabilmek için önce belgelerinizi yükleyip onay almalısınız.",
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: isVerified ? Colors.black : Colors.orange.shade800,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              elevation: 0,
            ),
            child: Text(
              isVerified ? "İLK İLANINI OLUŞTUR" : "HESABINI DOĞRULA", 
              style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 11, letterSpacing: 1)
            ),
          )
        ],
      ),
    );
  }
}