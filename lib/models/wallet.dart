import 'package:cloud_firestore/cloud_firestore.dart';
import 'wallet_transaction.dart';

class Wallet {
  final double balance;
  final List<WalletTransaction> transactions;

  const Wallet({
    required this.balance,
    required this.transactions,
  });

  /// 🔹 Başlangıç durumu
  factory Wallet.empty() => const Wallet(balance: 0, transactions: []);

  /// 📡 Firestore'dan cüzdan verisini çeker
  factory Wallet.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    
    var transactionList = <WalletTransaction>[];
    if (data['transactions'] != null) {
      // ✅ WalletTransaction.fromMap artık tanımlı olduğu için hata vermez
      transactionList = (data['transactions'] as List)
          .map((t) => WalletTransaction.fromMap(Map<String, dynamic>.from(t)))
          .toList();
    }

    return Wallet(
      balance: (data['balance'] ?? 0.0).toDouble(),
      transactions: transactionList,
    );
  }

  /// 📤 Veriyi kaydetmek için
  Map<String, dynamic> toMap() {
    return {
      'balance': balance,
      'transactions': transactions.map((t) => t.toMap()).toList(),
      'lastUpdate': FieldValue.serverTimestamp(),
    };
  }

  Wallet copyWith({
    double? balance,
    List<WalletTransaction>? transactions,
  }) {
    return Wallet(
      balance: balance ?? this.balance,
      transactions: transactions ?? this.transactions,
    );
  }
}