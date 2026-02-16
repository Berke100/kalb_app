import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/auth_provider.dart';
import '../../widgets/kalb_dialog.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _notificationsEnabled = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("AYARLAR"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        children: [
          _buildSectionLabel("HESAP GÜVENLİĞİ"),
          _buildSettingTile(
            icon: Icons.lock_reset_rounded,
            title: "Şifre Değiştir",
            onTap: () {
              // Gelecekte Kağan'ın Auth metotlarına bağlanacak
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Şifre sıfırlama e-postası gönderildi.")),
              );
            },
          ),
          _buildSettingTile(
            icon: Icons.shield_outlined,
            title: "Cüzdan PIN Kodunu Güncelle",
            onTap: () {},
          ),
          
          const SizedBox(height: 32),
          _buildSectionLabel("TERCİHLER"),
          _buildSwitchTile(
            icon: Icons.notifications_none_rounded,
            title: "Bildirimleri İzin Ver",
            value: _notificationsEnabled,
            onChanged: (val) => setState(() => _notificationsEnabled = val),
          ),
          
          const SizedBox(height: 32),
          _buildSectionLabel("YASAL"),
          _buildSettingTile(
            icon: Icons.description_outlined,
            title: "Kullanım Koşulları",
            onTap: () => _showLegalText(context, "Kullanım Koşulları"),
          ),
          _buildSettingTile(
            icon: Icons.privacy_tip_outlined,
            title: "KVKK Aydınlatma Metni",
            onTap: () => _showLegalText(context, "Gizlilik Politikası"),
          ),
          _buildSettingTile(
            icon: Icons.info_outline,
            title: "İptal ve İade Prosedürü",
            onTap: () => _showLegalText(context, "İade Politikası"),
          ),
          
          const SizedBox(height: 48),
          Center(
            child: Column(
              children: [
                Image.asset('assets/images/k.png', height: 24, color: Colors.grey.shade300),
                const SizedBox(height: 12),
                Text(
                  "Version 1.0.0 (Beta)",
                  style: TextStyle(color: Colors.grey.shade400, fontSize: 10, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildSectionLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 12),
      child: Text(
        text,
        style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: Colors.grey, letterSpacing: 1.5),
      ),
    );
  }

  Widget _buildSettingTile({required IconData icon, required String title, required VoidCallback onTap}) {
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 4),
      leading: Icon(icon, size: 22, color: Colors.black),
      title: Text(
        title,
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
      ),
      trailing: const Icon(Icons.chevron_right, size: 18, color: Colors.grey),
    );
  }

  Widget _buildSwitchTile({required IconData icon, required String title, required bool value, required Function(bool) onChanged}) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 4),
      leading: Icon(icon, size: 22, color: Colors.black),
      title: Text(
        title,
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
      ),
      trailing: Switch.adaptive(
        value: value,
        onChanged: onChanged,
        activeColor: Colors.black,
      ),
    );
  }

  void _showLegalText(BuildContext context, String title) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.9,
        expand: false,
        builder: (context, scrollController) => Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.shade200, borderRadius: BorderRadius.circular(2))),
              const SizedBox(height: 24),
              Text(title.toUpperCase(), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
              const SizedBox(height: 24),
              Expanded(
                child: ListView(
                  controller: scrollController,
                  children: [
                    Text(
                      "Buraya Kağan'ın veya senin hazırlayacağın yasal metinler gelecek. Kalb platformu, öğrenciler ve işverenler arasındaki güvenli köprüyü kurarken tüm verileri KVKK standartlarında saklar...",
                      style: TextStyle(color: Colors.grey.shade700, height: 1.6, fontSize: 13),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}