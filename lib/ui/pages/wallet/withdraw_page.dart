import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/wallet_provider.dart';
import '../../widgets/kalb_dialog.dart';
import '../../widgets/pin_security_sheet.dart';

class WithdrawPage extends StatefulWidget {
  final double currentBalance;
  const WithdrawPage({super.key, required this.currentBalance});

  @override
  State<WithdrawPage> createState() => _WithdrawPageState();
}

class _WithdrawPageState extends State<WithdrawPage> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _ibanController = TextEditingController(text: "TR");
  final _nameController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _amountController.dispose();
    _ibanController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  // 🛡️ GÜVENLİK ADIMI: PIN sorgusunu tetikle ve doğrula
  Future<void> _handleWithdraw() async {
    if (!_formKey.currentState!.validate()) return;

    final double amount = double.tryParse(_amountController.text) ?? 0;

    // Bakiye Kontrolleri (PIN sormadan önce yapmak daha iyi bir UX sunar)
    if (amount > widget.currentBalance) {
      _showError("Yetersiz bakiye.");
      return;
    }
    if (amount < 100) {
      _showError("Minimum çekim tutarı ₺100'dir.");
      return;
    }

    // 1. PIN sorgula
    final bool? isPinCorrect = await PinSecuritySheet.show(context);

    // 2. PIN doğruysa işlemi başlat
    if (isPinCorrect == true) {
      _submitRequest(amount);
    } else if (isPinCorrect == false) {
      if (mounted) {
        _showError("Hatalı PIN kodu! Lütfen tekrar deneyin.");
      }
    }
  }

  Future<void> _submitRequest(double amount) async {
    setState(() => _isLoading = true);
    
    final auth = context.read<AuthProvider>();
    final walletProvider = context.read<WalletProvider>();

    try {
      // 📝 1. Adım: Cüzdan bakiyesini düş ve işlem geçmişine (log) ekle
      // Bu metod WalletProvider içinde 'withdrawMoney' olarak tanımlıydı.
      await walletProvider.withdrawMoney(
        userId: auth.userId!,
        amount: amount,
        iban: _ibanController.text.trim().replaceAll(' ', ''),
      );

      // 📝 2. Adım: Admin paneli için merkezi istek havuzuna ekle
      await FirebaseFirestore.instance.collection('withdraw_requests').add({
        'studentId': auth.userId,
        'studentName': _nameController.text.trim(),
        'amount': amount,
        'iban': _ibanController.text.trim().replaceAll(' ', ''),
        'status': 'pending',
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (mounted) {
        KalbDialog.show(
          context: context,
          title: "TALEP ALINDI",
          message: "Para çekme talebiniz başarıyla oluşturuldu. Kontrollerin ardından 24 saat içinde hesabınıza aktarılacaktır.",
          onPressed: () {
            Navigator.pop(context); // Dialog kapat
            Navigator.pop(context); // Sayfadan çık
          }
        );
      }
    } catch (e) {
      debugPrint("Çekim hatası: $e");
      _showError("Bir hata oluştu, lütfen tekrar deneyin.");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
        backgroundColor: Colors.black,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(20),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("PARA ÇEK", style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18, color: Colors.black), 
          onPressed: () => Navigator.pop(context)
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildBalanceCard(),
              const SizedBox(height: 32),
              _buildLabel("ÇEKİLECEK TUTAR (₺)"),
              _buildTextField(_amountController, "Minimum 100₺", isNumber: true),
              const SizedBox(height: 20),
              _buildLabel("HESAP SAHİBİ (AD SOYAD)"),
              _buildTextField(_nameController, "Banka hesabındaki isim"),
              const SizedBox(height: 20),
              _buildLabel("IBAN NUMARASI"),
              _buildTextField(_ibanController, "TR...", isIban: true, length: 26),
              const SizedBox(height: 40),
              _isLoading
                  ? const Center(child: CircularProgressIndicator(color: Colors.black, strokeWidth: 2))
                  : SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _handleWithdraw,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.black,
                          padding: const EdgeInsets.symmetric(vertical: 18),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                        child: const Text("TALEBİ GÖNDER", style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 13)),
                      ),
                    ),
              const SizedBox(height: 24),
              const Center(
                child: Opacity(
                  opacity: 0.5,
                  child: Text(
                    "Güvenliğiniz için tüm transferler PIN onayı gerektirir.",
                    style: TextStyle(fontSize: 9, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBalanceCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("KULLANILABİLİR", style: TextStyle(color: Colors.white54, fontWeight: FontWeight.w900, fontSize: 8, letterSpacing: 1)),
              SizedBox(height: 4),
              Text("BAKİYENİZ", style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 14)),
            ],
          ),
          Text("₺${widget.currentBalance.toStringAsFixed(2)}", 
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 24)),
        ],
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, left: 4),
      child: Text(text, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w900, color: Colors.grey, letterSpacing: 1)),
    );
  }

  Widget _buildTextField(TextEditingController controller, String hint, {bool isNumber = false, bool isIban = false, int? length}) {
    return TextFormField(
      controller: controller,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      maxLength: length,
      textCapitalization: isIban ? TextCapitalization.characters : TextCapitalization.words,
      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: Colors.grey.shade300, fontSize: 13),
        filled: true,
        fillColor: const Color(0xFFFAFAFA),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: Colors.grey.shade100)),
        contentPadding: const EdgeInsets.all(18),
        counterText: "",
      ),
      validator: (v) {
        if (v == null || v.trim().isEmpty) return "Bu alan boş bırakılamaz.";
        if (isIban && v.length < 24) return "IBAN en az 24 karakter olmalıdır.";
        return null;
      },
    );
  }
}