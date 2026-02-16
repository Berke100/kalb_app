import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';
import '../../../providers/job_provider.dart';
import '../../../core/constants/map_style.dart';
import '../../../models/job.dart';
import '../home/job_detail_page.dart';

class StudentJobsMapPage extends StatefulWidget {
  const StudentJobsMapPage({super.key});

  @override
  State<StudentJobsMapPage> createState() => _StudentJobsMapPageState();
}

class _StudentJobsMapPageState extends State<StudentJobsMapPage> {
  GoogleMapController? _mapController;

  // Haritadaki pinleri oluşturur
  Set<Marker> _createMarkers(List<Job> jobs) {
    return jobs.map((job) {
      return Marker(
        markerId: MarkerId(job.id),
        position: LatLng(job.latitude, job.longitude),
        infoWindow: InfoWindow(
          title: job.title,
          snippet: "₺${job.wage}",
          onTap: () {
            // İlan detayına git
            Navigator.push(context, MaterialPageRoute(builder: (_) => JobDetailPage(job: job)));
          },
        ),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure), // Daha sonra özel siyah ikonla değiştirilebilir
      );
    }).toSet();
  }

  @override
  Widget build(BuildContext context) {
    final jobProvider = Provider.of<JobProvider>(context);

    return Scaffold(
      body: Stack(
        children: [
          // 📡 StreamBuilder ile Canlı Veri Akışı
          StreamBuilder<List<Job>>(
            stream: jobProvider.jobsStream(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator(color: Colors.black));
              }

              final jobs = snapshot.data ?? [];

              return GoogleMap(
                initialCameraPosition: const CameraPosition(
                  target: LatLng(40.7418, 30.3326), // Sakarya Kampüs merkezli
                  zoom: 14,
                ),
                onMapCreated: (controller) {
                  _mapController = controller;
                  _mapController!.setMapStyle(MapStyle.silverStyle); // Monokrom Stil
                },
                markers: _createMarkers(jobs),
                zoomControlsEnabled: false,
                myLocationButtonEnabled: true,
                myLocationEnabled: true,
              );
            },
          ),
          
          // 🔍 Üst Arama Barı (Tasarımı koruyoruz)
          Positioned(
            top: 50,
            left: 20,
            right: 20,
            child: _buildSearchBar(),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      height: 50,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: const Row(
        children: [
          Icon(Icons.search, color: Colors.black, size: 20),
          SizedBox(width: 12),
          Expanded(
            child: TextField(
              decoration: InputDecoration(
                hintText: "Yakınındaki işleri keşfet...",
                border: InputBorder.none,
                hintStyle: TextStyle(fontSize: 14, color: Colors.grey),
              ),
            ),
          ),
        ],
      ),
    );
  }
}