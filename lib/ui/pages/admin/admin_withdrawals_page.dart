import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../widgets/kalb_dialog.dart';

class AdminWithdrawalsPage extends StatelessWidget {
  const AdminWithdrawalsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "PARA ÇEKME TALEPLERİ",
          style: TextStyle(color: Colors.black, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.2),
        ),
      ),
      body: StreamBuilder<QuerySnapshot>(
        // 📡 Sadece bekleyen (pending) talepleri getiriyoruz
        stream: FirebaseFirestore.instance
            .collection('withdraw_requests')
            .where('status', isEqualTo: 'pending')
            .orderBy('createdAt', descending: false)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Colors.black, strokeWidth: 2));
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text("Bekleyen talep bulunmuyor.", style: TextStyle(color: Colors.grey, fontSize: 13)),
            );
          }

          final requests = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.all(24),
            itemCount: requests.length,
            itemBuilder: (context, index) {
              final req = requests[index].data() as Map<String, dynamic>;
              final String docId = requests[index].id;
              return _buildWithdrawCard(context, req, docId);
            },
          );
        },
      ),
    );
  }

  Widget _buildWithdrawCard(BuildContext context, Map<String, dynamic> req, String docId) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF0F0F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                (req['studentName'] ?? "ÖĞRENCİ").toString().toUpperCase(),
                style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14),
              ),
              Text(
                "₺${req['amount']}",
                style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: Colors.green),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildInfoField("IBAN ADRESI", req['iban'] ?? "IBAN Belirtilmemiş"),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 45,
            child: ElevatedButton(
              onPressed: () => _approveWithdrawal(context, docId, req['studentId'], req['amount']),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                elevation: 0,
              ),
              child: const Text(
                "ÖDEME YAPILDI OLARAK İŞARETLE",
                style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoField(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 8, color: Colors.grey, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, letterSpacing: 0.5)),
      ],
    );
  }

  // ✅ Kritik Fonksiyon: Bakiyeden düş ve işlemi kapat
  Future<void> _approveWithdrawal(BuildContext context, String docId, String uid, dynamic amount) async {
    final batch = FirebaseFirestore.instance.batch();

    // 1. Talebi "completed" yap
    batch.update(FirebaseFirestore.instance.collection('withdraw_requests').doc(docId), {
      'status': 'completed',
      'processedAt': FieldValue.serverTimestamp(),
    });

    // 2. Kullanıcının ana bakiyesinden parayı düş
    batch.update(FirebaseFirestore.instance.collection('users').doc(uid), {
      'balance': FieldValue.increment(-amount),
    });

    // 3. İşlem geçmişine (transaction) kaydet
    final txRef = FirebaseFirestore.instance.collection('users').doc(uid).collection('transactions').doc();
    batch.set(txRef, {
      'title': 'Para Çekme',
      'amount': amount,
      'type': 'withdraw',
      'date': FieldValue.serverTimestamp(),
    });

    await batch.commit();
    
    if (context.mounted) {
      KalbDialog.show(context: context, title: "BAŞARILI", message: "Talep onaylandı ve bakiye güncellendi.");
    }
  }
}