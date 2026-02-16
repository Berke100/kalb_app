import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class TransactionDetailPage extends StatelessWidget {
  final Map<String, dynamic> tx;

  const TransactionDetailPage({super.key, required this.tx});

  @override
  Widget build(BuildContext context) {
    // Firestore'dan gelen timestamp'i DateTime'a çeviriyoruz
    final dynamic rawDate = tx['createdAt'];
    final DateTime date = rawDate != null ? (rawDate as dynamic).toDate() : DateTime.now();
    final bool isIncome = tx['type'] == 'income';

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text("İŞLEM DETAYI", style: TextStyle(color: Colors.black, fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          children: [
            const SizedBox(height: 40),
            // Minimalist İkon Alanı
            CircleAvatar(
              radius: 38,
              backgroundColor: isIncome ? Colors.black : Colors.red.shade50,
              child: Icon(
                isIncome ? Icons.add_card_rounded : Icons.payments_outlined, 
                color: isIncome ? Colors.white : Colors.red, 
                size: 32
              ),
            ),
            const SizedBox(height: 24),
            // Tutar
            Text(
              isIncome ? "+ ₺${tx['amount']}" : "- ₺${tx['amount']}",
              style: TextStyle(fontSize: 32, fontWeight: FontWeight.w900, color: isIncome ? Colors.black : Colors.red),
            ),
            const SizedBox(height: 8),
            Text(
              tx['description']?.toUpperCase() ?? "BİLİNMEYEN İŞLEM",
              style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.w800, fontSize: 10, letterSpacing: 1),
            ),
            const SizedBox(height: 48),
            
            // Detay Satırları
            _buildDetailRow("İŞLEM TARİHİ", DateFormat('dd MMMM yyyy - HH:mm').format(date)),
            _buildDetailRow("ÖDEME TİPİ", isIncome ? "GELEN TRANSFER" : "GİDEN TRANSFER"),
            _buildDetailRow("DURUM", "BAŞARILI ✅"),
            _buildDetailRow("İŞLEM ID", tx['id']?.substring(0, 8).toUpperCase() ?? "BELİRTİLMEMİŞ"),
            
            const Spacer(),
            // Kapat Butonu
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black,
                minimumSize: const Size(double.infinity, 56),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                elevation: 0,
              ),
              child: const Text("KAPAT", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 1)),
            ),
            const SizedBox(height: 48),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 0.5)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.black)),
        ],
      ),
    );
  }
}