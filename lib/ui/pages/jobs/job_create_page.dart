import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/job_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../widgets/kalb_dialog.dart';

class JobCreatePage extends StatefulWidget {
  const JobCreatePage({super.key});

  @override
  State<JobCreatePage> createState() => _JobCreatePageState();
}

class _JobCreatePageState extends State<JobCreatePage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _wageController = TextEditingController();
  final _locationController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close_rounded, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text("YENİ İLAN YAYINLA", 
          style: TextStyle(color: Colors.black, fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
        centerTitle: true,
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionTitle("TEMEL BİLGİLER"),
              _buildTextField(
                controller: _titleController,
                label: "İş Başlığı (Örn: Kampüs Tanıtım)",
                icon: Icons.title_rounded,
              ),
              const SizedBox(height: 20),
              _buildTextField(
                controller: _descriptionController,
                label: "İş Detayları ve Beklentiler",
                icon: Icons.notes_rounded,
                maxLines: 4,
              ),
              const SizedBox(height: 32),
              
              _buildSectionTitle("BÜTÇE VE KONUM"),
              Row(
                children: [
                  Expanded(
                    child: _buildTextField(
                      controller: _wageController,
                      label: "Ücret (₺)",
                      icon: Icons.payments_outlined,
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildTextField(
                      controller: _locationController,
                      label: "Konum/Bölge",
                      icon: Icons.location_on_outlined,
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 48),
              _buildPublishButton(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16, left: 4),
      child: Text(title, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: Colors.grey, letterSpacing: 1)),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF9F9F9),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF0F0F0)),
      ),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: keyboardType,
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        decoration: InputDecoration(
          prefixIcon: Icon(icon, color: Colors.black54, size: 20),
          labelText: label,
          labelStyle: const TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.w500),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.all(16),
        ),
        validator: (v) => v!.isEmpty ? "Bu alan boş bırakılamaz" : null,
      ),
    );
  }

  Widget _buildPublishButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: () => _handlePublish(),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.black,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 20),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          elevation: 0,
        ),
        child: const Text("İLANINI ŞİMDİ PAYLAŞ", 
          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 12, letterSpacing: 1)),
      ),
    );
  }

  void _handlePublish() async {
    if (_formKey.currentState!.validate()) {
      final auth = context.read<AuthProvider>();
      final jp = context.read<JobProvider>();

      try {
        // İlan oluşturma mantığı buraya gelecek
        // await jp.createJob(...)
        
        if (mounted) {
          KalbDialog.show(
            context: context, 
            title: "BAŞARILI", 
            message: "İlanın onaylandı ve öğrenciler için yayına alındı."
          );
          Navigator.pop(context);
        }
      } catch (e) {
        debugPrint("Hata: $e");
      }
    }
  }
}