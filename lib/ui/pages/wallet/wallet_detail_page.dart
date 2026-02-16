import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/auth_provider.dart';

class WalletDetailPage extends StatelessWidget {
  const WalletDetailPage({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.userModel;

    return Scaffold(
      backgroundColor: Colors.white, // Saf beyaz arka plan
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "CÜZDAN DETAYI", 
          style: TextStyle(color: Colors.black, fontSize: 13, fontWeight: FontWeight.bold, letterSpacing: 1.2)
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 32),
            const Text(
              "TOPLAM BAKİYE", 
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 1.2)
            ),
            const SizedBox(height: 12),
            Text(
              "₺${user?.wallet?.toStringAsFixed(2) ?? "0.00"}", 
              style: const TextStyle(fontSize: 40, fontWeight: FontWeight.w900, letterSpacing: -1),
            ),
            const SizedBox(height: 40),
            
            // 💸 Hızlı İşlem Butonları - Monokrom Tasarım
            Row(
              children: [
                _buildActionButton(Icons.add, "PARA YÜKLE", Colors.black, Colors.white),
                const SizedBox(width: 12),
                _buildActionButton(Icons.north_east, "PARA ÇEK", Colors.white, Colors.black),
              ],
            ),
            
            const SizedBox(height: 56),
            const Text(
              "İŞLEM GEÇMİŞİ", 
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 1.2)
            ),
            const SizedBox(height: 16),
            
            // İşlem Listesi
            Expanded(
              child: ListView.separated(
                itemCount: 5, // Örnek veri
                separatorBuilder: (context, index) => Divider(height: 1, color: Colors.grey.shade100),
                itemBuilder: (context, index) => _buildTransactionItem(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton(IconData icon, String label, Color bg, Color text) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(12),
          border: bg == Colors.white ? Border.all(color: Colors.black, width: 1.5) : null,
        ),
        child: Column(
          children: [
            Icon(icon, color: text, size: 20),
            const SizedBox(height: 8),
            Text(
              label, 
              style: TextStyle(color: text, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 0.5)
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTransactionItem() {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(vertical: 8),
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(color: Colors.grey.shade50, shape: BoxShape.circle),
        child: const Icon(Icons.arrow_downward, color: Colors.black, size: 16),
      ),
      title: const Text(
        "Burger King Ödemesi", 
        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)
      ),
      subtitle: const Text("24 Ara 2024", style: TextStyle(fontSize: 12, color: Colors.grey)),
      trailing: const Text(
        "+₺450.00", 
        style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15, color: Colors.black)
      ),
    );
  }
}