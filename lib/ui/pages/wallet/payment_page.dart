import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
// ✅ DOĞRU YOLLAR: Bir üst klasöre (pages), oradan bir üste (ui), oradan providers'a.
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
  bool _isLoading = false;

  Future<void> _handleTopUp() async {
    final amount = double.tryParse(_amountController.text);
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Lütfen geçerli bir tutar girin.")),
      );
      return;
    }

    setState(() => _isLoading = true);

    final authProvider = context.read<AuthProvider>();
    final walletProvider = context.read<WalletProvider>();

    try {
      // 💳 DEMO ÖDEME SİSTEMİ: Gerçekte buraya Iyzico vb. entegrasyonu gelir.
      await walletProvider.addMoney(
        userId: authProvider.userId!,
        amount: amount,
        description: "Bakiye Yükleme (Kredi Kartı)",
      );

      if (mounted) {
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
      body: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("YÜKLENECEK TUTAR (₺)", 
              style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: Colors.grey, letterSpacing: 1.2)),
            const SizedBox(height: 12),
            TextField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              autofocus: true,
              style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w900),
              decoration: const InputDecoration(
                hintText: "0.00",
                border: InputBorder.none,
                prefixText: "₺",
                prefixStyle: TextStyle(fontSize: 32, fontWeight: FontWeight.w900, color: Colors.black),
              ),
            ),
            const Divider(height: 40, thickness: 1.5),
            const Spacer(),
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
}