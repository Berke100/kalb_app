import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';
import '../../../providers/job_provider.dart';
import '../../../models/job.dart';
import '../home/job_detail_page.dart'; // ⚠️ Yolun doğruluğunu kontrol et (Örn: ../jobs/job_detail_page.dart olabilir)

class MapViewPage extends StatefulWidget {
  const MapViewPage({super.key});

  @override
  State<MapViewPage> createState() => _MapViewPageState();
}

class _MapViewPageState extends State<MapViewPage> {
  // Harita stili: POI (Point of Interest) yani ilgi noktalarını gizleyerek sade bir görünüm sunar.
  final String _mapStyle = '''[ { "featureType": "poi", "stylers": [ { "visibility": "off" } ] } ]''';
  
  // Google Map controller'ı ileride haritayı programatik olarak hareket ettirmek istersen diye saklıyoruz.
  GoogleMapController? _mapController;

  @override
  Widget build(BuildContext context) {
    // watch kullanımı StreamBuilder ile çakışabilir, read veya select daha stabildir ancak jobsStream zaten tetikliyor.
    final jobProvider = context.read<JobProvider>(); 

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          "YAKININDAKİ İŞLER",
          style: TextStyle(
            color: Colors.black, 
            fontSize: 11, 
            fontWeight: FontWeight.w900, 
            letterSpacing: 1.5
          ),
        ),
        centerTitle: true,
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

          final jobs = snapshot.data ?? [];

          if (jobs.isEmpty) {
            return _buildEmptyState();
          }

          // 📍 İlanları Harita İşaretçilerine Dönüştür
          final Set<Marker> markers = jobs.map((job) {
            return Marker(
              markerId: MarkerId(job.id),
              position: LatLng(job.latitude, job.longitude),
              infoWindow: InfoWindow(
                title: job.title.toUpperCase(),
                snippet: "₺${job.wage} - Detaylar için tıkla",
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => JobDetailPage(job: job)),
                  );
                },
              ),
              // Azure rengi "Kalb" markasının modern duruşuna yakışır bir ton.
              icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
            );
          }).toSet();

          return GoogleMap(
            initialCameraPosition: const CameraPosition(
              target: LatLng(40.743, 30.334), // Sakarya (Üniversite Çevresi)
              zoom: 13.5,
            ),
            markers: markers,
            myLocationEnabled: true, 
            myLocationButtonEnabled: true,
            mapType: MapType.normal,
            zoomControlsEnabled: false,
            onMapCreated: (GoogleMapController controller) {
              _mapController = controller;
              _mapController?.setMapStyle(_mapStyle);
            },
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.map_outlined, color: Colors.grey.shade200, size: 64),
          const SizedBox(height: 16),
          const Text(
            "BU BÖLGEDE HENÜZ İLAN YOK",
            style: TextStyle(color: Colors.grey, fontWeight: FontWeight.w900, fontSize: 10, letterSpacing: 1),
          ),
        ],
      ),
    );
  }
}