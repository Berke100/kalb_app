import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import '../../../providers/admin_provider.dart';

class AdminScreen extends StatelessWidget {
  const AdminScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // AdminProvider'ı context üzerinden okuyoruz
    final adminProvider = context.read<AdminProvider>();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "ONAY PANELİ",
          style: TextStyle(
            color: Colors.black, 
            fontSize: 12, 
            fontWeight: FontWeight.w900, 
            letterSpacing: 2.0
          )
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: Colors.grey.shade100, height: 1),
        ),
      ),
      body: StreamBuilder<QuerySnapshot>(
        // Bekleyen doğrulamaları en yeni tarihli üstte olacak şekilde dinliyoruz
        stream: FirebaseFirestore.instance
            .collection("pending_verifications")
            .orderBy("createdAt", descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Colors.black));
          }
          
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text("Bekleyen doğrulama talebi yok.", style: TextStyle(color: Colors.grey, fontSize: 13)),
            );
          }

          final docs = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 16),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final data = docs[index].data() as Map<String, dynamic>;
              final String uid = data["uid"] ?? "";
              final String docUrl = data["docUrl"] ?? "";

              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade100),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(16),
                  title: Text(
                    "KULLANICI ID: ${uid.substring(0, 8)}...",
                    style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Text(
                      "Belge yüklendi, incelenmesi bekleniyor.",
                      style: TextStyle(color: Colors.grey.shade600, fontSize: 11),
                    ),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // ✅ ONAY BUTONU
                      IconButton(
                        icon: const Icon(Icons.check_circle_outline, color: Colors.green),
                        onPressed: () async {
                          await adminProvider.approveUser(uid);
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text("Kullanıcı onaylandı.")),
                            );
                          }
                        },
                      ),
                      // ❌ REDDET BUTONU (Yeni eklediğimiz fonksiyon)
                      IconButton(
                        icon: const Icon(Icons.cancel_outlined, color: Colors.red),
                        onPressed: () => _showRejectDialog(context, adminProvider, uid),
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

  // Reddetme Sebebi Soran Dialog
  void _showRejectDialog(BuildContext context, AdminProvider provider, String uid) {
    final TextEditingController reasonController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("REDDETME SEBEBİ", style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14)),
        content: TextField(
          controller: reasonController,
          decoration: const InputDecoration(hintText: "Örn: Belge okunmuyor veya geçersiz."),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("İPTAL")),
          ElevatedButton(
            onPressed: () async {
              if (reasonController.text.isNotEmpty) {
                await provider.rejectUser(uid, reasonController.text);
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Başvuru reddedildi.")),
                  );
                }
              }
            },
            child: const Text("REDDET"),
          ),
        ],
      ),
    );
  }
}