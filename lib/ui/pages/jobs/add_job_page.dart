import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // ✅ 1. Adım: InputFormatters için eklendi
import 'package:provider/provider.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/job_provider.dart';
import '../../../providers/wallet_provider.dart';
import '../../../models/job.dart';
import '../../widgets/kalb_dialog.dart';
import '../home/wallet_page.dart';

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

  LatLng _pickedLocation = const LatLng(40.7418, 30.3326); // Varsayılan: Sakarya

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _wageController.dispose();
    super.dispose();
  }

  // ✅ 1. ADIM: Daha Gelişmiş Validasyon ve Hata Yönetimi
  void _submitJob(AuthProvider auth, JobProvider jp, WalletProvider wp) async {
    // Klavye kapatma (UX rötuşu)
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) return;

    const double jobFee = 100.0;

    // 1. Bakiye Kontrolü
    if (wp.balance < jobFee) {
      KalbDialog.show(
        context: context,
        title: "BAKİYE YETERSİZ",
        message: "İlan yayınlamak için ₺$jobFee bakiyeniz olmalıdır.\nŞu anki bakiyeniz: ₺${wp.balance.toStringAsFixed(2)}",
        onPressed: () {
          Navigator.pop(context); 
          Navigator.push(context, MaterialPageRoute(builder: (_) => const WalletPage()));
        },
      );
      return;
    }

    final employerName = auth.userName ?? "Onaylı İşveren";

    try {
      // 2. Ödemeyi Al
      final paid = await wp.payForJob(
        userId: auth.userId!,
        amount: jobFee,
        jobId: 'job_publish_fee',
      );

      if (!paid) return;

      // 3. İlanı Oluştur ve Yayınla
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

      KalbDialog.show(
        context: context,
        title: "YAYINLANDI",
        message: "₺$jobFee ödeme bakiyenizden düşüldü ve ilanınız başarıyla yayına alındı.",
        onPressed: () {
          Navigator.pop(context); 
          Navigator.pop(context); 
        },
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Bir hata oluştu: $e"), backgroundColor: Colors.red),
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
            _buildField(
              _titleController, 
              "İlan Başlığı (Örn: Acil Kurye)", 
              Icons.work_outline,
              validator: (v) {
                if (v == null || v.isEmpty) return "Başlık boş olamaz";
                if (v.length < 5) return "Başlık çok kısa (Min. 5)";
                return null;
              }
            ),
            const SizedBox(height: 12),
            _buildField(
              _descController, 
              "İş Açıklaması ve Detaylar", 
              Icons.description_outlined, 
              maxLines: 3,
              validator: (v) {
                if (v == null || v.isEmpty) return "Açıklama boş olamaz";
                if (v.length < 20) return "Lütfen biraz daha detay verin (Min. 20)";
                return null;
              }
            ),
            
            const SizedBox(height: 24),
            _buildSectionLabel("ÜCRET VE KATEGORİ"),
            _buildField(
              _wageController, 
              "Teklif Edilen Ücret (₺)", 
              Icons.payments_outlined, 
              isNumber: true,
              validator: (v) {
                if (v == null || v.isEmpty) return "Ücret girmelisiniz";
                if (double.tryParse(v) == null || double.parse(v) <= 0) return "Geçersiz ücret";
                return null;
              }
            ),
            const SizedBox(height: 12),
            _buildDropdowns(),
            
            const SizedBox(height: 48),
            
            _buildSubmitButton(jp, auth, wp),
            const SizedBox(height: 16),
            const Center(
              child: Text("Yayınlama ücreti: ₺100.00", 
                style: TextStyle(color: Colors.grey, fontSize: 10, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, left: 4),
      child: Text(text, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w900, color: Colors.grey, letterSpacing: 1.2)),
    );
  }

  Widget _buildMapPicker() {
    return Container(
      height: 200,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: GoogleMap(
          initialCameraPosition: CameraPosition(target: _pickedLocation, zoom: 13),
          onTap: (loc) => setState(() => _pickedLocation = loc),
          myLocationEnabled: true,
          myLocationButtonEnabled: false,
          markers: {
            Marker(
              markerId: const MarkerId("picked"),
              position: _pickedLocation,
              icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
            )
          },
        ),
      ),
    );
  }

  Widget _buildField(TextEditingController c, String hint, IconData icon, {bool isNumber = false, int maxLines = 1, String? Function(String?)? validator}) {
    return TextFormField(
      controller: c,
      maxLines: maxLines,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      // ✅ 1. ADIM: RÖTUŞ - Sayısal alana harf girişini tamamen engeller
      inputFormatters: isNumber ? [FilteringTextInputFormatter.digitsOnly] : [],
      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 13),
        prefixIcon: Icon(icon, size: 18, color: Colors.black),
        filled: true,
        fillColor: Colors.grey.shade50,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
        errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Colors.red, width: 0.5)),
        contentPadding: const EdgeInsets.all(16),
      ),
      validator: validator,
    );
  }

  Widget _buildDropdowns() {
    return Row(
      children: [
        Expanded(child: _buildSimpleDropdown(_selectedCategory, _categories, (v) => setState(() => _selectedCategory = v!))),
        const SizedBox(width: 12),
        Expanded(child: _buildSimpleDropdown(_selectedType, ['Saatlik', 'Günlük', 'Proje'], (v) => setState(() => _selectedType = v!))),
      ],
    );
  }

  Widget _buildSimpleDropdown(String value, List<String> items, Function(String?) onChanged) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(color: Colors.grey.shade50, borderRadius: BorderRadius.circular(14)),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          dropdownColor: Colors.white,
          borderRadius: BorderRadius.circular(14),
          style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 13),
          items: items.map((val) => DropdownMenuItem(value: val, child: Text(val))).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _buildSubmitButton(JobProvider jp, AuthProvider auth, WalletProvider wp) {
    // ✅ 7. ADIM: RÖTUŞ - Bakiye yetersizse butonu görsel olarak uyarır hale getirdik
    bool hasEnoughBalance = wp.balance >= 100.0;

    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: jp.isLoading ? null : () => _submitJob(auth, jp, wp),
        style: ElevatedButton.styleFrom(
          backgroundColor: hasEnoughBalance ? Colors.black : Colors.orange.shade900,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          elevation: 0,
        ),
        child: jp.isLoading
            ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
            : Text(
                hasEnoughBalance ? "ÖDE VE YAYINLA" : "YETERSİZ BAKİYE", 
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, letterSpacing: 1)
              ),
      ),
    );
  }
}