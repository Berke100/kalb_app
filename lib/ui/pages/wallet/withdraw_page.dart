import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import '../../../../providers/auth_provider.dart';
import '../../widgets/kalb_dialog.dart';
import '../../widgets/pin_security_sheet.dart'; // ✅ Yeni eklediğimiz güvenlik widget'ı

class WithdrawPage extends StatefulWidget {
  final double currentBalance;
  const WithdrawPage({super.key, required this.currentBalance});

  @override
  State<WithdrawPage> createState() => _WithdrawPageState();
}

class _WithdrawPageState extends State<WithdrawPage> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _ibanController = TextEditingController(text: "TR"); // ✅ Kullanıcı kolaylığı
  final _nameController = TextEditingController();
  bool _isLoading = false;

  // 🛡️ GÜVENLİK ADIMI: PIN sorgusunu burada tetikliyoruz
  Future<void> _handleWithdraw() async {
    if (!_formKey.currentState!.validate()) return;

    // 1. Önce PIN sorgula
    final bool? isPinCorrect = await PinSecuritySheet.show(context);

    // 2. PIN doğruysa (veya null değilse) asıl işlemi başlat
    if (isPinCorrect == true) {
      _submitRequest();
    } else if (isPinCorrect == false) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Hatalı PIN kodu! Lütfen tekrar deneyin."),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Future<void> _submitRequest() async {
    final double amount = double.tryParse(_amountController.text) ?? 0;

    // Bakiye Kontrolleri
    if (amount > widget.currentBalance) {
      _showError("Yetersiz bakiye.");
      return;
    }
    if (amount < 100) {
      _showError("Minimum çekim tutarı ₺100'dir.");
      return;
    }

    setState(() => _isLoading = true);
    final auth = context.read<AuthProvider>();

    try {
      // 📝 Firestore'a Kaydet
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
          message: "Para çekme talebiniz sıraya alındı. Genellikle 24 saat içinde tamamlanır.",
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
      SnackBar(content: Text(msg), backgroundColor: Colors.black, behavior: SnackBarBehavior.floating),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("PARA ÇEK"),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18, color: Colors.black), 
          onPressed: () => Navigator.pop(context)
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildBalanceInfo(),
              const SizedBox(height: 40),
              _buildLabel("ÇEKİLECEK TUTAR (₺)"),
              _buildTextField(_amountController, "Örn: 150", isNumber: true),
              const SizedBox(height: 24),
              _buildLabel("AD SOYAD (BANKA HESABI)"),
              _buildTextField(_nameController, "Hesap sahibinin adı"),
              const SizedBox(height: 24),
              _buildLabel("IBAN"),
              _buildTextField(_ibanController, "TR...", isIban: true),
              const SizedBox(height: 48),
              _isLoading
                  ? const Center(child: CircularProgressIndicator(color: Colors.black, strokeWidth: 2))
                  : ElevatedButton(
                      onPressed: _handleWithdraw, // ✅ PIN Güvenlikli tetikleyici
                      child: const Text("TALEBİ GÖNDER"),
                    ),
              const SizedBox(height: 20),
              const Center(
                child: Text(
                  "Güvenliğiniz için bu işlem PIN onayı gerektirir.",
                  style: TextStyle(color: Colors.grey, fontSize: 10),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBalanceInfo() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F8F8),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFF0F0F0)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Mevcut Bakiye", style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold, fontSize: 11)),
              SizedBox(height: 4),
              Text("Kullanılabilir", style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 9)),
            ],
          ),
          Text("₺${widget.currentBalance.toStringAsFixed(2)}", style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 22)),
        ],
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10, left: 4),
      child: Text(text, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: Colors.black, letterSpacing: 1.2)),
    );
  }

  Widget _buildTextField(TextEditingController controller, String hint, {bool isNumber = false, bool isIban = false}) {
    return TextFormField(
      controller: controller,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      textCapitalization: isIban ? TextCapitalization.characters : TextCapitalization.words,
      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, letterSpacing: 0.5),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: Colors.grey.shade300),
        filled: true,
        fillColor: const Color(0xFFF9F9F9),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
        contentPadding: const EdgeInsets.all(20),
      ),
      validator: (v) {
        if (v == null || v.isEmpty) return "Zorunlu alan";
        if (isIban && v.length < 20) return "Geçersiz IBAN formatı";
        return null;
      },
    );
  }
}