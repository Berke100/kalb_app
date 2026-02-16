import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/auth_provider.dart';
import '../../widgets/kalb_dialog.dart';

class VerificationPage extends StatefulWidget {
  const VerificationPage({super.key});

  @override
  State<VerificationPage> createState() => _VerificationPageState();
}

class _VerificationPageState extends State<VerificationPage> {
  bool _isUploading = false;
  String? _selectedFileName;

  // 📝 Kağan burayı 'file_picker' kütüphanesi ile güncelleyecek
  Future<void> _pickDocument() async {
    // Şimdilik seçim varmış gibi simüle ediyoruz
    setState(() {
      _selectedFileName = "belge_onay_formu.pdf";
    });
  }

  Future<void> _uploadDocument() async {
    if (_selectedFileName == null) return;

    setState(() => _isUploading = true);

    // ⏳ Kağan burayı Firebase Storage ve Firestore 'isVerified' güncellemesine bağlayacak
    await Future.delayed(const Duration(seconds: 2)); 

    if (mounted) {
      setState(() => _isUploading = false);
      
      KalbDialog.show(
        context: context,
        title: "BELGE İLETİLDİ",
        message: "Belgeniz inceleme sırasına alındı. Onaylandığında size bildirim göndereceğiz.",
        onPressed: () {
          Navigator.pop(context); // Dialog kapat
          Navigator.pop(context); // Profile geri dön
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("HESAP DOĞRULAMA"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 40),
            const Text(
              "BELGE YÜKLE",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, letterSpacing: -0.5),
            ),
            const SizedBox(height: 12),
            const Text(
              "Öğrenci belgenizi veya esnaf kaydınızı yükleyerek sistemdeki tüm kısıtlamaları kaldırabilirsiniz.",
              style: TextStyle(fontSize: 13, color: Colors.grey, height: 1.5),
            ),
            const SizedBox(height: 40),
            
            // 📂 Dosya Seçme Alanı
            GestureDetector(
              onTap: _isUploading ? null : _pickDocument,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: _selectedFileName != null ? Colors.black : Colors.grey.shade200, 
                    width: 1.5,
                    style: BorderStyle.solid,
                  ),
                ),
                child: Column(
                  children: [
                    Icon(
                      _selectedFileName != null ? Icons.insert_drive_file : Icons.cloud_upload_outlined, 
                      size: 40, 
                      color: _selectedFileName != null ? Colors.black : Colors.grey.shade400
                    ),
                    const SizedBox(height: 16),
                    Text(
                      _selectedFileName ?? "Dosya Seç (PDF, PNG, JPG)",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: _selectedFileName != null ? Colors.black : Colors.grey.shade600, 
                        fontSize: 13, 
                        fontWeight: FontWeight.w700
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 40),
            
            _buildSecurityHint(Icons.lock_outline, "Belgeleriniz sadece onay işlemi için kullanılır ve üçüncü taraflarla paylaşılmaz."),
            _buildSecurityHint(Icons.check_circle_outline, "Doğru belge yüklemek onay sürecini hızlandırır."),
            
            const Spacer(),
            
            ElevatedButton(
              onPressed: (_selectedFileName == null || _isUploading) ? null : _uploadDocument,
              style: ElevatedButton.styleFrom(
                disabledBackgroundColor: Colors.grey.shade200,
              ),
              child: _isUploading 
                ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                : const Text("BELGEYİ GÖNDER"),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildSecurityHint(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: Colors.grey),
          const SizedBox(width: 12),
          Expanded(
            child: Text(text, style: const TextStyle(fontSize: 11, color: Colors.grey, fontWeight: FontWeight.bold, height: 1.4)),
          ),
        ],
      ),
    );
  }
}