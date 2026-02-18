import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/wallet_provider.dart';
import '../../../core/enums/user_role.dart';
import 'payment_page.dart';
import 'withdraw_page.dart';
import '../../widgets/kalb_dialog.dart';
import '../../widgets/kalb_empty_state.dart';
import '../../widgets/pin_entry_dialog.dart';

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
  }

  // ✅ PIN Doğrulamalı Para Çekme Akışı
  Future<void> _handleWithdraw(double balance) async {
    final auth = context.read<AuthProvider>();

    // 1. PIN Belirlenmiş mi kontrol et
    if (auth.userModel?.transactionPin == null) {
      KalbDialog.show(
        context: context,
        title: "PIN BELİRLENMEMİŞ",
        message: "İşlem yapabilmek için profil ayarlarından bir işlem PIN'i oluşturmalısınız.",
      );
      return;
    }

    // 2. PIN Diyaloğunu Aç
    showDialog(
      context: context,
      builder: (context) => PinEntryDialog(
        onConfirm: (enteredPin) {
          // 3. PIN Doğrula
          if (auth.verifyPin(enteredPin)) {
            if (mounted) {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => WithdrawPage(currentBalance: balance)),
              );
            }
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text("Hatalı PIN kodu!"),
                backgroundColor: Colors.red,
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
        },
      ),
    );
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
            return CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(child: _buildBalanceCard(context, walletProvider.balance)),
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                    child: Text(
                      "İŞLEM GEÇMİŞİ",
                      style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: Colors.black, letterSpacing: 1)
                    ),
                  ),
                ),
                walletProvider.transactions.isEmpty
                    ? const SliverFillRemaining(
                        hasScrollBody: false,
                        child: KalbEmptyState(
                          title: "İŞLEM GEÇMİŞİ BOŞ",
                          subtitle: "Henüz bir bakiye hareketi gerçekleşmedi.",
                          icon: Icons.account_balance_wallet_outlined,
                        ),
                      )
                    : SliverPadding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        sliver: SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (context, index) => _buildTransactionItem(walletProvider.transactions[index]),
                            childCount: walletProvider.transactions.length,
                          ),
                        ),
                      ),
                const SliverToBoxAdapter(child: SizedBox(height: 100)),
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
    final bool isEmployer = auth.userModel?.role == UserRole.employer;

    return Container(
      margin: const EdgeInsets.all(24),
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.15), blurRadius: 30, offset: const Offset(0, 15))
        ],
      ),
      child: Column(
        children: [
          Text(isEmployer ? "KULLANILABİLİR BÜTÇE" : "KULLANILABİLİR BAKİYE", 
            style: const TextStyle(color: Colors.white54, fontSize: 9, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
          const SizedBox(height: 12),
          Text(
            "₺${balance.toStringAsFixed(2)}",
            style: const TextStyle(color: Colors.white, fontSize: 46, fontWeight: FontWeight.w900, letterSpacing: -1.5),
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
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    padding: const EdgeInsets.symmetric(vertical: 18),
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
                        message: "İşlem yapabilmek için hesabınızın onaylı olması gerekmektedir.",
                      );
                    } else if (isEmployer) {
                       KalbDialog.show(context: context, title: "BİLGİ", message: "İşveren bakiye iadesi için destek ile iletişime geçiniz.");
                    } else {
                      _handleWithdraw(balance); // 👈 PIN Kontrollü fonksiyon
                    }
                  },
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: isVerified ? Colors.white24 : Colors.orange.shade800, width: 1.5),
                    foregroundColor: isVerified ? Colors.white : Colors.orange.shade800,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    padding: const EdgeInsets.symmetric(vertical: 18),
                  ),
                  child: Text(isVerified ? (isEmployer ? "YARDIM" : "PARA ÇEK") : "ONAY GEREKLİ", 
                    style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 11, letterSpacing: 1)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionItem(dynamic tx) {
    final bool isIncome = tx.type == 'top-up' || tx.type == 'transfer_received';
    final bool isExpense = tx.type == 'withdraw' || tx.type == 'transfer_sent' || tx.type == 'payment';

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: isIncome ? const Color(0xFFF0FDF4) : (isExpense ? const Color(0xFFFFF1F2) : const Color(0xFFF9F9F9)),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              isIncome ? Icons.south_west_rounded : (isExpense ? Icons.north_east_rounded : Icons.remove_rounded),
              color: isIncome ? Colors.green.shade700 : (isExpense ? Colors.red.shade700 : Colors.black),
              size: 20,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tx.description.toUpperCase(), 
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 11, letterSpacing: 0.5)),
                const SizedBox(height: 4),
                // Tarih formatı için null check
                Text(tx.createdAt != null ? DateFormat('dd MMMM yyyy HH:mm', 'tr').format(tx.createdAt) : "", 
                  style: TextStyle(fontSize: 10, color: Colors.grey.shade400, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            "${isIncome ? '+' : '-'}₺${tx.amount.toStringAsFixed(2)}",
            style: TextStyle(
              fontWeight: FontWeight.w900, 
              fontSize: 14, 
              color: isIncome ? Colors.black : (isExpense ? Colors.red.shade700 : Colors.black)
            ),
          ),
        ],
      ),
    );
  }
}