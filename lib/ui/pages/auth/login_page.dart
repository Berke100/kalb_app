import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/auth_provider.dart';
import '../common/splash_page.dart';
import 'register_page.dart';
import '../../widgets/kalb_dialog.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    FocusScope.of(context).unfocus();
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      _showError("DİKKAT", "Lütfen tüm alanları doldurun.");
      return;
    }

    setState(() => _isLoading = true);

    try {
      final success = await context.read<AuthProvider>().login(
        email: email,
        password: password,
      ).timeout(const Duration(seconds: 15));

      if (success && mounted) {
        Navigator.pushReplacement(
          context, 
          MaterialPageRoute(builder: (_) => const SplashPage())
        );
      } else if (mounted) {
        final errorMsg = context.read<AuthProvider>().error ?? "E-posta veya şifre hatalı.";
        _showError("GİRİŞ HATASI", errorMsg);
      }
    } catch (e) {
      _showError("BAĞLANTI HATASI", "Sunucuya bağlanılamadı. Lütfen internetinizi kontrol edin.");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showError(String title, String message) {
    KalbDialog.show(
      context: context,
      title: title,
      message: message,
    );
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Center(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // LoginPage.dart build metodu içinde
// LoginPage.dart içindeki build metodu
Image.asset(
  'assets/images/kalb.png', 
  width: 140, // 📏 Devasa boyuttan ideal boyuta düşürüldü
  // color: Colors.black, <-- BU SATIRI SİLDİK (Siyah kareyi yok eder)
  fit: BoxFit.contain,
  filterQuality: FilterQuality.high,
  errorBuilder: (context, error, stackTrace) => 
      const Icon(Icons.favorite, color: Colors.black, size: 50),
),
                  
                  const SizedBox(height: 60),
                  
                  _buildLabel("E-POSTA ADRESİ"),
                  _buildTextField(_emailController, "isim@universite.edu.tr", false, TextInputType.emailAddress),
                  
                  const SizedBox(height: 24),
                  
                  _buildLabel("ŞİFRE"),
                  _buildTextField(_passwordController, "••••••••", true, TextInputType.visiblePassword),
                  
                  const SizedBox(height: 48),
                  
                  // 🚀 Giriş Butonu
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _handleLogin,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black,
                        foregroundColor: Colors.white,
                        disabledBackgroundColor: Colors.grey.shade200,
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: _isLoading 
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                          )
                        : const Text(
                            "GİRİŞ YAP", 
                            style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 2, fontSize: 13),
                          ),
                    ),
                  ),
                  
                  const SizedBox(height: 32),
                  
                  TextButton(
                    onPressed: () => Navigator.push(
                      context, 
                      MaterialPageRoute(builder: (_) => const RegisterPage())
                    ),
                    style: TextButton.styleFrom(foregroundColor: Colors.black),
                    child: RichText(
                      text: const TextSpan(
                        text: "Hesabınız yok mu? ",
                        style: TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.w500),
                        children: [
                          TextSpan(
                            text: "Hemen Kayıt Ol",
                            style: TextStyle(color: Colors.black, fontWeight: FontWeight.w900, decoration: TextDecoration.underline),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(bottom: 10, left: 4),
      child: Text(
        text,
        style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w900, color: Colors.grey, letterSpacing: 1.5),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String hint, bool isObscure, TextInputType type) {
    return TextField(
      controller: controller,
      obscureText: isObscure,
      keyboardType: type,
      cursorColor: Colors.black,
      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: Colors.grey.shade300, fontSize: 13, fontWeight: FontWeight.w400),
        filled: true,
        fillColor: const Color(0xFFF9F9F9),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade100),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.black, width: 1.5),
        ),
      ),
    );
  }
}