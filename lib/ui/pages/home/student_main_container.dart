import 'package:flutter/material.dart';

// ✅ Klasörleme operasyonuna göre güncellenmiş yollar
import '../jobs/student_jobs_page.dart';
import '../applications/my_applications_page.dart';
import '../wallet/wallet_page.dart';
import '../profile/profile_page.dart';

class StudentMainContainer extends StatefulWidget {
  const StudentMainContainer({super.key});

  @override
  State<StudentMainContainer> createState() => _StudentMainContainerState();
}

class _StudentMainContainerState extends State<StudentMainContainer> {
  int _selectedIndex = 0;

  // Sayfalar listesi
  // Not: Eğer sayfa içinde 'const' kuralını bozan bir durum varsa buradaki const'u sildim.
  final List<Widget> _pages = [
    const StudentJobsPage(),
    const MyApplicationsPage(), 
    const WalletPage(),
    const ProfilePage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack( // ✅ UX Rötuşu: Sayfalar arası geçişte durumu korur (Scroll pozisyonu vs.)
        index: _selectedIndex,
        children: _pages,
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
          selectedLabelStyle: const TextStyle(
            fontSize: 10, 
            fontWeight: FontWeight.w900, 
            letterSpacing: 0.5
          ),
          unselectedLabelStyle: const TextStyle(fontSize: 10),
          elevation: 0,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.grid_view_outlined), 
              activeIcon: Icon(Icons.grid_view_rounded), 
              label: "İLANLAR"
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.assignment_outlined), 
              activeIcon: Icon(Icons.assignment_rounded), 
              label: "BAŞVURULAR"
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.account_balance_wallet_outlined), 
              activeIcon: Icon(Icons.account_balance_wallet_rounded), 
              label: "CÜZDAN"
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline), 
              activeIcon: Icon(Icons.person_rounded), 
              label: "PROFİL"
            ),
          ],
        ),
      ),
    );
  }
}