import 'package:flutter/material.dart';
import 'register_page.dart'; // Kayıt sayfasına yönlendirme için gerekli
import '../../widgets/kalb_dialog.dart'; // Başarı/Hata mesajları için (projedeki widget adın)

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 80),
              // 1. LOGO VE BAŞLIK
              _buildAuthHeader(),
              const SizedBox(height: 48),

              // 2. GİRİŞ ALANLARI
              _buildModernTextField(
                label: "E-POSTA ADRESİN",
                icon: Icons.alternate_email_rounded,
                hint: "isim@universite.edu.tr",
              ),
              const SizedBox(height: 20),
              _buildModernTextField(
                label: "ŞİFRE",
                icon: Icons.lock_outline_rounded,
                hint: "••••••••",
                isPassword: true,
              ),

              // 3. ŞİFREMİ UNUTTUM (Çalışır Hale Getirildi)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => _showForgotPasswordSheet(context),
                  child: const Text("ŞİFREMİ UNUTTUM", 
                    style: TextStyle(color: Colors.grey, fontSize: 10, fontWeight: FontWeight.bold)),
                ),
              ),

              const SizedBox(height: 32),
              
              // 4. GİRİŞ BUTONU (Çalışır Hale Getirildi)
              _buildPrimaryButton(context, "UYGULAMAYA GİRİŞ YAP"),

              const SizedBox(height: 24),
              
              // 5. KAYIT OL YÖNLENDİRME (Çalışır Hale Getirildi)
              _buildFooter(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAuthHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.circular(14)),
          child: const Icon(Icons.favorite_rounded, color: Colors.white, size: 24),
        ),
        const SizedBox(height: 24),
        const Text("KALB'E\nHOŞ GELDİN.", 
          style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, height: 1.1, letterSpacing: -1)),
        const SizedBox(height: 8),
        const Text("Devam etmek için bilgilerini gir.", 
          style: TextStyle(color: Colors.grey, fontSize: 14)),
      ],
    );
  }

  Widget _buildModernTextField({required String label, required String hint, required IconData icon, bool isPassword = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w900, color: Colors.grey, letterSpacing: 1)),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFFF9F9F9),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFF0F0F0)),
          ),
          child: TextField(
            obscureText: isPassword,
            decoration: InputDecoration(
              prefixIcon: Icon(icon, color: Colors.black, size: 18),
              hintText: hint,
              hintStyle: const TextStyle(color: Colors.black26, fontSize: 13),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.all(18),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPrimaryButton(BuildContext context, String text) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: () {
          // Kağan gelene kadar ana sayfaya yönlendirme simülasyonu:
          // Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const MainContainer()));
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Giriş yapılıyor...")),
          );
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.black,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 20),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          elevation: 0,
        ),
        child: Text(text, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 12, letterSpacing: 1)),
      ),
    );
  }

  Widget _buildFooter(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text("Hesabın yok mu?", style: TextStyle(color: Colors.grey, fontSize: 13)),
        TextButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const RegisterPage()),
            );
          },
          child: const Text("KAYIT OL", style: TextStyle(color: Colors.black, fontWeight: FontWeight.w900, fontSize: 13)),
        ),
      ],
    );
  }

  // Şifremi Unuttum Penceresi
  void _showForgotPasswordSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) => Container(
        padding: const EdgeInsets.fromLTRB(32, 32, 32, 48),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.shade200, borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 24),
            const Text("ŞİFRE SIFIRLAMA", style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14, letterSpacing: 1)),
            const SizedBox(height: 12),
            const Text("E-posta adresine bir sıfırlama bağlantısı gönderilecektir.", textAlign: TextAlign.center, style: TextStyle(color: Colors.grey, fontSize: 13)),
            const SizedBox(height: 32),
            _buildPrimaryButton(context, "SIFIRLAMA BAĞLANTISI GÖNDER"),
          ],
        ),
      ),
    );
  }
}