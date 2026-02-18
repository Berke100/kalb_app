import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:provider/provider.dart';
import '../../../providers/auth_provider.dart';

class DocumentUploadPage extends StatefulWidget {
  const DocumentUploadPage({super.key});

  @override
  State<DocumentUploadPage> createState() => _DocumentUploadPageState();
}

class _DocumentUploadPageState extends State<DocumentUploadPage> {
  File? _selectedFile;

  // Dosya seçme işlemi
  Future<void> _pickDocument() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
    );

    if (result != null && result.files.single.path != null) {
      setState(() {
        _selectedFile = File(result.files.single.path!);
      });
    }
  }

  // Yükleme işlemi
  Future<void> _handleUpload(AuthProvider auth) async {
    if (_selectedFile == null) return;

    await auth.uploadVerificationDoc(_selectedFile!);

    // Hata yoksa ve kullanıcı hala bu sayfadaysa
    if (auth.error == null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Belge başarıyla yüklendi, onay bekleniyor."),
          backgroundColor: Colors.black,
        ),
      );
      // Küçük bir gecikme ile geri dön ki kullanıcı mesajı görsün
      Future.delayed(const Duration(seconds: 1), () {
        if (mounted) Navigator.pop(context);
      });
    } else if (auth.error != null && mounted) {
      // Bir hata oluştuysa kullanıcıyı uyar
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(auth.error!), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text("HESAP DOĞRULAMA"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Öğrenci Belgeni Yükle",
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 8),
            Text(
              "Platformdaki işlere başvurabilmek için üniversite öğrencisi olduğunu doğrulamamız gerekiyor.",
              style: TextStyle(
                color: isDark ? Colors.grey[400] : Colors.grey[600],
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 40),
            
            // Dosya Seçme Alanı
            GestureDetector(
              onTap: auth.isUploading ? null : _pickDocument,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF121212) : Colors.grey[50],
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: _selectedFile != null 
                        ? (isDark ? Colors.white : Colors.black) 
                        : (isDark ? Colors.white10 : Colors.black12),
                    width: 1.5,
                  ),
                ),
                child: Column(
                  children: [
                    Icon(
                      _selectedFile != null ? Icons.description : Icons.upload_file,
                      size: 40,
                      color: isDark ? Colors.white : Colors.black,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      _selectedFile != null 
                          ? _selectedFile!.path.split('/').last 
                          : "Dosya Seç (PDF, JPG, PNG)",
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
            ),
            
            const Spacer(),

            // Yükleme Butonu
            auth.isUploading
                ? const Center(child: CircularProgressIndicator(color: Colors.black))
                : ElevatedButton(
                    onPressed: _selectedFile == null ? null : () => _handleUpload(auth),
                    child: const Text("BELGEYİ GÖNDER"),
                  ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}