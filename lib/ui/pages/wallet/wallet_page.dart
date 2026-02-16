import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/wallet_provider.dart';
import 'payment_page.dart'; // ✅ Aynı klasördeler
import 'withdraw_page.dart'; // ✅ Aynı klasördeler
import '../../widgets/kalb_dialog.dart';
import '../../widgets/kalb_empty_state.dart'; // ✅ Yeni eklenen merkezi widget
import '../../widgets/pin_security_sheet.dart'; // ✅ Yeni eklenen güvenlik widget'ı

class WalletPage extends StatefulWidget {
  const WalletPage({super.key});

  @override
  State<WalletPage> createState() => _WalletPageState();
}

class _WalletPageState extends State<WalletPage> {
  @override
  void initState() {
    super.initState();
    _refreshData();
  }

  Future<void> _refreshData() async {
    final userId = context.read<AuthProvider>().userId;
    if (userId != null) {
      context.read<WalletProvider>().startWalletListener(userId);
    }
    await Future.delayed(const Duration(seconds: 1));
  }

  // 🛡️ PIN Sorgusu ve Yönlendirme Mantığı
  Future<void> _handleWithdraw(double balance) async {
    final bool? isPinCorrect = await PinSecuritySheet.show(context);

    if (isPinCorrect == true) {
      if (mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => WithdrawPage(currentBalance: balance)),
        );
      }
    } else if (isPinCorrect == false) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Hatalı PIN kodu!"),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "CÜZDANIM",
          style: TextStyle(color: Colors.black, fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: 1.5)
        ),
        centerTitle: true,
      ),
      body: RefreshIndicator(
        onRefresh: _refreshData,
        color: Colors.black,
        backgroundColor: Colors.white,
        child: Consumer<WalletProvider>(
          builder: (context, walletProvider, _) {
            return ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                _buildBalanceCard(context, walletProvider.balance),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  child: Text(
                    "SON İŞLEMLER",
                    style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: Colors.black, letterSpacing: 1)
                  ),
                ),
                walletProvider.transactions.isEmpty
                    ? const SizedBox(
                        height: 300,
                        child: KalbEmptyState( // ✅ Merkezi widget kullanıldı
                          title: "İŞLEM GEÇMİŞİ BOŞ",
                          subtitle: "Henüz bir ödeme almadınız veya yükleme yapmadınız.",
                          icon: Icons.account_balance_wallet_outlined,
                        ),
                      )
                    : _buildTransactionList(walletProvider.transactions),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildBalanceCard(BuildContext context, double balance) {
    final auth = context.watch<AuthProvider>();
    final isVerified = auth.userModel?.isVerified ?? false;

    return Container(
      margin: const EdgeInsets.all(24),
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 25, offset: const Offset(0, 12))
        ],
      ),
      child: Column(
        children: [
          const Text("KULLANILABİLİR BAKİYE", 
            style: TextStyle(color: Colors.white54, fontSize: 9, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
          const SizedBox(height: 12),
          Text(
            "₺${balance.toStringAsFixed(2)}",
            style: const TextStyle(color: Colors.white, fontSize: 42, fontWeight: FontWeight.w900, letterSpacing: -1),
          ),
          const SizedBox(height: 32),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PaymentPage())),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    elevation: 0,
                  ),
                  child: const Text("YÜKLE", style: TextStyle(fontWeight: FontWeight.w900, fontSize: 11, letterSpacing: 1)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    if (!isVerified) {
                      KalbDialog.show(
                        context: context,
                        title: "ONAYSIZ HESAP",
                        message: "Para çekebilmek için hesabınızın onaylı olması gerekmektedir.",
                      );
                    } else {
                      _handleWithdraw(balance); // ✅ Yeni güvenlikli metod
                    }
                  },
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: isVerified ? Colors.white24 : Colors.orange.shade800),
                    foregroundColor: isVerified ? Colors.white : Colors.orange.shade800,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: Text(isVerified ? "PARA ÇEK" : "ONAY GEREKLİ", 
                    style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 11, letterSpacing: 1)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionList(List transactions) {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 0),
      itemCount: transactions.length,
      separatorBuilder: (context, index) => Divider(color: Colors.grey.shade50, height: 32),
      itemBuilder: (context, index) {
        final tx = transactions[index];
        final bool isTopUp = tx.type == 'top-up';

        return Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isTopUp ? const Color(0xFFF0FDF4) : const Color(0xFFF9F9F9),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                isTopUp ? Icons.add_rounded : Icons.remove_rounded,
                color: isTopUp ? Colors.green.shade700 : Colors.black,
                size: 20,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(tx.description.toUpperCase(), 
                    style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 11, letterSpacing: 0.5)),
                  const SizedBox(height: 4),
                  Text(DateFormat('dd.MM.yyyy HH:mm').format(tx.createdAt), 
                    style: TextStyle(fontSize: 10, color: Colors.grey.shade400, fontWeight: FontWeight.w600)),
                ],
              ),
            ),
            Text(
              "${isTopUp ? '+' : '-'}₺${tx.amount.toStringAsFixed(2)}",
              style: TextStyle(
                fontWeight: FontWeight.w900, 
                fontSize: 14, 
                color: isTopUp ? Colors.green.shade700 : Colors.black
              ),
            ),
          ],
        );
      },
    );
  }
}