import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/job_provider.dart';
import '../../../models/job.dart';
import '../jobs/job_detail_page.dart';

class StudentHomePage extends StatefulWidget {
  const StudentHomePage({super.key});

  @override
  State<StudentHomePage> createState() => _StudentHomePageState();
}

class _StudentHomePageState extends State<StudentHomePage> {
  String _selectedCategory = 'Tümü';
  final List<String> _categories = ['Tümü', 'Kurye', 'Garsonluk', 'Tanıtım', 'Ofis', 'Anket', 'Ders Notu'];
  
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = "";

  @override
  Widget build(BuildContext context) {
    final jobProvider = context.watch<JobProvider>();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Image.asset('assets/images/k.png', height: 28), 
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none_rounded, color: Colors.black), 
            onPressed: () {
              // Bildirimler sayfasına yönlendirme eklenebilir
            }
          )
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: Colors.grey.shade50, height: 1),
        ),
      ),
      body: Column(
        children: [
          _buildSearchBar(),
          _buildCategoryMenu(),
          Expanded(
            child: StreamBuilder<List<Job>>(
              stream: jobProvider.jobsStream(category: _selectedCategory),
              builder: (context, snapshot) {
                // 🌀 SKELETON LOADING: Veri beklenirken parlayan kartlar gösterilir
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                    itemCount: 5,
                    itemBuilder: (context, index) => const KalbSkeleton(),
                  );
                }

                // Arama filtresi uygulaması
                final allJobs = snapshot.data ?? [];
                final jobs = allJobs.where((job) {
                  final matchesSearch = job.title.toLowerCase().contains(_searchQuery.toLowerCase()) || 
                                       job.description.toLowerCase().contains(_searchQuery.toLowerCase());
                  return matchesSearch;
                }).toList();

                if (jobs.isEmpty) {
                  return _buildEmptyState();
                }

                return RefreshIndicator(
                  onRefresh: () async => jobProvider.loadUserLocation(),
                  color: Colors.black,
                  backgroundColor: Colors.white,
                  child: ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                    itemCount: jobs.length,
                    itemBuilder: (context, index) => _buildJobCard(jobs[index]),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 4),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFFF8F8F8),
          borderRadius: BorderRadius.circular(12),
        ),
        child: TextField(
          controller: _searchController,
          onChanged: (value) => setState(() => _searchQuery = value),
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          decoration: InputDecoration(
            hintText: "İş başlığı veya açıklama ara...",
            hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 12),
            prefixIcon: const Icon(Icons.search, color: Colors.black, size: 18),
            suffixIcon: _searchQuery.isNotEmpty 
                ? IconButton(
                    icon: const Icon(Icons.close, size: 16, color: Colors.grey),
                    onPressed: () {
                      _searchController.clear();
                      setState(() => _searchQuery = "");
                    },
                  )
                : null,
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(vertical: 14),
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryMenu() {
    return Container(
      height: 36,
      margin: const EdgeInsets.symmetric(vertical: 16),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: _categories.length,
        itemBuilder: (context, index) {
          final cat = _categories[index];
          final isSelected = _selectedCategory == cat;
          return GestureDetector(
            onTap: () => setState(() => _selectedCategory = cat),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 18),
              decoration: BoxDecoration(
                color: isSelected ? Colors.black : const Color(0xFFF8F8F8),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: isSelected ? Colors.black : Colors.transparent),
              ),
              child: Center(
                child: Text(
                  cat, 
                  style: TextStyle(
                    color: isSelected ? Colors.white : Colors.grey.shade600, 
                    fontSize: 10, 
                    fontWeight: isSelected ? FontWeight.w900 : FontWeight.w600,
                    letterSpacing: 0.5
                  )
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildJobCard(Job job) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context, 
        MaterialPageRoute(builder: (_) => JobDetailPage(job: job))
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 20),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFF0F0F0)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.01), 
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
                    style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13, letterSpacing: -0.2)
                  )
                ),
                Text(
                  "₺${job.wage}", 
                  style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15)
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.location_on_rounded, size: 14, color: Color(0xFF3498DB)),
                const SizedBox(width: 4),
                Text(
                  job.distanceKm != null ? "${job.distanceKm!.toStringAsFixed(1)} km uzakta" : "Mesafe hesaplanıyor...",
                  style: const TextStyle(
                    color: Color(0xFF3498DB), 
                    fontSize: 11, 
                    fontWeight: FontWeight.bold
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              job.description, 
              maxLines: 2, 
              overflow: TextOverflow.ellipsis, 
              style: const TextStyle(color: Colors.grey, fontSize: 12, height: 1.4)
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8F8F8), 
                    borderRadius: BorderRadius.circular(6)
                  ),
                  child: Text(
                    job.type.toUpperCase(), 
                    style: const TextStyle(fontSize: 8, fontWeight: FontWeight.bold, color: Colors.grey)
                  ),
                ),
                Text(
                  job.employerName,
                  style: TextStyle(color: Colors.grey.shade400, fontSize: 10, fontWeight: FontWeight.w500),
                )
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off_rounded, size: 48, color: Colors.grey.shade200),
          const SizedBox(height: 16),
          const Text(
            "ARADIĞINIZ KRİTERDE İLAN BULUNAMADI",
            style: TextStyle(color: Colors.grey, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.2)
          ),
        ],
      ),
    );
  }
}

// 🦴 SKELETON WIDGET: Yükleme sırasında gösterilen parlayan kutular
class KalbSkeleton extends StatelessWidget {
  const KalbSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF8F8F8)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(width: 120, height: 14, color: Colors.grey.shade100),
              Container(width: 40, height: 14, color: Colors.grey.shade100),
            ],
          ),
          const SizedBox(height: 12),
          Container(width: 80, height: 10, color: Colors.grey.shade50),
          const SizedBox(height: 16),
          Container(width: double.infinity, height: 8, color: Colors.grey.shade50),
          const SizedBox(height: 6),
          Container(width: 200, height: 8, color: Colors.grey.shade50),
        ],
      ),
    );
  }
}