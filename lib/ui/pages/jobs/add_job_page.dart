import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/job_provider.dart';
import '../../../providers/wallet_provider.dart';
import '../../../models/job.dart';
import '../../widgets/kalb_dialog.dart';
import '../../widgets/pin_entry_dialog.dart';
import '../wallet/wallet_page.dart';

class AddJobPage extends StatefulWidget {
  const AddJobPage({super.key});

  @override
  State<AddJobPage> createState() => _AddJobPageState();
}

class _AddJobPageState extends State<AddJobPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _wageController = TextEditingController();

  String _selectedType = 'Saatlik';
  String _selectedCategory = 'Genel';
  final List<String> _categories = ['Genel', 'Kurye', 'Garsonluk', 'Tanıtım', 'Ofis', 'Anket'];

  LatLng _pickedLocation = const LatLng(40.7418, 30.3326); // Sakarya

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _wageController.dispose();
    super.dispose();
  }

  // ✅ GÜNCELLENDİ: PIN Doğrulamalı ve Ödemeli Yayınlama Akışı
  void _processJobSubmission(AuthProvider auth, JobProvider jp, WalletProvider wp) async {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) return;

    const double jobFee = 100.0; // Sabit ilan ücreti

    // 1. Bakiye Kontrolü
    if (wp.balance < jobFee) {
      KalbDialog.show(
        context: context,
        title: "BAKİYE YETERSİZ",
        message: "İlan yayınlamak için ₺$jobFee bakiyeniz olmalıdır.",
        onPressed: () {
          Navigator.pop(context); 
          Navigator.push(context, MaterialPageRoute(builder: (_) => const WalletPage()));
        },
      );
      return;
    }

    // 2. PIN Belirlenmiş mi Kontrolü
    if (auth.userModel?.transactionPin == null) {
      KalbDialog.show(
        context: context,
        title: "PIN GEREKLİ",
        message: "Ödeme işlemini onaylamak için lütfen profil ayarlarından bir işlem PIN'i belirleyin.",
      );
      return;
    }

    // 3. PIN Giriş Penceresini Aç
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => PinEntryDialog(
        onConfirm: (enteredPin) async {
          // 4. PIN Doğrula
          if (auth.verifyPin(enteredPin)) {
            _executePublishing(auth, jp, wp, jobFee);
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("Hatalı PIN kodu!"), backgroundColor: Colors.red),
            );
          }
        },
      ),
    );
  }

  // Asıl yayınlama ve ödeme işlemini yapan alt fonksiyon
  Future<void> _executePublishing(AuthProvider auth, JobProvider jp, WalletProvider wp, double fee) async {
    try {
      final employerName = auth.userName ?? "İşveren";
      
      // 5. Ödemeyi Cüzdandan Düş
      final paid = await wp.payForJob(
        userId: auth.userId!,
        amount: fee,
        jobId: "pub_${DateTime.now().millisecondsSinceEpoch}",
      );

      if (!paid) throw Exception("Ödeme tahsil edilemedi.");

      // 6. İlanı Oluştur ve Firebase'e Gönder
      final newJob = Job(
        id: '',
        title: _titleController.text.trim(),
        description: _descController.text.trim(),
        type: _selectedType,
        category: _selectedCategory,
        status: 'active',
        wage: _wageController.text.trim(),
        latitude: _pickedLocation.latitude,
        longitude: _pickedLocation.longitude,
        employerId: auth.userId!,
        employerName: employerName,
        createdAt: DateTime.now(),
      );

      await jp.addJob(newJob, employerName);

      if (!mounted) return;

      // 7. Başarı Mesajı
      KalbDialog.show(
        context: context,
        title: "YAYINLANDI",
        message: "₺$fee ödeme cüzdanınızdan düşüldü ve ilanınız yayına alındı.",
        onPressed: () {
          Navigator.pop(context); // Dialog kapat
          Navigator.pop(context); // Sayfadan çık
        },
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Hata: $e"), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.read<AuthProvider>();
    final jp = context.watch<JobProvider>();
    final wp = context.watch<WalletProvider>();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text("YENİ İLAN YAYINLA", 
          style: TextStyle(color: Colors.black, fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.black, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          children: [
            _buildSectionLabel("İŞİN KONUMU (HARİTAYA DOKUN)"),
            _buildMapPicker(),
            const SizedBox(height: 24),
            _buildSectionLabel("TEMEL BİLGİLER"),
            _buildField(_titleController, "İlan Başlığı", Icons.work_outline),
            const SizedBox(height: 12),
            _buildField(_descController, "İş Açıklaması", Icons.description_outlined, maxLines: 3),
            const SizedBox(height: 24),
            _buildSectionLabel("ÜCRET VE KATEGORİ"),
            _buildField(_wageController, "Ücret (₺)", Icons.payments_outlined, isNumber: true),
            const SizedBox(height: 12),
            _buildDropdowns(),
            const SizedBox(height: 48),
            _buildSubmitButton(jp, auth, wp),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  // Yardımcı UI bileşenleri (Map, Field, Button vs.)
  Widget _buildSectionLabel(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 12, left: 4),
    child: Text(text, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w900, color: Colors.grey, letterSpacing: 1.2)),
  );

  Widget _buildMapPicker() => Container(
    height: 180,
    decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.grey.shade100)),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: GoogleMap(
        initialCameraPosition: CameraPosition(target: _pickedLocation, zoom: 13),
        onTap: (loc) => setState(() => _pickedLocation = loc),
        markers: {Marker(markerId: const MarkerId("p"), position: _pickedLocation)},
      ),
    ),
  );

  Widget _buildField(TextEditingController c, String hint, IconData icon, {bool isNumber = false, int maxLines = 1}) {
    return TextFormField(
      controller: c,
      maxLines: maxLines,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      inputFormatters: isNumber ? [FilteringTextInputFormatter.digitsOnly] : [],
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon, size: 18, color: Colors.black),
        filled: true,
        fillColor: Colors.grey.shade50,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
      ),
    );
  }

  Widget _buildDropdowns() => Row(
    children: [
      Expanded(child: _buildSimpleDropdown(_selectedCategory, _categories, (v) => setState(() => _selectedCategory = v!))),
      const SizedBox(width: 12),
      Expanded(child: _buildSimpleDropdown(_selectedType, ['Saatlik', 'Günlük', 'Proje'], (v) => setState(() => _selectedType = v!))),
    ],
  );

  Widget _buildSimpleDropdown(String value, List<String> items, Function(String?) onChanged) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12),
    decoration: BoxDecoration(color: Colors.grey.shade50, borderRadius: BorderRadius.circular(14)),
    child: DropdownButtonHideUnderline(
      child: DropdownButton<String>(
        value: value,
        isExpanded: true,
        items: items.map((val) => DropdownMenuItem(value: val, child: Text(val))).toList(),
        onChanged: onChanged,
      ),
    ),
  );

  Widget _buildSubmitButton(JobProvider jp, AuthProvider auth, WalletProvider wp) {
    bool hasEnoughBalance = wp.balance >= 100.0;
    return SizedBox(
      width: double.infinity,
      height: 58,
      child: ElevatedButton(
        onPressed: jp.isLoading ? null : () => _processJobSubmission(auth, jp, wp),
        style: ElevatedButton.styleFrom(
          backgroundColor: hasEnoughBalance ? Colors.black : Colors.orange.shade900,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        child: Text(hasEnoughBalance ? "ÖDE VE YAYINLA (₺100)" : "YETERSİZ BAKİYE", 
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900)),
      ),
    );
  }
}