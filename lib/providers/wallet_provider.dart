import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:async';
import '../models/wallet.dart';
import '../models/wallet_transaction.dart';

class WalletProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Wallet _wallet = Wallet.empty();
  StreamSubscription? _walletSubscription;

  Wallet get wallet => _wallet;
  List<WalletTransaction> get transactions => _wallet.transactions;
  double get balance => _wallet.balance;

  // 🔁 Cüzdanı canlı dinle
  void startWalletListener(String userId) {
    _walletSubscription?.cancel();

    _walletSubscription = _firestore
        .collection('wallets')
        .doc(userId)
        .snapshots()
        .listen((walletDoc) async {
      double currentBalance = 0.0;

      if (walletDoc.exists) {
        currentBalance =
            (walletDoc.data()?['balance'] as num?)?.toDouble() ?? 0.0;
      } else {
        _createInitialWallet(userId);
      }

      final txSnap = await _firestore
          .collection('wallets')
          .doc(userId)
          .collection('transactions')
          .orderBy('createdAt', descending: true)
          .limit(15)
          .get();

      final txList = txSnap.docs
          .map((doc) => WalletTransaction.fromMap(doc.data()))
          .toList();

      _wallet = Wallet(balance: currentBalance, transactions: txList);
      notifyListeners();
    });
  }

  // 🌱 İlk cüzdan oluşturma
  Future<void> _createInitialWallet(String userId) async {
    await _firestore.collection('wallets').doc(userId).set({
      'balance': 0.0,
      'lastUpdate': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  // 💳 Bakiye yükleme (PaymentPage için 'addMoney' alias eklendi)
  Future<void> addMoney({
    required String userId,
    required double amount,
    required String description,
  }) async {
    await addFunds(userId, amount, description: description);
  }

  // 💳 Ana bakiye yükleme metodu
  Future<void> addFunds(String userId, double amount, {String description = 'Bakiye Yükleme'}) async {
    final walletRef = _firestore.collection('wallets').doc(userId);
    WriteBatch batch = _firestore.batch();

    batch.set(walletRef, {
      'balance': FieldValue.increment(amount),
      'lastUpdate': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    final txRef = walletRef.collection('transactions').doc();
    batch.set(txRef, {
      'amount': amount,
      'type': 'top-up',
      'status': 'success',
      'description': description,
      'createdAt': FieldValue.serverTimestamp(),
    });

    await batch.commit();
    // Stream dinlediği için otomatik güncellenecektir.
  }

  // 💸 Para çekme işlemi (WithdrawPage için)
  Future<void> withdrawMoney({
    required String userId,
    required double amount,
    required String iban,
  }) async {
    if (balance < amount) throw Exception("Yetersiz bakiye");

    final walletRef = _firestore.collection('wallets').doc(userId);
    WriteBatch batch = _firestore.batch();

    batch.update(walletRef, {
      'balance': FieldValue.increment(-amount),
      'lastUpdate': FieldValue.serverTimestamp(),
    });

    final txRef = walletRef.collection('transactions').doc();
    batch.set(txRef, {
      'amount': amount,
      'type': 'withdraw',
      'status': 'pending', // Onay bekliyor
      'description': 'Para Çekme ($iban)',
      'createdAt': FieldValue.serverTimestamp(),
    });

    await batch.commit();
  }

  // 🧾 İlan ödeme işlemi
  Future<bool> payForJob({
    required String userId,
    required double amount,
    required String jobId,
  }) async {
    if (_wallet.balance < amount) {
      throw Exception("Yetersiz bakiye");
    }

    try {
      final walletRef = _firestore.collection('wallets').doc(userId);
      WriteBatch batch = _firestore.batch();

      batch.update(walletRef, {
        'balance': FieldValue.increment(-amount),
        'lastUpdate': FieldValue.serverTimestamp(),
      });

      final txRef = walletRef.collection('transactions').doc();
      batch.set(txRef, {
        'amount': amount,
        'type': 'payment',
        'status': 'success',
        'jobId': jobId,
        'description': 'İlan yayınlama ücreti',
        'createdAt': FieldValue.serverTimestamp(),
      });

      await batch.commit();
      return true;
    } catch (e) {
      debugPrint("❌ Ödeme hatası: $e");
      return false;
    }
  }

  @override
  void dispose() {
    _walletSubscription?.cancel();
    super.dispose();
  }
}