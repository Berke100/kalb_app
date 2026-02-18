import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../core/enums/user_role.dart';
import '../auth/login_page.dart';
import '../main_screen.dart'; // ✅ Merkezi yönetim ekranı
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
    
    // 🎭 Animasyon Ayarları: 1.5 saniye süren yumuşak bir geçiş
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
    // ⏳ Logonun ve markanın akılda kalması için minimum bekleme
    await Future.delayed(const Duration(milliseconds: 2500)); 
    
    if (!mounted) return;

    final auth = context.read<AuthProvider>();

    // 🔥 Firebase verilerinin (userModel, role) tam yüklenmesini bekleyen güvenlik döngüsü
    int attempts = 0;
    while (auth.isLoading && attempts < 15) {
      await Future.delayed(const Duration(milliseconds: 200));
      attempts++;
    }

    if (!mounted) return;

    // 🚀 Oturum Durumuna Göre Yönlendirme
    if (!auth.isLoggedIn) {
      _goToPage(const LoginPage());
    } else {
      _handleRoleBasedNavigation(auth);
    }
  }

  void _handleRoleBasedNavigation(AuthProvider auth) {
    // Navigasyon rotasını belirle
    Widget targetPage;
    
    if (auth.role == UserRole.student) {
      // Öğrenciler için BottomNavigationBar içeren ana yapı
      targetPage = const MainScreen(); 
    } else if (auth.role == UserRole.employer) {
      // İşverenler için özelleştirilmiş ana sayfa veya ana yapı
      targetPage = const MainScreen(); 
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
        (route) => false, // Geri dönüşü engellemek için stack'i temizle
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
      backgroundColor: Colors.black, // ⚫ Saf siyah asalet
      body: Center(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // 🔳 MARKANIN KALBİ: AÇILIŞ LOGOSU
              Image.asset(
                'assets/images/k.png', 
                width: 65, 
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) => 
                    const Icon(Icons.favorite, color: Colors.white, size: 40),
              ),
              
              const SizedBox(height: 60),
              
              // 📏 Minimalist Yükleme Göstergesi (Tek bir çizgi)
              const SizedBox(
                width: 30,
                height: 1.2,
                child: LinearProgressIndicator(
                  backgroundColor: Colors.white10,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              ),
              
              const SizedBox(height: 40),
              
              // 🖋️ Slogan: Geniş harf arası mesafe ile premium hissiyat
              const Text(
                "KAMPÜSÜN KALBİ",
                style: TextStyle(
                  color: Colors.white24,
                  fontSize: 9,
                  fontWeight: FontWeight.w400,
                  letterSpacing: 8,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}