import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class ApplicationDetailPage extends StatelessWidget {
  final Map<String, dynamic> application; // Kağan burayı Application modeliyle bağlayacak

  const ApplicationDetailPage({super.key, required this.application});

  @override
  Widget build(BuildContext context) {
    // Demo veriler (Kağan gelince bunlar application nesnesinden gelecek)
    final String status = application['status'] ?? 'pending'; 
    final String jobTitle = application['jobTitle'] ?? 'İş Başlığı';
    final String employerNote = application['employerNote'] ?? 'İşveren henüz bir not bırakmadı.';

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("BAŞVURU DETAYI"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 🏁 Durum Çizelgesi (Stepper Mantığı)
                  _buildStatusStepper(status),
                  
                  const SizedBox(height: 40),
                  
                  Text(
                    jobTitle.toUpperCase(),
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, letterSpacing: -0.5),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Başvuru Tarihi: ${DateFormat('dd MMMM yyyy').format(DateTime.now())}",
                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                  
                  const SizedBox(height: 32),
                  const Divider(),
                  const SizedBox(height: 32),
                  
                  const Text(
                    "İŞVERENİN NOTU",
                    style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: Colors.grey, letterSpacing: 1.2),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.grey.shade100),
                    ),
                    child: Text(
                      employerNote,
                      style: const TextStyle(fontSize: 14, height: 1.5, color: Colors.black87),
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          // 💬 Destek / Mesaj Butonu
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 40),
            child: OutlinedButton.icon(
              onPressed: () {
                // Sohbet sayfasına yönlendir
              },
              icon: const Icon(Icons.chat_bubble_outline, size: 18),
              label: const Text("İŞVERENE SORU SOR"),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(double.infinity, 52),
                side: const BorderSide(color: Colors.black, width: 1.2),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusStepper(String status) {
    bool isPending = status == 'pending';
    bool isAccepted = status == 'accepted';
    bool isRejected = status == 'rejected';

    return Row(
      children: [
        _buildStep("Başvuru", true, true),
        _buildStep("İnceleme", !isPending, !isPending),
        _buildStep(isRejected ? "Reddedildi" : "Onay", isAccepted || isRejected, false, isError: isRejected),
      ],
    );
  }

  Widget _buildStep(String title, bool isActive, bool hasLine, {bool isError = false}) {
    return Expanded(
      child: Row(
        children: [
          Column(
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: isActive ? (isError ? Colors.red : Colors.black) : Colors.grey.shade200,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isActive ? Icons.check : Icons.circle,
                  size: 12,
                  color: isActive ? Colors.white : Colors.grey.shade400,
                ),
              ),
              const SizedBox(height: 8),
              Text(title, style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: isActive ? Colors.black : Colors.grey)),
            ],
          ),
          if (hasLine)
            Expanded(
              child: Container(
                height: 2,
                margin: const EdgeInsets.only(bottom: 20),
                color: isActive ? Colors.black : Colors.grey.shade200,
              ),
            ),
        ],
      ),
    );
  }
}