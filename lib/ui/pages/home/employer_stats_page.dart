import 'package:flutter/material.dart';

class EmployerStatsPage extends StatelessWidget {
  const EmployerStatsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("ANALİZ", style: TextStyle(color: Colors.black, fontSize: 13, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 💰 Toplam Harcama Kartı - Büyük Siyah Kutu
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("TOPLAM ÖDEME", style: TextStyle(color: Colors.grey, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1)),
                  SizedBox(height: 12),
                  Text("₺14.250,00", style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w900)),
                ],
              ),
            ),
            
            const SizedBox(height: 32),
            const Text("GENEL BAKIŞ", style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 1)),
            const SizedBox(height: 16),
            
            // 📊 İstatistik Grid - Monokrom Çerçeveler
            Row(
              children: [
                _buildStatCard("AKTİF İLAN", "4"),
                const SizedBox(width: 16),
                _buildStatCard("BAŞVURULAR", "128"),
              ],
            ),
            
            const SizedBox(height: 40),
            
            // 📈 Son Aktiviteler Listesi
            const Text("SON AKTİVİTELER", style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 1)),
            const SizedBox(height: 16),
            _buildActivityItem("Yeni Başvuru", "Kurye ilanı için 3 yeni aday."),
            _buildActivityItem("Ödeme Tamamlandı", "Garsonluk işi ödemesi yapıldı."),
            _buildActivityItem("İlan Yayında", "Depo sorumlusu ilanı onaylandı."),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String label, String value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade100, width: 1.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.grey)),
            const SizedBox(height: 8),
            Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
          ],
        ),
      ),
    );
  }

  Widget _buildActivityItem(String title, String subtitle) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        width: 10, height: 10,
        decoration: const BoxDecoration(color: Colors.black, shape: BoxShape.circle),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      trailing: const Icon(Icons.chevron_right, color: Colors.black12),
    );
  }
}