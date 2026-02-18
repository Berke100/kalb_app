import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart'; 
import '../../../providers/auth_provider.dart';
import '../../../providers/wallet_provider.dart';
import '../../../core/enums/user_role.dart';
import '../auth/login_page.dart';
import 'profile_edit_page.dart';
import 'verification_page.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final wallet = context.watch<WalletProvider>();
    final user = auth.userModel;
    final bool isEmployer = user?.role == UserRole.employer;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "PROFİLİM", 
          style: TextStyle(color: Colors.black, fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: 2.0)
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: Colors.grey.shade100, height: 1),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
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
              
              // İSTATİSTİK KARTLARI (Güven Skoru için yeni eklendi)
              _buildTrustStats(user),
              
              const SizedBox(height: 24),
              _buildWalletCard(wallet, isEmployer),
              
              const Padding(
                padding: EdgeInsets.only(left: 32, top: 40, bottom: 16),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text("SON İŞLEMLER", style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1, color: Colors.grey)),
                ),
              ),

              _buildTransactionList(context, wallet),

              const SizedBox(height: 32),
              
              // ROL BAZLI BİLGİ ALANI
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Column(
                  children: [
                    if (isEmployer) ...[
                      _buildProfileInfoItem(
                        icon: Icons.business_center_outlined, 
                        label: "SEKTÖR", 
                        value: user?.department ?? "Belirtilmemiş" // İşveren için sektör bilgisi
                      ),
                    ] else ...[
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
                  ],
                ),
              ),

              const SizedBox(height: 40),
              _buildActions(context, auth),
              const SizedBox(height: 60),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, user) {
    final bool isVerified = user?.isVerified ?? false;

    return Center(
      child: Column(
        children: [
          Stack(
            alignment: Alignment.bottomRight,
            children: [
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: isVerified ? Colors.blue : Colors.black12, width: 1),
                ),
                child: CircleAvatar(
                  radius: 45,
                  backgroundColor: const Color(0xFFF9F9F9),
                  child: Icon(
                    user?.role == UserRole.employer ? Icons.business_rounded : Icons.person_outline, 
                    size: 40, 
                    color: Colors.black
                  ),
                ),
              ),
              if (isVerified)
                const CircleAvatar(
                  radius: 12,
                  backgroundColor: Colors.white,
                  child: Icon(Icons.verified, color: Colors.blue, size: 20),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            (user?.fullName ?? "Kullanıcı").toUpperCase(),
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, letterSpacing: -0.5),
          ),
          const SizedBox(height: 12),
          _buildVerificationBadge(context, isVerified),
        ],
      ),
    );
  }

  Widget _buildTrustStats(user) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Row(
        children: [
          Expanded(
            child: _statItem(
              user?.averageRating?.toStringAsFixed(1) ?? "0.0", 
              "PUAN", 
              Icons.star_rounded, 
              Colors.amber
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _statItem(
              user?.reviewCount?.toString() ?? "0", 
              "YORUM", 
              Icons.chat_bubble_outline_rounded, 
              Colors.blue
            ),
          ),
        ],
      ),
    );
  }

  Widget _statItem(String value, String label, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF5F5F5)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 8),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
          Text(label, style: const TextStyle(color: Colors.grey, fontSize: 8, fontWeight: FontWeight.w900)),
        ],
      ),
    );
  }

  Widget _buildVerificationBadge(BuildContext context, bool isVerified) {
    return GestureDetector(
      onTap: () {
        if (!isVerified) {
          Navigator.push(context, MaterialPageRoute(builder: (_) => const VerificationPage()));
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isVerified ? Colors.blue.withOpacity(0.05) : Colors.orange.withOpacity(0.08),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isVerified ? Colors.blue.withOpacity(0.2) : Colors.orange.shade200, width: 0.5),
        ),
        child: Text(
          isVerified ? "ONAYLI HESAP" : "HESABINI DOĞRULA ❯",
          style: TextStyle(
            color: isVerified ? Colors.blue : Colors.orange.shade900,
            fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 0.5
          ),
        ),
      ),
    );
  }

  Widget _buildWalletCard(WalletProvider wallet, bool isEmployer) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 32),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.black, 
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 20, offset: const Offset(0, 10))]
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(isEmployer ? "KULLANILABİLİR BÜTÇE" : "TOPLAM BAKİYE", 
                style: const TextStyle(color: Colors.white54, fontSize: 8, fontWeight: FontWeight.bold, letterSpacing: 1)),
              const SizedBox(height: 4),
              Text("₺${wallet.balance.toStringAsFixed(2)}", 
                style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w900)),
            ],
          ),
          const Icon(Icons.account_balance_wallet_outlined, color: Colors.white24, size: 32),
        ],
      ),
    );
  }

  Widget _buildTransactionList(BuildContext context, WalletProvider wallet) {
    if (wallet.transactions.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 20),
        child: Text("Henüz bir işlem gerçekleşmedi.", style: TextStyle(fontSize: 11, color: Colors.grey)),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: wallet.transactions.length > 3 ? 3 : wallet.transactions.length, 
      itemBuilder: (context, index) {
        final tx = wallet.transactions[index];
        final bool isIncome = tx.type == 'income' || tx.type == 'top-up';

        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 32, vertical: 4),
          decoration: BoxDecoration(
            color: const Color(0xFFFDFDFD),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFF5F5F5)),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16),
            leading: Icon(isIncome ? Icons.south_west_rounded : Icons.north_east_rounded, 
              color: isIncome ? Colors.green : Colors.red, size: 16),
            title: Text(tx.description.toUpperCase(), 
              style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 10, letterSpacing: 0.2)),
            subtitle: Text(DateFormat('dd.MM.yyyy').format(tx.createdAt), 
              style: const TextStyle(fontSize: 9, color: Colors.grey)),
            trailing: Text("${isIncome ? '+' : '-'}₺${tx.amount.toStringAsFixed(2)}", 
              style: TextStyle(fontWeight: FontWeight.w900, fontSize: 13, color: isIncome ? Colors.black : Colors.red.shade900)),
          ),
        );
      },
    );
  }

  Widget _buildActions(BuildContext context, AuthProvider auth) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        children: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileEditPage())),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                elevation: 0,
              ),
              child: const Text("PROFİLİ DÜZENLE", style: TextStyle(fontWeight: FontWeight.w900, fontSize: 12, letterSpacing: 1)),
            ),
          ),
          const SizedBox(height: 16),
          TextButton(
            onPressed: () async => await auth.logout(),
            child: Text("HESAPTAN ÇIKIŞ YAP", 
              style: TextStyle(color: Colors.red.shade700, fontWeight: FontWeight.w900, fontSize: 11, letterSpacing: 0.5)),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileInfoItem({required IconData icon, required String label, required String value}) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: const Color(0xFFF9F9F9), borderRadius: BorderRadius.circular(12)),
          child: Icon(icon, size: 20, color: Colors.black),
        ),
        const SizedBox(width: 16),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: const TextStyle(fontSize: 8, color: Colors.grey, fontWeight: FontWeight.w900, letterSpacing: 0.5)),
          Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900)),
        ]),
      ],
    );
  }
}