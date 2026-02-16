import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart'; // ✅ ÇÖZÜM 1: DateFormat hatası için bu import şart
import '../../../providers/auth_provider.dart';
import '../../../providers/wallet_provider.dart';
import '../auth/login_page.dart';
import 'profile_edit_page.dart';
import 'transaction_detail_page.dart';
import 'verification_page.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final wallet = context.watch<WalletProvider>();
    final user = auth.userModel;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "PROFİLİM", 
          style: TextStyle(
            color: Colors.black, 
            fontSize: 12, 
            fontWeight: FontWeight.w900, 
            letterSpacing: 2.0
          )
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: Colors.grey.shade100, height: 1),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          // ✅ ÇÖZÜM 2: void metot olduğu için await kaldırıldı, manuel bekleme eklendi
          if (auth.userId != null) {
            wallet.startWalletListener(auth.userId!);
          }
          await Future.delayed(const Duration(milliseconds: 800));
        },
        color: Colors.black,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            children: [
              const SizedBox(height: 32),
              _buildHeader(context, user), 
              const SizedBox(height: 32),
              _buildWalletCard(wallet),
              
              const Padding(
                padding: EdgeInsets.only(left: 32, top: 40, bottom: 16),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text("SON İŞLEMLER", style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1, color: Colors.grey)),
                ),
              ),

              _buildTransactionList(context, wallet),

              const SizedBox(height: 40),
              
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Column(
                  children: [
                    _buildProfileInfoItem(
                      icon: Icons.school_outlined, 
                      label: "ÜNİVERSİTE", 
                      value: user?.university ?? "Belirtilmemiş"
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      child: Divider(height: 1, color: Color(0xFFF5F5F5)),
                    ),
                    _buildProfileInfoItem(
                      icon: Icons.history_edu_outlined, 
                      label: "BÖLÜM", 
                      value: user?.department ?? "Belirtilmemiş"
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 40),
              _buildActions(context, auth),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  // --- Yardımcı Widgetlar (Öncekiyle Aynı, Sadece Liste Kısmı Formatlandı) ---

  Widget _buildHeader(BuildContext context, user) {
    final bool isVerified = user?.isVerified ?? false;
    final double rating = user?.averageRating ?? 0.0;
    final int reviews = user?.reviewCount ?? 0;

    return Center(
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: isVerified ? Colors.blue : Colors.black, width: 0.5),
            ),
            child: CircleAvatar(
              radius: 40,
              backgroundColor: const Color(0xFFF9F9F9),
              child: Icon(Icons.person_outline, size: 36, color: isVerified ? Colors.blue : Colors.black),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                (user?.fullName ?? "Kullanıcı").toUpperCase(),
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
              ),
              if (isVerified)
                const Padding(
                  padding: EdgeInsets.only(left: 6),
                  child: Icon(Icons.verified, color: Colors.blue, size: 18),
                ),
            ],
          ),
          const SizedBox(height: 8),
          GestureDetector(
            onTap: () {
              if (!isVerified) {
                Navigator.push(
                  context, 
                  MaterialPageRoute(builder: (_) => const VerificationPage())
                );
              }
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: isVerified ? Colors.blue.withOpacity(0.05) : Colors.orange.withOpacity(0.08),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: isVerified ? Colors.blue.withOpacity(0.2) : Colors.orange.shade200, width: 0.5),
              ),
              child: Text(
                isVerified ? "DOĞRULANMIŞ HESAP" : "HESABINI DOĞRULA ❯",
                style: TextStyle(
                  color: isVerified ? Colors.blue : Colors.orange.shade900,
                  fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 0.5
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.star, color: Colors.amber, size: 14),
              Text(" ${rating.toStringAsFixed(1)} ($reviews Değerlendirme)", style: const TextStyle(fontSize: 11, color: Colors.grey, fontWeight: FontWeight.bold)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildWalletCard(WalletProvider wallet) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 32),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.circular(20)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("TOPLAM BAKİYE", style: TextStyle(color: Colors.white60, fontSize: 9, fontWeight: FontWeight.bold, letterSpacing: 1)),
          const SizedBox(height: 8),
          Text("₺${wallet.balance.toStringAsFixed(2)}", style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w900)),
        ],
      ),
    );
  }

  Widget _buildTransactionList(BuildContext context, WalletProvider wallet) {
    if (wallet.transactions.isEmpty) return const Center(child: Text("Henüz işlem yok.", style: TextStyle(fontSize: 11, color: Colors.grey)));

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: wallet.transactions.length > 3 ? 3 : wallet.transactions.length, 
      itemBuilder: (context, index) {
        final tx = wallet.transactions[index];
        final bool isIncome = tx.type == 'income' || tx.type == 'top-up';

        return ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 32),
          leading: CircleAvatar(backgroundColor: const Color(0xFFF9F9F9), radius: 20, child: Icon(isIncome ? Icons.add : Icons.remove, color: Colors.black, size: 16)),
          title: Text(tx.description.toUpperCase(), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 11)),
          subtitle: Text(DateFormat('dd.MM.yyyy').format(tx.createdAt), style: const TextStyle(fontSize: 10, color: Colors.grey)),
          trailing: Text("${isIncome ? '+' : '-'} ₺${tx.amount.toStringAsFixed(2)}", style: TextStyle(fontWeight: FontWeight.w900, fontSize: 13, color: isIncome ? Colors.black : Colors.red.shade900)),
        );
      },
    );
  }

  Widget _buildActions(BuildContext context, AuthProvider auth) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        children: [
          ElevatedButton(
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileEditPage())),
            child: const Text("PROFİLİ DÜZENLE"),
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: () async => await auth.logout(),
            child: Text("HESAPTAN ÇIKIŞ YAP", style: TextStyle(color: Colors.red.shade700, fontWeight: FontWeight.w900, fontSize: 11)),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileInfoItem({required IconData icon, required String label, required String value}) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Colors.black54),
        const SizedBox(width: 16),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: const TextStyle(fontSize: 8, color: Colors.grey, fontWeight: FontWeight.bold)),
          Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
        ]),
      ],
    );
  }
}