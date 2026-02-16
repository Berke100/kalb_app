import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../models/job.dart'; 
import '../../../providers/job_provider.dart';
import 'job_detail_page.dart'; // ✅ Aynı klasördeler
import '../../widgets/kalb_empty_state.dart'; // ✅ Yeni empty state eklendi

class StudentJobsPage extends StatefulWidget {
  const StudentJobsPage({super.key});
  @override
  State<StudentJobsPage> createState() => _StudentJobsPageState();
}

class _StudentJobsPageState extends State<StudentJobsPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final jp = context.read<JobProvider>();
      await jp.loadUserLocation(); 
    });
  }

  @override
  Widget build(BuildContext context) {
    final jobProvider = context.watch<JobProvider>();

    return Scaffold(
      backgroundColor: Colors.white,
      body: StreamBuilder<List<Job>>(
        stream: jobProvider.jobsStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Colors.black, strokeWidth: 2));
          }
          
          if (snapshot.hasError) {
            return Center(child: Text("Bir hata oluştu: ${snapshot.error}"));
          }

          final jobs = snapshot.data ?? [];

          // 📭 BOŞ DURUM: Senin yazdığın merkezi widget'ı kullandık
          if (jobs.isEmpty) {
            return const KalbEmptyState(
              title: "İLAN BULUNAMADI",
              subtitle: "Şu an çevrende aktif bir iş ilanı yok.\nDaha sonra tekrar kontrol etmeyi unutma!",
              icon: Icons.search_off_rounded,
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 16),
            itemCount: jobs.length,
            itemBuilder: (context, index) {
              final job = jobs[index];
              final String cleanWage = job.wage.replaceAll(RegExp(r'[^0-9]'), '');

              return GestureDetector(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => JobDetailPage(job: job)),
                ),
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFF5F5F5)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.02), 
                        blurRadius: 10, 
                        offset: const Offset(0, 4)
                      )
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              job.title.toUpperCase(),
                              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900, letterSpacing: -0.2),
                            ),
                          ),
                          Text(
                            "₺$cleanWage",
                            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: Colors.black),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        job.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: Colors.grey.shade600, fontSize: 13, height: 1.4),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.near_me_outlined, size: 14, color: Colors.black54),
                              const SizedBox(width: 6),
                              Text(
                                job.distanceKm != null 
                                  ? "${job.distanceKm!.toStringAsFixed(1)} km mesafede" 
                                  : "Konum hesaplanıyor...",
                                style: const TextStyle(fontSize: 11, color: Colors.black54, fontWeight: FontWeight.w600),
                              ),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: Colors.black,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              job.type.toUpperCase(), 
                              style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: 0.5),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}