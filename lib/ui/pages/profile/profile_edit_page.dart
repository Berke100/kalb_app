import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../providers/auth_provider.dart';
import '../../widgets/kalb_dialog.dart';

class ProfileEditPage extends StatefulWidget {
  const ProfileEditPage({super.key});

  @override
  State<ProfileEditPage> createState() => _ProfileEditPageState();
}

class _ProfileEditPageState extends State<ProfileEditPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;

  // 🎓 Kapsamlı Üniversite ve Bölüm Veri Seti
  final Map<String, List<String>> _eduData = {
    "SAKARYA UYGULAMALI BİLİMLER ÜNİVERSİTESİ": [
      "Bahçe Bitkileri", "Bilgisayar Mühendisliği", "Bilgisayar Mühendisliği (M.T.O.K.)",
      "Bitki Koruma", "Elektrik-Elektronik Mühendisliği", "Elektrik-Elektronik Mühendisliği (M.T.O.K.)",
      "Finans ve Bankacılık", "Fizyoterapi ve Rehabilitasyon", "Gastronomi ve Mutfak Sanatları",
      "Hemşirelik", "İnşaat Mühendisliği", "Makine Mühendisliği", "Makine Mühendisliği (M.T.O.K.)",
      "Mekatronik Mühendisliği", "Mekatronik Mühendisliği (M.T.O.K.)", "Metalurji ve Malzeme Mühendisliği",
      "Peyzaj Mimarlığı", "Rekreasyon Yönetimi", "Sağlık Yönetimi", "Spor Yöneticiliği",
      "Tarla Bitkileri", "Turizm İşletmeciliği", "Turizm Rehberliği", 
      "Uluslararası Ticaret ve Finansman", "Uluslararası Ticaret ve Lojistik"
    ],
    "SAKARYA ÜNİVERSİTESİ": [
      "Alman Dili ve Edebiyatı", "Almanca Mütercim ve Tercümanlık", "Bilgisayar Mühendisliği",
      "Bilişim Sistemleri Mühendisliği", "Bilişim Sistemleri ve Teknolojileri", "Biyoloji",
      "Coğrafya", "Çalışma Ekonomisi ve Endüstri İlişkileri", "Çevre Mühendisliği",
      "Diş Hekimliği", "Ebelik", "Ekonometri", "Elektrik-Elektronik Mühendisliği",
      "Endüstri Mühendisliği", "Felsefe", "Fen Bilgisi Öğretmenliği", "Fizik",
      "Gazetecilik", "Gıda Mühendisliği", "Görsel İletişim Tasarımı", "Halkla İlişkiler ve Reklamcılık",
      "Hemşirelik", "Hukuk", "İktisat", "İlahiyat", "İlköğretim Matematik Öğretmenliği",
      "İngilizce Mütercim ve Tercümanlık", "İngilizce Öğretmenliği (İngilizce)", "İnsan Kaynakları Yönetimi",
      "İnşaat Mühendisliği", "İslam İktisadı ve Finans", "İşletme", "İşletme (İngilizce)",
      "Kimya", "Makine Mühendisliği", "Maliye", "Matematik", "Metalurji ve Malzeme Mühendisliği",
      "Mimarlık", "Okul Öncesi Öğretmenliği", "Özel Eğitim Öğretmenliği", "Psikoloji",
      "Radyo, Televizyon ve Sinema", "Rehberlik ve Psikolojik Danışmanlık", "Sağlık Yönetimi",
      "Sanat Tarihi", "Sınıf Öğretmenliği", "Siber Güvenlik Mühendisliği", "Siyaset Bilimi ve Kamu Yönetimi",
      "Sosyal Bilgiler Öğretmenliği", "Sosyal Hizmet", "Sosyoloji", "Tarih", "Tıp",
      "Türk Dili ve Edebiyatı", "Türkçe Öğretmenliği", "Uluslararası İlişkiler", 
      "Uluslararası Ticaret ve Lojistik", "Veri Bilimi ve Analitiği", "Yazılım Mühendisliği (İngilizce)",
      "Yeni Medya ve İletişim", "Yönetim Bilişim Sistemleri"
    ],
    "İSTANBUL ÜNİVERSİTESİ": [
      "Alman Dili ve Edebiyatı (Almanca)", "Almanca Mütercim ve Tercümanlık", "Amerikan Kültürü ve Edebiyatı (İngilizce)",
      "Antropoloji", "Arap Dili ve Edebiyatı", "Arapça Mütercim ve Tercümanlık", "Astronomi ve Uzay Bilimleri",
      "Bilgi ve Belge Yönetimi", "Bilgisayar Bilimleri", "Bilgisayar Mühendisliği (İngilizce)", "Bilim Tarihi",
      "Biyoloji", "Boşnak Dili ve Edebiyatı (Boşnakça)", "Coğrafya", "Coğrafya (Açıköğretim)",
      "Çağdaş Türk Lehçeleri ve Edebiyatları", "Çağdaş Yunan Dili ve Edebiyatı", "Çalışma Ekonomisi ve Endüstri İlişkileri",
      "Çin Dili ve Edebiyatı (Çince)", "Dilbilimi", "Diş Hekimliği", "Diş Hekimliği (İngilizce)", "Eczacılık",
      "Eczacılık (İngilizce)", "Ekonometri", "Endüstriyel Tasarım", "Eski Yunan Dili ve Edebiyatı",
      "Fars Dili ve Edebiyatı", "Felsefe", "Fizik", "Fransız Dili ve Edebiyatı (Fransızca)",
      "Fransızca Mütercim ve Tercümanlık", "Gazetecilik", "Halkla İlişkiler ve Tanıtım", "Hemşirelik",
      "Hititoloji", "Hukuk", "İç Mimarlık", "İktisat", "İktisat (İngilizce)", "İlahiyat", "İlahiyat (Arapça)",
      "İngiliz Dili ve Edebiyatı (İngilizce)", "İngilizce Mütercim ve Tercümanlık", "İnsan Kaynakları Yönetimi (Açıköğretim)",
      "İspanyol Dili ve Edebiyatı (İspanyolca)", "İş Sağlığı ve Güvenliği (Açıköğretim)", "İşletme", "İşletme (İngilizce)",
      "İtalyan Dili ve Edebiyatı", "Kimya", "Klasik Arkeoloji", "Kore Dili ve Edebiyatı (Korece)", "Latin Dili ve Edebiyatı",
      "Lojistik Yönetimi", "Maliye", "Matematik", "Mimarlık", "Moleküler Biyoloji ve Genetik", "Müzecilik",
      "Psikoloji", "Radyo, Televizyon ve Sinema", "Rekreasyon (Açıköğretim)", "Rus Dili ve Edebiyatı", "Sanat Tarihi",
      "Siyaset Bilimi ve Kamu Yönetimi", "Siyaset Bilimi ve Uluslararası İlişkiler", "Siyaset Bilimi ve Uluslararası İlişkiler (İngilizce)",
      "Sosyoloji", "Su Bilimleri ve Mühendisliği", "Şehir ve Bölge Planlama", "Tarih", "Tıp", "Tıp (İngilizce)",
      "Türk Dili ve Edebiyatı", "Yapay Zeka ve Veri Mühendisliği (İngilizce)", "Yönetim Bilişim Sistemleri (İngilizce)"
    ]
  };

  String? _selectedUniversity;
  String? _selectedDepartment;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthProvider>().userModel;
    _nameController = TextEditingController(text: user?.fullName ?? user?.name);
    
    // Mevcut verileri dropdown'lara güvenli bir şekilde set et
    if (user != null && _eduData.containsKey(user.university)) {
      _selectedUniversity = user.university;
      if (_eduData[_selectedUniversity]!.contains(user.department)) {
        _selectedDepartment = user.department;
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _updateProfile() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedUniversity == null || _selectedDepartment == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Lütfen üniversite ve bölüm seçiniz.", style: TextStyle(fontSize: 11))),
      );
      return;
    }

    setState(() => _isSaving = true);
    final auth = context.read<AuthProvider>();

    try {
      await FirebaseFirestore.instance.collection('users').doc(auth.userId).update({
        'fullName': _nameController.text.trim(),
        'university': _selectedUniversity,
        'department': _selectedDepartment,
      });

      // 🔄 Kullanıcı modelini uygulamada anlık güncelle
      await auth.fetchUserData();

      if (mounted) {
        KalbDialog.show(
          context: context,
          title: "GÜNCELLENDİ",
          message: "Profil bilgilerin başarıyla kaydedildi.",
          onPressed: () {
            Navigator.pop(context); // Dialog kapat
            Navigator.pop(context); // Sayfadan çık
          }
        );
      }
    } catch (e) {
      debugPrint("Profil güncelleme hatası: $e");
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("PROFİLİ DÜZENLE", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, size: 20, color: Colors.black), 
          onPressed: () => Navigator.pop(context)
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 📸 Profil Fotoğrafı Alanı
              Center(
                child: Stack(
                  children: [
                    CircleAvatar(
                      radius: 50,
                      backgroundColor: Colors.grey.shade50,
                      child: const Icon(Icons.person_outline_rounded, size: 48, color: Colors.black),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: const BoxDecoration(color: Colors.black, shape: BoxShape.circle),
                        child: const Icon(Icons.camera_alt_outlined, color: Colors.white, size: 14),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 48),

              _buildLabel("TAM ADINIZ"),
              _buildNameField(),

              const SizedBox(height: 24),
              _buildLabel("ÜNİVERSİTE"),
              _buildUniversityDropdown(),

              const SizedBox(height: 24),
              _buildLabel("BÖLÜM"),
              _buildDepartmentDropdown(),

              const SizedBox(height: 48),
              
              _isSaving 
                ? const Center(child: CircularProgressIndicator(color: Colors.black, strokeWidth: 2))
                : ElevatedButton(
                    onPressed: _updateProfile,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black,
                      minimumSize: const Size(double.infinity, 56),
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text("KAYDET", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
                  ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, left: 4),
      child: Text(text, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w900, color: Colors.grey, letterSpacing: 1.2)),
    );
  }

  Widget _buildNameField() {
    return TextFormField(
      controller: _nameController,
      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
      decoration: _inputDecoration("Ad Soyad"),
      validator: (v) => v!.isEmpty ? "Bu alan boş bırakılamaz" : null,
    );
  }

  Widget _buildUniversityDropdown() {
    return DropdownButtonFormField<String>(
      value: _selectedUniversity,
      icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Colors.black, size: 20),
      decoration: _inputDecoration("Üniversite Seçin"),
      isExpanded: true,
      items: _eduData.keys.map((String uni) {
        return DropdownMenuItem(
          value: uni, 
          child: Text(uni, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500), overflow: TextOverflow.ellipsis)
        );
      }).toList(),
      onChanged: (value) {
        setState(() {
          _selectedUniversity = value;
          _selectedDepartment = null; // 🔄 Üniversite değişince bölümü sıfırla
        });
      },
    );
  }

  Widget _buildDepartmentDropdown() {
    return DropdownButtonFormField<String>(
      value: _selectedDepartment,
      icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Colors.black, size: 20),
      decoration: _inputDecoration(_selectedUniversity == null ? "Önce Üniversite Seçin" : "Bölüm Seçin"),
      isExpanded: true,
      items: _selectedUniversity == null 
        ? [] 
        : _eduData[_selectedUniversity]!.map((String dept) {
            return DropdownMenuItem(
              value: dept, 
              child: Text(dept, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500), overflow: TextOverflow.ellipsis)
            );
          }).toList(),
      onChanged: _selectedUniversity == null ? null : (value) {
        setState(() => _selectedDepartment = value);
      },
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: Colors.grey.shade300, fontSize: 13),
      filled: true,
      fillColor: const Color(0xFFF9F9F9),
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
    );
  }
}