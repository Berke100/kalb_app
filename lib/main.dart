import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; 
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'firebase_options.dart';

// Sayfalar
import 'ui/pages/common/splash_page.dart';

// Providers
import 'providers/auth_provider.dart';
import 'providers/job_provider.dart';
import 'providers/application_provider.dart';
import 'providers/wallet_provider.dart';
import 'providers/chat_provider.dart';
import 'providers/user_location_provider.dart';
import 'providers/notification_provider.dart';
import 'providers/admin_provider.dart'; // ✅ Kağan'ın AdminProvider'ı eklendi

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // 🌍 Türkçe tarih formatı desteği
  await initializeDateFormatting('tr_TR', null); 

  // 🔥 Firebase ilklendirme
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // 🔋 Sistem Arayüz Ayarları (StatusBar & NavigationBar)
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
        // Not: AdminProvider'ı ChangeNotifier yaparsan buraya ekleyebilirsin. 
        // Şu an düz class olduğu için Provider olarak ekliyoruz:
        Provider(create: (_) => AdminProvider()), 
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
          theme: ThemeData(
            useMaterial3: true,
            fontFamily: 'Outfit',
            scaffoldBackgroundColor: Colors.white,
            colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.black,
              primary: Colors.black,
              surface: Colors.white,
              brightness: Brightness.light,
            ),
            appBarTheme: const AppBarTheme(
              backgroundColor: Colors.white,
              elevation: 0,
              centerTitle: true,
              iconTheme: IconThemeData(color: Colors.black, size: 20),
              titleTextStyle: TextStyle(
                color: Colors.black, 
                fontWeight: FontWeight.w900, 
                fontSize: 13, 
                letterSpacing: 1.5,
              ),
            ),
            elevatedButtonTheme: _elevatedButtonTheme(isDark: false),
            inputDecorationTheme: _inputTheme(isDark: false),
          ),

          // 🌙 KOYU TEMA (Kalb OLED Black)
          darkTheme: ThemeData(
            useMaterial3: true,
            fontFamily: 'Outfit',
            scaffoldBackgroundColor: Colors.black,
            colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.black,
              primary: Colors.white,
              surface: const Color(0xFF121212),
              brightness: Brightness.dark,
            ),
            appBarTheme: const AppBarTheme(
              backgroundColor: Colors.black,
              elevation: 0,
              centerTitle: true,
              iconTheme: IconThemeData(color: Colors.white, size: 20),
              titleTextStyle: TextStyle(
                color: Colors.white, 
                fontWeight: FontWeight.w900, 
                fontSize: 13, 
                letterSpacing: 1.5,
              ),
            ),
            elevatedButtonTheme: _elevatedButtonTheme(isDark: true),
            inputDecorationTheme: _inputTheme(isDark: true),
          ),
          
          home: const SplashPage(), 
        );
      },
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