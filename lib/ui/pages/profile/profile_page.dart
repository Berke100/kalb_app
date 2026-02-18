import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart'; 
import '../../../providers/auth_provider.dart';
import '../../../providers/wallet_provider.dart';
import '../../../core/enums/user_role.dart';
import '../wallet/wallet_page.dart';
import '../jobs/employer_jobs_page.dart';
import '../applications/my_applications_page.dart';
import 'pin_setup_page.dart';
import 'profile_edit_page.dart';
import 'document_upload_page.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final wallet = context.watch<WalletProvider>();
    final user = auth.userModel;
    final bool isEmployer = auth.role == UserRole.employer;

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
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded, color: Colors.redAccent, size: 20),
            onPressed: () => auth.logout(),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          if (auth.userId != null) {
            wallet.startWalletListener(auth.userId!);
          }
          await auth.fetchUserData(); 
        },
        color: Colors.black,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            children: [
              const SizedBox(height: 32),
              _buildHeader(context, auth), 
              const SizedBox(height: 32),
              
              _buildTrustStats(user),
              
              const SizedBox(height: 24),
              _buildWalletCard(context, wallet, isEmployer),
              
              const SizedBox(height: 32),
              _buildMenuSection(context, isEmployer, user?.transactionPin != null),

              const SizedBox(height: 32),
              _buildInfoSection(user, isEmployer),

              const SizedBox(height: 40),
              _buildActions(context),
              const SizedBox(height: 60),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, AuthProvider auth) {
    final user = auth.userModel;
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
                  child: Text(
                    user?.name[0].toUpperCase() ?? "K",
                    style: const TextStyle(color: Colors.black, fontSize: 32, fontWeight: FontWeight.w900),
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
            (user?.name ?? "Kullanıcı").toUpperCase(),
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, letterSpacing: -0.5),
          ),
          const SizedBox(height: 12),
          _buildVerificationBadge(context, auth), 
        ],
      ),
    );
  }

  Widget _buildVerificationBadge(BuildContext context, AuthProvider auth) {
    final user = auth.userModel;
    final bool isVerified = user?.isVerified ?? false;
    final bool isDocUploaded = user?.isDocUploaded ?? false;

    String text = "HESABINI DOĞRULA ❯";
    Color baseColor = Colors.orange;

    if (isVerified) {
      text = "ONAYLI HESAP";
      baseColor = Colors.blue;
    } else if (isDocUploaded) {
      text = "ONAY BEKLENİYOR...";
      baseColor = Colors.grey;
    }

    return GestureDetector(
      onTap: () {
        if (!isVerified && !isDocUploaded) {
          Navigator.push(context, MaterialPageRoute(builder: (_) => const DocumentUploadPage()));
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: baseColor.withOpacity(0.08),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: baseColor.withOpacity(0.2), width: 0.5),
        ),
        child: Text(
          text,
          style: TextStyle(color: baseColor, fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 0.5),
        ),
      ),
    );
  }

  Widget _buildTrustStats(dynamic user) {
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

  Widget _buildWalletCard(BuildContext context, WalletProvider wallet, bool isEmployer) {
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const WalletPage())),
      child: Container(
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
            const Icon(Icons.chevron_right_rounded, color: Colors.white, size: 28),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuSection(BuildContext context, bool isEmployer, bool hasPin) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("YÖNETİM", style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: Colors.grey, letterSpacing: 1)),
          const SizedBox(height: 16),
          _buildMenuTile(
            context,
            icon: isEmployer ? Icons.campaign_rounded : Icons.assignment_turned_in_rounded,
            title: isEmployer ? "İLANLARIMI YÖNET" : "BAŞVURULARIM",
            onTap: () => Navigator.push(context, MaterialPageRoute(
              builder: (_) => isEmployer ? const EmployerJobsPage() : const MyApplicationsPage(),
            )),
          ),
          _buildMenuTile(
            context,
            icon: Icons.lock_person_rounded,
            title: "İŞLEM PIN'İ AYARLA",
            subtitle: hasPin ? "PIN Aktif" : "Henüz Belirlenmedi",
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PinSetupPage())),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoSection(dynamic user, bool isEmployer) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("BİLGİLER", style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: Colors.grey, letterSpacing: 1)),
          const SizedBox(height: 16),
          if (isEmployer) 
            _buildProfileInfoItem(icon: Icons.business_center_outlined, label: "SEKTÖR", value: user?.department ?? "Belirtilmemiş")
          else ...[
            _buildProfileInfoItem(icon: Icons.school_outlined, label: "ÜNİVERSİTE", value: user?.university ?? "Belirtilmemiş"),
            const SizedBox(height: 12),
            _buildProfileInfoItem(icon: Icons.history_edu_outlined, label: "BÖLÜM", value: user?.department ?? "Belirtilmemiş"),
          ],
        ],
      ),
    );
  }

  Widget _buildMenuTile(BuildContext context, {required IconData icon, required String title, String? subtitle, required VoidCallback onTap}) {
    return ListTile(
      onTap: onTap,
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: Colors.black, size: 22),
      title: Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w900)),
      subtitle: subtitle != null ? Text(subtitle, style: const TextStyle(fontSize: 10, color: Colors.grey)) : null,
      trailing: const Icon(Icons.chevron_right_rounded, color: Colors.black26),
    );
  }

  Widget _buildActions(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: SizedBox(
        width: double.infinity,
        child: OutlinedButton(
          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileEditPage())),
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16),
            side: const BorderSide(color: Colors.black12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          child: const Text("PROFİLİ DÜZENLE", style: TextStyle(color: Colors.black, fontWeight: FontWeight.w900, fontSize: 11, letterSpacing: 1)),
        ),
      ),
    );
  }

  Widget _buildProfileInfoItem({required IconData icon, required String label, required String value}) {
    return Row(
      children: [
        Icon(icon, size: 18, color: Colors.black38),
        const SizedBox(width: 16),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: const TextStyle(fontSize: 8, color: Colors.grey, fontWeight: FontWeight.w900)),
          Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w900)),
        ]),
      ],
    );
  }
}