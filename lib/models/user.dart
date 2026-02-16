import 'package:cloud_firestore/cloud_firestore.dart';

class User {
  final String id;
  final String name;
  final String email;
  final String role;
  final String? photoUrl;
  final String? university;
  final String? department;
  final double wallet;
  
  // 🔥 Yeni eklenen alanlar (Rating & Verification)
  final bool isVerified;    // Kağan onayladığında true olacak
  final double totalStars;  // Toplam alınan yıldız miktarı
  final int reviewCount;    // Kaç kişi puan verdi?

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.photoUrl,
    this.university,
    this.department,
    this.wallet = 0.0,
    this.isVerified = false,
    this.totalStars = 0.0,
    this.reviewCount = 0,
  });

  // ✅ Getter'lar: Kodun diğer kısımlarıyla tam uyum sağlar
  String get fullName => name;
  String get uid => id;
  
  // ✅ Ortalama puanı hesaplayan sihirli dokunuş
  double get averageRating => reviewCount == 0 ? 0.0 : totalStars / reviewCount;

  factory User.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return User(
      id: doc.id,
      name: data['fullName'] ?? data['name'] ?? 'İsimsiz Kullanıcı',
      email: data['email'] ?? '',
      role: data['role'] ?? 'student',
      photoUrl: data['photoUrl'],
      university: data['university'],
      department: data['department'],
      wallet: (data['wallet'] as num?)?.toDouble() ?? 0.0,
      // Yeni alanlar yükleniyor
      isVerified: data['isVerified'] ?? false,
      totalStars: (data['totalStars'] as num?)?.toDouble() ?? 0.0,
      reviewCount: data['reviewCount'] ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'fullName': name,
      'email': email,
      'role': role,
      'photoUrl': photoUrl,
      'university': university,
      'department': department,
      'wallet': wallet,
      'isVerified': isVerified,
      'totalStars': totalStars,
      'reviewCount': reviewCount,
    };
  }
}