import 'package:flutter/material.dart';
import 'login_page.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final PageController _controller = PageController();
  int _currentPage = 0;

  final List<Map<String, String>> _data = [
    {"t": "HIZLI İŞ", "d": "Kampüs içindeki ilanlara anında ulaşın ve başvurunuzu yapın."},
    {"t": "GÜVENLİ ÖDEME", "d": "İş bittiği an ödemeniz KALB cüzdanınıza yansısın."},
    {"t": "NET İLETİŞİM", "d": "İşverenlerle doğrudan mesajlaşın, detayları netleştirin."},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white, // Saf beyaz
      body: Stack(
        children: [
          PageView.builder(
            controller: _controller,
            onPageChanged: (i) => setState(() => _currentPage = i),
            itemCount: _data.length,
            itemBuilder: (context, i) => _buildPage(_data[i]),
          ),
          Positioned(
            bottom: 60,
            left: 32,
            right: 32,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Sayfa İndikatörü - Minimalist Noktalar
                Row(
                  children: List.generate(_data.length, (i) => _buildDot(i)),
                ),
                // İleri / Başla Butonu - Tam Siyah
                ElevatedButton(
                  onPressed: () {
                    if (_currentPage == _data.length - 1) {
                      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginPage()));
                    } else {
                      _controller.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.ease);
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    shape: const CircleBorder(),
                    padding: const EdgeInsets.all(20),
                  ),
                  child: Icon(
                    _currentPage == _data.length - 1 ? Icons.check : Icons.arrow_forward,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPage(Map<String, String> item) {
    return Padding(
      padding: const EdgeInsets.all(40),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.blur_on, size: 80, color: Colors.black), // Minimalist sembol
          const SizedBox(height: 40),
          Text(item["t"]!, style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w900, letterSpacing: -1)),
          const SizedBox(height: 16),
          Text(item["d"]!, style: const TextStyle(fontSize: 16, color: Colors.grey, height: 1.5)),
        ],
      ),
    );
  }

  Widget _buildDot(int index) {
    return Container(
      margin: const EdgeInsets.only(right: 8),
      height: 4,
      width: _currentPage == index ? 24 : 8,
      decoration: BoxDecoration(
        color: _currentPage == index ? Colors.black : Colors.grey.shade300,
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }
}