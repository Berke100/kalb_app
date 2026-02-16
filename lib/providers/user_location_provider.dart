import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

class UserLocationProvider extends ChangeNotifier {
  Position? _position;
  bool _isLoading = false;
  String? _error;

  Position? get position => _position;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // 🌍 Uygulama başlar başlamaz konumu tetiklemek için otomatik başlatma ekliyoruz
  UserLocationProvider() {
    fetchLocation();
  }

  Future<void> fetchLocation() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        throw 'Konum servisi kapalı. Lütfen ayarlardan açın.';
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          throw 'Konum izni reddedildi.';
        }
      }

      if (permission == LocationPermission.deniedForever) {
        throw 'Konum izni kalıcı olarak reddedildi, ayarlardan düzeltmeniz gerekiyor.';
      }

      // ⚡ HIZ OPTİMİZASYONU:
      // 'high' yerine 'medium' veya 'low' kullanarak mesafeyi saniyeler içinde hesaplatıyoruz
      _position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.medium, 
        timeLimit: const Duration(seconds: 8), // 8 saniye içinde yanıt gelmezse hata verme, devam et
      ).timeout(const Duration(seconds: 8), onTimeout: () {
        // Timeout olursa bilinen son konumu almaya çalış
        return Geolocator.getLastKnownPosition().then((pos) => pos ?? Position(
          longitude: 0, latitude: 0, timestamp: DateTime.now(), 
          accuracy: 0, altitude: 0, heading: 0, speed: 0, speedAccuracy: 0,
          altitudeAccuracy: 0, headingAccuracy: 0
        ));
      });

    } catch (e) {
      _error = e.toString();
      debugPrint("Konum hatası: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // 🔄 Konumu manuel yenilemek için
  Future<void> refreshLocation() async {
    await fetchLocation();
  }
}