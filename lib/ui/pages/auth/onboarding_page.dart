import 'package:flutter/material.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  int currentIndex = 0;

  final List<Map<String, String>> onboardingData = [
    {
      "title": "KAMPÜSTE İŞİNİ BUL",
      "desc": "Ders aralarında veya hafta sonlarında sana en uygun part-time işlere anında başvur.",
      "icon": "🏫"
    },
    {
      "title": "GÜVENLİ ÖDEME SİSTEMİ",
      "desc": "İşin bittiğinde ödemen anında cüzdanına yansısın. Paran her zaman Kalb güvencesinde.",
      "icon": "🛡️"
    },
    {
      "title": "KARİYERİNE BAŞLA",
      "desc": "İşverenlerden aldığın puanlarla profilini güçlendir, gelecekteki kariyerin için referans biriktir.",
      "icon": "🚀"
    }
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          Expanded(
            flex: 3,
            child: PageView.builder(
              onPageChanged: (value) => setState(() => currentIndex = value),
              itemCount: onboardingData.length,
              itemBuilder: (context, index) => _buildPageContent(index),
            ),
          ),
          Expanded(
            flex: 1,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Column(
                children: [
                  _buildDotsIndicator(),
                  const Spacer(),
                  _buildActionButton(context),
                  const SizedBox(height: 48),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPageContent(int index) {
    return Padding(
      padding: const EdgeInsets.all(40),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(onboardingData[index]["icon"]!, style: const TextStyle(fontSize: 80)),
          const SizedBox(height: 40),
          Text(
            onboardingData[index]["title"]!,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, letterSpacing: -1),
          ),
          const SizedBox(height: 16),
          Text(
            onboardingData[index]["desc"]!,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.grey, fontSize: 14, height: 1.5),
          ),
        ],
      ),
    );
  }

  Widget _buildDotsIndicator() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        onboardingData.length,
        (index) => Container(
          height: 6,
          width: currentIndex == index ? 24 : 6,
          margin: const EdgeInsets.only(right: 5),
          decoration: BoxDecoration(
            color: currentIndex == index ? Colors.black : Colors.grey.shade300,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
      ),
    );
  }

  Widget _buildActionButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: () {
          // Giriş sayfasına yönlendir
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.black,
          padding: const EdgeInsets.symmetric(vertical: 20),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          elevation: 0,
        ),
        child: Text(
          currentIndex == onboardingData.length - 1 ? "HAYDİ BAŞLAYALIM" : "SONRAKİ",
          style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 12, letterSpacing: 1, color: Colors.white),
        ),
      ),
    );
  }
}