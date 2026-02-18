import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart'; // Tarih formatlama için gerekli

class LogScreen extends StatelessWidget {
  const LogScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          "SİSTEM LOGLARI",
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: 2.0),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: Colors.grey.shade100, height: 1),
        ),
      ),
      body: StreamBuilder<QuerySnapshot>(
        // Logları en yeni en üstte olacak şekilde dinliyoruz
        stream: FirebaseFirestore.instance
            .collection("logs")
            .orderBy("timestamp", descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Colors.black));
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text("Henüz bir log kaydı bulunmuyor.", style: TextStyle(color: Colors.grey, fontSize: 13)),
            );
          }

          final logs = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 16),
            itemCount: logs.length,
            itemBuilder: (context, index) {
              final log = logs[index].data() as Map<String, dynamic>;
              
              // Veri alanlarını güvenli bir şekilde alıyoruz
              final String type = (log["type"] ?? log["action"] ?? "Bilinmiyor").toString().toUpperCase();
              final Timestamp? ts = log["timestamp"] as Timestamp?;
              final String dateStr = ts != null 
                  ? DateFormat('dd.MM.yyyy HH:mm').format(ts.toDate()) 
                  : "Tarih Belirsiz";
              
              // İşlem detayını hazırlıyoruz (Örn: Transfer miktarı veya kullanıcı ID)
              final String detail = log["data"]?.toString() ?? log["amount"]?.toString() ?? "";

              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFFDFDFD),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFF5F5F5)),
                ),
                child: ListTile(
                  leading: Icon(
                    _getLogIcon(type),
                    size: 20,
                    color: Colors.black,
                  ),
                  title: Text(
                    type,
                    style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 11, letterSpacing: 0.5),
                  ),
                  subtitle: Text(
                    "$dateStr ${detail.isNotEmpty ? '\n$detail' : ''}",
                    style: const TextStyle(fontSize: 10, color: Colors.grey, height: 1.5),
                  ),
                  isThreeLine: detail.isNotEmpty,
                ),
              );
            },
          );
        },
      ),
    );
  }

  // Log tipine göre ikon belirleyen yardımcı fonksiyon
  IconData _getLogIcon(String type) {
    if (type.contains("TRANSFER")) return Icons.swap_horiz_rounded;
    if (type.contains("AUTH") || type.contains("LOGIN")) return Icons.enhanced_encryption_rounded;
    if (type.contains("DOC") || type.contains("VERIFY")) return Icons.verified_user_rounded;
    return Icons.history_rounded;
  }
}