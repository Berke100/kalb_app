import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; 
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'firebase_options.dart';

// Sayfalar
import 'ui/pages/common/splash_page.dart';
import 'ui/pages/auth/login_page.dart';
import 'ui/pages/main_screen.dart'; 

// Providers
import 'providers/auth_provider.dart';
import 'providers/job_provider.dart';
import 'providers/application_provider.dart';
import 'providers/wallet_provider.dart';
import 'providers/chat_provider.dart';
import 'providers/user_location_provider.dart';
import 'providers/notification_provider.dart';
import 'providers/admin_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // 🌍 Türkçe tarih formatı desteği
  await initializeDateFormatting('tr_TR', null); 

  // 🔥 Firebase İlklendirme
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // 🛠️ Firestore Web Yapılandırması (Kritik)
  // Web üzerinde takılmayı önlemek için persistence kapatıldı.
  FirebaseFirestore.instance.settings = const Settings(
    persistenceEnabled: false, 
  );

  // 🔋 Sistem Arayüz Ayarları
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    systemNavigationBarColor: Colors.white,
    systemNavigationBarIconBrightness: Brightness.dark,
  ));

  // 📱 Ekran yönünü dikeyde sabitle
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => UserLocationProvider()),
        ChangeNotifierProvider(create: (_) => JobProvider()),
        ChangeNotifierProvider(create: (_) => ApplicationProvider()),
        ChangeNotifierProvider(create: (_) => WalletProvider()),
        ChangeNotifierProvider(create: (_) => ChatProvider()),
        ChangeNotifierProvider(create: (_) => NotificationProvider()),
        ChangeNotifierProvider(create: (_) => AdminProvider()), 
      ],
      child: const KalbApp(),
    ),
  );
}

class KalbApp extends StatelessWidget {
  const KalbApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, auth, _) {
        return MaterialApp(
          title: 'Kalb',
          debugShowCheckedModeBanner: false,
          themeMode: ThemeMode.system,

          // ☀️ AYDINLIK TEMA
          theme: _buildTheme(isDark: false),

          // 🌙 KOYU TEMA (Kalb OLED Black)
          darkTheme: _buildTheme(isDark: true),
          
          home: _getHome(auth), 
        );
      },
    );
  }

  // 🚦 OTOMATİK YÖNLENDİRME MANTIĞI (GÜNCELLENDİ)
  Widget _getHome(AuthProvider auth) {
    // 1. ÖNCELİK: Oturum var mı? Varsa bekleme yapma, içeri al.
    // Bu sayede Firestore verileri gelene kadar boş ekranda takılı kalmazsın.
    if (auth.isLoggedIn) {
      return const MainScreen(); 
    }
    
    // 2. ÖNCELİK: Eğer hala yükleme aşamasındaysa ve oturum yoksa Splash göster.
    if (auth.isLoading) {
      return const SplashPage(); 
    }
    
    // 3. ÖNCELİK: Oturum yoksa Login ekranına yönlendir.
    return const LoginPage(); 
  }

  // Tema yardımcı metodu
  ThemeData _buildTheme({required bool isDark}) {
    return ThemeData(
      useMaterial3: true,
      fontFamily: 'Outfit',
      scaffoldBackgroundColor: isDark ? Colors.black : Colors.white,
      colorScheme: ColorScheme.fromSeed(
        seedColor: Colors.black,
        primary: isDark ? Colors.white : Colors.black,
        surface: isDark ? const Color(0xFF121212) : Colors.white,
        brightness: isDark ? Brightness.dark : Brightness.light,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: isDark ? Colors.black : Colors.white,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: isDark ? Colors.white : Colors.black, size: 20),
        titleTextStyle: TextStyle(
          color: isDark ? Colors.white : Colors.black, 
          fontWeight: FontWeight.w900, 
          fontSize: 13, 
          letterSpacing: 1.5,
        ),
      ),
      elevatedButtonTheme: _elevatedButtonTheme(isDark: isDark),
      inputDecorationTheme: _inputTheme(isDark: isDark),
    );
  }

  ElevatedButtonThemeData _elevatedButtonTheme({required bool isDark}) {
    return ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: isDark ? Colors.white : Colors.black,
        foregroundColor: isDark ? Colors.black : Colors.white,
        elevation: 0,
        minimumSize: const Size(double.infinity, 54),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13, letterSpacing: 1),
      ),
    );
  }

  InputDecorationTheme _inputTheme({required bool isDark}) {
    return InputDecorationTheme(
      filled: true,
      fillColor: isDark ? const Color(0xFF1E1E1E) : Colors.grey.shade50,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      hintStyle: TextStyle(color: Colors.grey.shade500, fontSize: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: isDark ? Colors.white : Colors.black, width: 1.2),
      ),
    );
  }
}