import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/job_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/application_provider.dart';
import 'employer_job_applications_page.dart';
import 'add_job_page.dart';

class EmployerJobsPage extends StatefulWidget {
  const EmployerJobsPage({super.key});

  @override
  State<EmployerJobsPage> createState() => _EmployerJobsPageState();
}

class _EmployerJobsPageState extends State<EmployerJobsPage> {
  @override
  void initState() {
    super.initState();
    // Sayfa açıldığında ilanları tazele
    WidgetsBinding.instance.addPostFrameCallback((_) => _refreshJobs());
  }

  void _refreshJobs() {
    final uid = context.read<AuthProvider>().userId;
    if (uid != null) {
      context.read<JobProvider>().fetchJobsByEmployer(uid);
    }
  }

  @override
  Widget build(BuildContext context) {
    final jobProvider = context.watch<JobProvider>();
    final jobs = jobProvider.jobs;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          "İLANLARIM", 
          style: TextStyle(color: Colors.black, fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: 1.5)
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      body: RefreshIndicator(
        onRefresh: () async => _refreshJobs(),
        color: Colors.black,
        backgroundColor: Colors.white,
        child: jobProvider.isLoading 
          ? const Center(child: CircularProgressIndicator(color: Colors.black))
          : jobs.isEmpty
            ? _buildEmptyState()
            : ListView.builder(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 100),
                itemCount: jobs.length,
                itemBuilder: (context, index) {
                  final job = jobs[index];
                  // Status kontrolü (Case-insensitive)
                  final bool isActive = job.status.toLowerCase() == 'active';

                  return Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.grey.shade100, width: 1.5),
                    ),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => EmployerJobApplicationsPage(job: job),
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    job.title.toUpperCase(), 
                                    style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14, letterSpacing: -0.5)
                                  ),
                                  const SizedBox(height: 6),
                                  Row(
                                    children: [
                                      Text(
                                        "₺${job.wage}", 
                                        style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.w800, fontSize: 13)
                                      ),
                                      const SizedBox(width: 12),
                                      // Başvuru Sayısı Rozeti
                                      StreamBuilder<int>(
                                        stream: context.read<ApplicationProvider>().getApplicationCount(job.id),
                                        builder: (context, snapshot) {
                                          final count = snapshot.data ?? 0;
                                          return Text(
                                            "$count BAŞVURU",
                                            style: TextStyle(color: Colors.grey.shade400, fontSize: 10, fontWeight: FontWeight.w900),
                                          );
                                        }
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  _buildStatusBadge(isActive),
                                ],
                              ),
                            ),
                            _buildTrailingActions(context, job.id, isActive),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AddJobPage())),
        label: const Text('İLAN EKLE', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 11, letterSpacing: 1)),
        icon: const Icon(Icons.add_rounded, color: Colors.white, size: 20),
        backgroundColor: Colors.black,
        elevation: 4,
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.assignment_late_outlined, size: 64, color: Colors.grey.shade100),
          const SizedBox(height: 20),
          const Text(
            'Henüz yayınlanmış bir ilanınız yok.', 
            style: TextStyle(color: Colors.grey, fontSize: 13, fontWeight: FontWeight.w600)
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(bool isActive) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: isActive ? Colors.black : Colors.grey.shade100,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        isActive ? "YAYINDA" : "DURAKLATILDI",
        style: TextStyle(
          color: isActive ? Colors.white : Colors.grey.shade400, 
          fontSize: 9, 
          fontWeight: FontWeight.w900,
          letterSpacing: 0.5
        ),
      ),
    );
  }

  Widget _buildTrailingActions(BuildContext context, String jobId, bool isActive) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          icon: Icon(
            isActive ? Icons.pause_circle_outline_rounded : Icons.play_circle_outline_rounded, 
            color: Colors.black, 
            size: 24
          ),
          onPressed: () => context.read<JobProvider>().toggleJobStatus(jobId, isActive),
          tooltip: isActive ? "Duraklat" : "Yayına Al",
        ),
        IconButton(
          icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent, size: 24),
          onPressed: () => _confirmDelete(context, jobId),
          tooltip: "Sil",
        ),
      ],
    );
  }

  void _confirmDelete(BuildContext context, String jobId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('İLAN SİLİNSİN Mİ?', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14)),
        content: const Text('Bu ilanı sildiğinizde geri alamazsınız.', style: TextStyle(fontSize: 13, color: Colors.grey)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context), 
            child: const Text('İPTAL', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold))
          ),
          TextButton(
            onPressed: () {
              context.read<JobProvider>().deleteJob(jobId);
              Navigator.pop(context);
            },
            child: const Text('SİL', style: TextStyle(color: Colors.red, fontWeight: FontWeight.w900)),
          ),
        ],
      ),
    );
  }
}