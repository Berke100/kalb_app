import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/application_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../models/application.dart'; 
import '../../widgets/kalb_empty_state.dart';

class MyApplicationsPage extends StatelessWidget {
  const MyApplicationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.read<AuthProvider>();
    final appProvider = context.watch<ApplicationProvider>();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "BAŞVURULARIM",
          style: TextStyle(color: Colors.black, fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: 1.5),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: StreamBuilder<List<Application>>(
        stream: appProvider.getUserApplications(auth.userId!),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Colors.black, strokeWidth: 2));
          }

          final apps = snapshot.data ?? [];

          if (apps.isEmpty) {
            return const KalbEmptyState(
              title: "HENÜZ BAŞVURU YOK",
              subtitle: "Kalbine göre bir iş bulamadın mı? Hemen ilanları incele ve ilk başvurunu yap!",
              icon: Icons.assignment_late_outlined,
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
            itemCount: apps.length,
            separatorBuilder: (context, index) => const SizedBox(height: 16),
            itemBuilder: (context, index) => _buildApplicationCard(context, apps[index]),
          );
        },
      ),
    );
  }

  Widget _buildApplicationCard(BuildContext context, Application app) {
    Color statusColor;
    String statusText;

    // ✅ HATA DÜZELTİLDİ: Enum tipi String'e çevrilerek kontrol ediliyor
    final String statusString = app.status.toString().split('.').last.toLowerCase();

    switch (statusString) { 
      case 'accepted':
      case 'approved':
        statusColor = Colors.green.shade600;
        statusText = "ONAYLANDI";
        break;
      case 'rejected':
        statusColor = Colors.red.shade600;
        statusText = "REDDEDİLDİ";
        break;
      case 'completed':
        statusColor = Colors.blue.shade600;
        statusText = "TAMAMLANDI";
        break;
      default:
        statusColor = Colors.orange.shade700;
        statusText = "İNCELENİYOR";
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF5F5F5)),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.01), blurRadius: 10, offset: const Offset(0, 4))
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  app.jobTitle.toUpperCase(),
                  style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13, letterSpacing: -0.2),
                ),
                const SizedBox(height: 4),
                // ✅ HATA DÜZELTİLDİ: employerName modelde yoksa boş geç
                const Text(
                  "KALB SİSTEM İLANI",
                  style: TextStyle(color: Colors.grey, fontSize: 10, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(color: statusColor, shape: BoxShape.circle),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      statusText,
                      style: TextStyle(color: statusColor, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 0.5),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (statusString == 'completed')
            const Icon(Icons.check_circle_outline_rounded, color: Colors.blue, size: 20)
          else
            Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Colors.grey.shade300),
        ],
      ),
    );
  }
}