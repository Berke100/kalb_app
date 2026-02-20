import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../core/enums/user_role.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  // 📝 Verileri yakalamak için controller'lar
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  // 🛡️ Kayıt işlemi
  Future<void> _handleRegister() async {
    final auth = context.read<AuthProvider>();
    
    if (_nameController.text.isEmpty || _emailController.text.isEmpty || _passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Lütfen tüm alanları doldurun.")),
      );
      return;
    }

    // AuthProvider'daki register metodunu çağırıyoruz
    bool success = await auth.register(
      fullName: _nameController.text.trim(),
      email: _emailController.text.trim(),
      password: _passwordController.text.trim(),
      role: UserRole.student, // Şimdilik varsayılan student
    );

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Kayıt başarılı! Lütfen e-postanızı onaylayın.")),
      );
      Navigator.pop(context); // Giriş ekranına dön
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(auth.error ?? "Kayıt başarısız.")),
      );
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("YENİ HESAP\nOLUŞTUR.", 
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, height: 1.1, letterSpacing: -1)),
            const SizedBox(height: 32),

            // 1. TEMEL BİLGİLER
            _buildModernTextField(
              controller: _nameController,
              label: "ADIN VE SOYADIN", 
              icon: Icons.person_outline, 
              hint: "Kağan Berke"
            ),
            const SizedBox(height: 20),
            _buildModernTextField(
              controller: _emailController,
              label: "E-POSTA ADRESİN", 
              icon: Icons.alternate_email, 
              hint: "berke@universite.edu.tr"
            ),
            const SizedBox(height: 20),
            _buildModernTextField(
              controller: _passwordController,
              label: "ŞİFRE BELİRLE", 
              icon: Icons.lock_outline, 
              hint: "••••••••", 
              isPassword: true
            ),
            
            const SizedBox(height: 32),
            
            // 2. BELGE YÜKLEME ALANI
            const Text("BELGE DOĞRULAMA", 
              style: TextStyle(fontSize: 9, fontWeight: FontWeight.w900, color: Colors.grey, letterSpacing: 1)),
            const SizedBox(height: 12),
            _buildUploadArea(
              label: "Öğrenci Belgesi veya Esnaf Belgesi Seç", 
              icon: Icons.cloud_upload_outlined,
              onTap: () {
                debugPrint("Dosya seçici açılıyor...");
                // Buraya file_picker kodun gelecek
              }
            ),

            const SizedBox(height: 48),
            
            // 3. KAYIT BUTONU (Loading durumuna göre değişir)
            auth.isLoading 
              ? const Center(child: CircularProgressIndicator(color: Colors.black))
              : _buildPrimaryButton("HESABIMI OLUŞTUR", _handleRegister),
            
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildUploadArea({required String label, required IconData icon, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap, // Boş kalmasın diye bağladık
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 32),
        decoration: BoxDecoration(
          color: const Color(0xFFF9F9F9),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFF0F0F0)),
        ),
        child: Column(
          children: [
            Icon(icon, color: Colors.black, size: 28),
            const SizedBox(height: 12),
            Text(label, style: const TextStyle(color: Colors.grey, fontSize: 11, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _buildModernTextField({
    required TextEditingController controller,
    required String label, 
    required String hint, 
    required IconData icon, 
    bool isPassword = false
  }) {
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
            controller: controller, // Controller bağlandı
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

  Widget _buildPrimaryButton(String text, VoidCallback onPressed) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: onPressed, // Artık boş değil!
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
}