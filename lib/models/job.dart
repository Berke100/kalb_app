import 'package:cloud_firestore/cloud_firestore.dart';

class Job {
  final String id;
  final String title;
  final String description;
  final String type; // Saatlik, Günlük vb.
  final String category; // 🔥 HATA ÇÖZÜMÜ: Filtreleme için eklendi
  final String status; // active, passive, completed
  final String wage;
  final double latitude;
  final double longitude;
  final String employerId;
  final String employerName;
  final DateTime createdAt;
  final double? distanceKm; // Hesaplamalı alan (UI'da km göstermek için)

  Job({
    required this.id,
    required this.title,
    required this.description,
    required this.type,
    required this.category, // 🔥 EKLEDİK
    required this.status,
    required this.wage,
    required this.latitude,
    required this.longitude,
    required this.employerId,
    required this.employerName,
    required this.createdAt,
    this.distanceKm,
  });

  // 📄 Firestore'dan veri okuma (Factory Constructor)
  factory Job.fromFirestore(DocumentSnapshot doc) {
    // Verinin Map olup olmadığını kontrol ederek güvenli cast yapıyoruz
    final Map<String, dynamic> d = doc.data() as Map<String, dynamic>? ?? {};
    
    return Job(
      id: doc.id,
      title: d['title'] ?? '',
      description: d['description'] ?? '',
      type: d['type'] ?? 'Saatlik',
      category: d['category'] ?? 'Genel', // 🔥 UI Filtrelemesi buraya bakıyor
      status: d['status'] ?? 'active',
      wage: d['wage'] ?? '0',
      // num tipinden double'a güvenli çeviri (int veya double gelebilir)
      latitude: (d['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (d['longitude'] as num?)?.toDouble() ?? 0.0,
      employerId: d['employerId'] ?? '',
      employerName: d['employerName'] ?? 'Onaylı İşveren',
      // Firestore Timestamp tipini DateTime'a çeviriyoruz
      createdAt: (d['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  // 📝 Firestore'a veri yazma (Yeni ilan eklerken kullanılır)
  Map<String, dynamic> toFirestore() => {
        'title': title,
        'description': description,
        'type': type,
        'category': category, // 🔥 EKLEDİK
        'status': status,
        'wage': wage,
        'latitude': latitude,
        'longitude': longitude,
        'employerId': employerId,
        'employerName': employerName,
        'createdAt': Timestamp.fromDate(createdAt),
      };

  // 🔄 Nesneyi kopyalama (Mesafe hesaplandığında mevcut ilanı güncellemek için)
  Job copyWith({
    String? id,
    String? title,
    String? description,
    String? type,
    String? category, // 🔥 EKLEDİK
    String? status,
    String? wage,
    double? latitude,
    double? longitude,
    String? employerId,
    String? employerName,
    DateTime? createdAt,
    double? distanceKm,
  }) {
    return Job(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      type: type ?? this.type,
      category: category ?? this.category, // 🔥 EKLEDİK
      status: status ?? this.status,
      wage: wage ?? this.wage,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      employerId: employerId ?? this.employerId,
      employerName: employerName ?? this.employerName,
      createdAt: createdAt ?? this.createdAt,
      distanceKm: distanceKm ?? this.distanceKm,
    );
  }
}