import 'package:cloud_firestore/cloud_firestore.dart';

class WalletTransaction {
  final String id;
  final double amount;
  final String type; // 'income' (gelir), 'expense' (gider) vb.
  final String status; // 'success', 'pending', 'failed'
  final String description;
  final DateTime createdAt;

  WalletTransaction({
    required this.id,
    required this.amount,
    required this.type,
    required this.status,
    required this.description,
    required this.createdAt,
  });

  // ✅ 1. Cüzdan içindeki List<Map> yapısından dönüşüm için (Hata giderici)
  factory WalletTransaction.fromMap(Map<String, dynamic> map) {
    return WalletTransaction(
      id: map['id'] ?? '', 
      amount: (map['amount'] ?? 0.0).toDouble(),
      type: map['type'] ?? '',
      status: map['status'] ?? '',
      description: map['description'] ?? '',
      createdAt: map['createdAt'] is Timestamp 
          ? (map['createdAt'] as Timestamp).toDate() 
          : (map['createdAt'] is String 
              ? DateTime.parse(map['createdAt']) 
              : DateTime.now()),
    );
  }

  // ✅ 2. Doğrudan dökümandan dönüşüm için
  factory WalletTransaction.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return WalletTransaction(
      id: doc.id,
      amount: (data['amount'] ?? 0.0).toDouble(),
      type: data['type'] ?? '',
      status: data['status'] ?? '',
      description: data['description'] ?? '',
      createdAt: data['createdAt'] is Timestamp 
          ? (data['createdAt'] as Timestamp).toDate() 
          : DateTime.now(),
    );
  }

  // ✅ 3. Firestore'a yazarken Map'e çevirmek için
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'amount': amount,
      'type': type,
      'status': status,
      'description': description,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  // ✅ 4. Navigator ile detay sayfasına veri gönderirken kolaylık sağlar
  Map<String, dynamic> toFirestore() {
    return toMap(); // Aynı yapıyı kullanabiliriz
  }
}