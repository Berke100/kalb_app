import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../core/enums/user_role.dart';
import '../auth/login_page.dart';
import '../home/student_main_container.dart'; 
import '../home/employer_home_page.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    
    // 🎭 Animasyon Ayarları
    _controller = AnimationController(
      vsync: this, 
      duration: const Duration(milliseconds: 1500)
    );
    
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInQuint)
    );
    
    _controller.forward();
    _navigateToNext();
  }

  Future<void> _navigateToNext() async {
    // ⏳ Logonun hafızalara kazınması için minimum bekleme süresi
    await Future.delayed(const Duration(milliseconds: 2500)); 
    
    if (!mounted) return;

    final auth = context.read<AuthProvider>();

    // 🔥 Firebase verilerinin (userModel, role) hazır olduğundan emin oluyoruz
    int attempts = 0;
    while (auth.isLoading && attempts < 15) {
      await Future.delayed(const Duration(milliseconds: 200));
      attempts++;
    }

    if (!mounted) return;

    // 🚀 Oturum ve Rol Bazlı Yönlendirme
    if (!auth.isLoggedIn) {
      _goToPage(const LoginPage());
    } else {
      _handleRoleBasedNavigation(auth);
    }
  }

  void _handleRoleBasedNavigation(AuthProvider auth) {
    Widget targetPage;
    
    // Enum bazlı kontrol: student mı employer mı?
    if (auth.role == UserRole.student) {
      targetPage = const StudentMainContainer();
    } else if (auth.role == UserRole.employer) {
      targetPage = const EmployerHomePage();
    } else {
      targetPage = const LoginPage();
    }
    
    _goToPage(targetPage);
  }

  void _goToPage(Widget page) {
    if (mounted) {
      Navigator.pushAndRemoveUntil(
        context, 
        MaterialPageRoute(builder: (_) => page),
        (route) => false,
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black, // ⚫ Tam siyah asalet
      body: Center(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // 🔳 AÇILIŞ LOGOSU (k.png)
              Image.asset(
                'assets/images/k.png', 
                width: 65, 
                fit: BoxFit.contain,
                // Resim yüklenemezse veya bulunamazsa ikon göster
                errorBuilder: (context, error, stackTrace) => 
                    const Icon(Icons.favorite, color: Colors.white, size: 40),
              ),
              
              const SizedBox(height: 60),
              
              // 📏 Minimalist Yükleme Göstergesi
              const SizedBox(
                width: 30,
                height: 1.2,
                child: LinearProgressIndicator(
                  backgroundColor: Colors.white10,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              ),
              
              const SizedBox(height: 40),
              
              // 🖋️ Alt Metin
              const Text(
                "KAMPÜSÜN KALBİ",
                style: TextStyle(
                  color: Colors.white24,
                  fontSize: 9,
                  fontWeight: FontWeight.w400,
                  letterSpacing: 8, // Geniş harf arası mesafe premium hissettirir
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}