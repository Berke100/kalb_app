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
  
  // 📄 Belge Doğrulama (KYC)
  final bool isDocUploaded;
  final String? docUrl;
  final bool isVerified;

  // ⭐ Puanlama Sistemi
  final double totalStars;
  final int reviewCount;

  // 🔒 Güvenlik (Yeni eklendi)
  final String? transactionPin; 
  
  // 🕒 Takip & Loglama
  final DateTime? createdAt;

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.photoUrl,
    this.university,
    this.department,
    this.wallet = 0.0,
    this.isDocUploaded = false,
    this.docUrl,
    this.isVerified = false,
    this.totalStars = 0.0,
    this.reviewCount = 0,
    this.transactionPin,
    this.createdAt,
  });

  // --- Getters ---
  String get fullName => name;
  String get uid => id;
  double get averageRating => reviewCount == 0 ? 0.0 : totalStars / reviewCount;

  // --- Factory: Firestore'dan gelen veriyi modele dönüştürür ---
  factory User.fromFirestore(DocumentSnapshot doc) {
    final Map<String, dynamic> data = doc.data() as Map<String, dynamic>? ?? {};

    return User(
      id: doc.id,
      name: data['fullName'] ?? data['name'] ?? 'İsimsiz Kullanıcı',
      email: data['email'] ?? '',
      role: data['role'] ?? 'student',
      photoUrl: data['photoUrl'],
      university: data['university'],
      department: data['department'],
      wallet: (data['wallet'] as num?)?.toDouble() ?? 0.0,
      isDocUploaded: data['isDocUploaded'] ?? false,
      docUrl: data['docUrl'],
      isVerified: data['isVerified'] ?? false,
      totalStars: (data['totalStars'] as num?)?.toDouble() ?? 0.0,
      reviewCount: (data['reviewCount'] as num?)?.toInt() ?? 0,
      transactionPin: data['transactionPin'], // Firestore'dan PIN'i alıyoruz
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  // --- Map: Modeli Firestore'a yazılacak formata getirir ---
  Map<String, dynamic> toMap() {
    return {
      'fullName': name,
      'email': email,
      'role': role,
      'photoUrl': photoUrl,
      'university': university,
      'department': department,
      'wallet': wallet,
      'isDocUploaded': isDocUploaded, 
      'docUrl': docUrl,               
      'isVerified': isVerified,
      'totalStars': totalStars,
      'reviewCount': reviewCount,
      'transactionPin': transactionPin, // Firestore'a PIN'i yazıyoruz
      'createdAt': createdAt != null ? Timestamp.fromDate(createdAt!) : FieldValue.serverTimestamp(),
    };
  }
}