import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/wallet_provider.dart';
import '../../widgets/kalb_dialog.dart';

class PaymentPage extends StatefulWidget {
  const PaymentPage({super.key});

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  final _amountController = TextEditingController();
  final _cardHolderController = TextEditingController();
  final _cardNumberController = TextEditingController();
  bool _isLoading = false;

  Future<void> _handleTopUp() async {
    final amount = double.tryParse(_amountController.text);
    
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Lütfen geçerli bir tutar girin.")),
      );
      return;
    }

    if (_cardNumberController.text.length < 16) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Geçersiz kart numarası.")),
      );
      return;
    }

    setState(() => _isLoading = true);

    final authProvider = context.read<AuthProvider>();
    final walletProvider = context.read<WalletProvider>();

    try {
      final lastFour = _cardNumberController.text.substring(_cardNumberController.text.length - 4);
      
      final success = await walletProvider.processPayment(
        userId: authProvider.userId!,
        amount: amount,
        cardHolder: _cardHolderController.text.isEmpty ? "İsimsiz Kart" : _cardHolderController.text.toUpperCase(),
        lastFourDigits: lastFour,
      );

      if (mounted && success) {
        KalbDialog.show(
          context: context,
          title: "BAKİYE YÜKLENDİ",
          message: "₺${amount.toStringAsFixed(2)} başarıyla cüzdanınıza eklendi.",
          onPressed: () {
            Navigator.pop(context); // Dialog kapat
            Navigator.pop(context); // Sayfadan çık
          },
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Hata: $e"), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("BAKİYE YÜKLE", style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("YÜKLENECEK TUTAR (₺)", 
              style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: Colors.grey, letterSpacing: 1.2)),
            TextField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w900),
              decoration: const InputDecoration(
                hintText: "0.00",
                border: InputBorder.none,
                prefixText: "₺",
              ),
            ),
            const SizedBox(height: 20),
            _buildSectionTitle("KART BİLGİLERİ"),
            const SizedBox(height: 16),
            _buildField("KART ÜZERİNDEKİ İSİM", _cardHolderController, hint: "AD SOYAD"),
            const SizedBox(height: 16),
            _buildField("KART NUMARASI", _cardNumberController, hint: "0000 0000 0000 0000", isNumber: true, length: 16),
            const SizedBox(height: 40),
            _isLoading
                ? const Center(child: CircularProgressIndicator(color: Colors.black))
                : ElevatedButton(
                    onPressed: _handleTopUp,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black,
                      minimumSize: const Size(double.infinity, 56),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    child: const Text("GÜVENLİ ÖDEME YAP", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title, 
      style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: Colors.grey, letterSpacing: 1)
    );
  }

  Widget _buildField(String label, TextEditingController ctrl, {String? hint, bool isNumber = false, int? length}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label, 
          style: TextStyle(fontSize: 9, fontWeight: FontWeight.w900, color: Colors.grey.shade400)
        ),
        TextField(
          controller: ctrl,
          keyboardType: isNumber ? TextInputType.number : TextInputType.text,
          maxLength: length,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: Colors.grey.shade200, fontSize: 14),
            counterText: "",
            enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.grey.shade100)),
            focusedBorder: const UnderlineInputBorder(borderSide: BorderSide(color: Colors.black)),
          ),
        ),
      ],
    );
  }
}