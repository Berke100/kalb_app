import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/job_provider.dart';
import '../../../providers/auth_provider.dart';
import 'employer_job_applications_page.dart'; // Yeni oluşturacağımız sayfa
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
      backgroundColor: Colors.white, // Saf beyaz arka plan
      appBar: AppBar(
        title: const Text("İLANLARIM", style: TextStyle(color: Colors.black, fontSize: 13, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      body: RefreshIndicator(
        onRefresh: () async => _refreshJobs(),
        color: Colors.black,
        child: jobProvider.isLoading 
          ? const Center(child: CircularProgressIndicator(color: Colors.black))
          : jobs.isEmpty
            ? _buildEmptyState()
            : ListView.builder(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 100),
                itemCount: jobs.length,
                itemBuilder: (context, index) {
                  final job = jobs[index];
                  final bool isActive = job.status.toLowerCase() == 'active' || job.status == 'Aktif';

                  return Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade100, width: 1.5),
                    ),
                    child: InkWell(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => EmployerJobApplicationsPage(job: job), // Job nesnesini bütün yolluyoruz
                        ),
                      ),
                      borderRadius: BorderRadius.circular(12),
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(job.title.toUpperCase(), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15, letterSpacing: -0.5)),
                                  const SizedBox(height: 6),
                                  Text("₺${job.wage}", style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.bold, fontSize: 13)),
                                  const SizedBox(height: 12),
                                  _buildStatusBadge(isActive),
                                ],
                              ),
                            ),
                            _buildTrailingActions(context, job, isActive),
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
        label: const Text('YENİ İLAN YAYINLA', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11, letterSpacing: 1)),
        icon: const Icon(Icons.add, color: Colors.white, size: 18),
        backgroundColor: Colors.black, // Monokrom Siyah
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
          Icon(Icons.assignment_late_outlined, size: 48, color: Colors.grey.shade200),
          const SizedBox(height: 16),
          const Text('Henüz bir ilan yayınlamadınız.', style: TextStyle(color: Colors.grey, fontSize: 14)),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(bool isActive) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: isActive ? Colors.black : Colors.grey.shade100,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        isActive ? "YAYINDA" : "DURDURULDU",
        style: TextStyle(color: isActive ? Colors.white : Colors.grey, fontSize: 9, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildTrailingActions(BuildContext context, dynamic job, bool isActive) {
    return Column(
      children: [
        IconButton(
          icon: Icon(isActive ? Icons.visibility_off_outlined : Icons.visibility_outlined, color: Colors.black, size: 20),
          onPressed: () => context.read<JobProvider>().toggleJobStatus(job.id, isActive),
        ),
        IconButton(
          icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 20),
          onPressed: () => _confirmDelete(context, job.id),
        ),
      ],
    );
  }

  void _confirmDelete(BuildContext context, String jobId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        title: const Text('İLANı SİL', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        content: const Text('Bu işlem geri alınamaz. Emin misiniz?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('İPTAL', style: TextStyle(color: Colors.grey))),
          TextButton(
            onPressed: () {
              context.read<JobProvider>().deleteJob(jobId);
              Navigator.pop(context);
            },
            child: const Text('SİL', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}