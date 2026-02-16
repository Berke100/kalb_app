import 'package:geolocator/geolocator.dart';
import 'package:flutter/foundation.dart';

class LocationService {
  static Future<Position?> getCurrentPosition() async {
    try {
      // 1. Konum servisi açık mı kontrol et
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        debugPrint("Konum servisleri kapalı.");
        return null;
      }

      // 2. İzinleri kontrol et
      LocationPermission permission = await Geolocator.checkPermission();
      
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          debugPrint("Konum izni reddedildi.");
          return null;
        }
      }

      // 3. Kalıcı olarak reddedilmişse zorlama
      if (permission == LocationPermission.deniedForever) {
        debugPrint("Konum izni kalıcı olarak reddedildi.");
        return null;
      }

      // 4. Konumu al (Web'de yüksek doğruluk bazen zaman aşımına uğrar, süreyi sınırlıyoruz)
      return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 5), // 5 saniye içinde cevap gelmezse hata fırlatır
      );
      
    } catch (e) {
      debugPrint("Konum alınırken bir hata oluştu: $e");
      return null; // Hata durumunda null dönerek Future'ı tamamla
    }
  }
}