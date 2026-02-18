import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../core/enums/user_role.dart';

import 'home/student_home_page.dart';
import 'home/employer_home_page.dart';
import 'jobs/employer_jobs_page.dart';
import 'applications/my_applications_page.dart';
import 'wallet/wallet_page.dart';
import 'profile/profile_page.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    // Rol kontrolü: UserRole enum yapına göre (Employer/Student)
    final bool isEmployer = auth.role == UserRole.employer;

    // Sayfa Listesi - Senin klasör yapındaki sayfalara göre eşlendi
    final List<Widget> pages = [
      isEmployer ? const EmployerHomePage() : const StudentHomePage(),
      isEmployer ? const EmployerJobsPage() : const MyApplicationsPage(),
      const WalletPage(),
      const ProfilePage(),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: pages,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: Colors.grey.shade100, width: 1)),
        ),
        child: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: (index) => setState(() => _selectedIndex = index),
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          selectedItemColor: Colors.black,
          unselectedItemColor: Colors.grey.shade400,
          selectedLabelStyle: const TextStyle(fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 0.5),
          unselectedLabelStyle: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700),
          elevation: 0,
          items: [
            const BottomNavigationBarItem(
              icon: Icon(Icons.grid_view_rounded),
              label: 'KEŞFET',
            ),
            BottomNavigationBarItem(
              icon: Icon(isEmployer ? Icons.campaign_outlined : Icons.assignment_outlined),
              label: isEmployer ? 'İLANLARIM' : 'BAŞVURULARIM',
            ),
            const BottomNavigationBarItem(
              icon: Icon(Icons.account_balance_wallet_outlined),
              label: 'CÜZDAN',
            ),
            const BottomNavigationBarItem(
              icon: Icon(Icons.person_outline_rounded),
              label: 'PROFİL',
            ),
          ],
        ),
      ),
    );
  }
}