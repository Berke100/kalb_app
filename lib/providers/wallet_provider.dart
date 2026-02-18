import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:async';
import '../models/wallet.dart';
import '../models/wallet_transaction.dart';

class WalletProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Wallet _wallet = Wallet.empty();
  StreamSubscription? _walletSubscription;
  bool _isLoading = false;

  // Getters
  Wallet get wallet => _wallet;
  List<WalletTransaction> get transactions => _wallet.transactions;
  double get balance => _wallet.balance;
  bool get isLoading => _isLoading;

  // 🔁 Cüzdanı ve İşlemleri Canlı Dinle
  void startWalletListener(String userId) {
    _walletSubscription?.cancel();

    _walletSubscription = _firestore
        .collection('wallets')
        .doc(userId)
        .snapshots()
        .listen((walletDoc) async {
      double currentBalance = 0.0;

      if (walletDoc.exists) {
        currentBalance = (walletDoc.data()?['balance'] as num?)?.toDouble() ?? 0.0;
      } else {
        await _createInitialWallet(userId);
      }

      // Alt koleksiyon olan transactions'ı çekiyoruz
      final txSnap = await _firestore
          .collection('wallets')
          .doc(userId)
          .collection('transactions')
          .orderBy('createdAt', descending: true)
          .limit(20)
          .get();

      final txList = txSnap.docs
          .map((doc) => WalletTransaction.fromMap(doc.data()))
          .toList();

      _wallet = Wallet(balance: currentBalance, transactions: txList);
      notifyListeners();
    });
  }

  // 🌱 İlk Cüzdan Oluşturma
  Future<void> _createInitialWallet(String userId) async {
    await _firestore.collection('wallets').doc(userId).set({
      'balance': 0.0,
      'lastUpdate': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  // 💳 🌟 PROFESYONEL ÖDEME SİMÜLASYONU (Yeni)
  // Gerçek kart verisi tutmadan profesyonel akışı simüle eder
  Future<bool> processPayment({
    required String userId,
    required double amount,
    required String cardHolder,
    required String lastFourDigits,
  }) async {
    try {
      _isLoading = true;
      notifyListeners();

      final walletRef = _firestore.collection('wallets').doc(userId);
      
      await _firestore.runTransaction((transaction) async {
        DocumentSnapshot walletSnap = await transaction.get(walletRef);
        double currentBalance = (walletSnap.data() as Map<String, dynamic>?)?['balance'] ?? 0.0;

        // 1. Bakiyeyi Güncelle
        transaction.update(walletRef, {
          'balance': currentBalance + amount,
          'lastUpdate': FieldValue.serverTimestamp(),
        });

        // 2. İşlem Kaydı Oluştur
        final txRef = walletRef.collection('transactions').doc();
        transaction.set(txRef, {
          'amount': amount,
          'type': 'top-up',
          'status': 'success',
          'description': 'Kredi Kartı ile Yükleme',
          'cardInfo': '**** **** **** $lastFourDigits',
          'cardHolder': cardHolder,
          'createdAt': FieldValue.serverTimestamp(),
        });
      });

      return true;
    } catch (e) {
      debugPrint("❌ Ödeme hatası: $e");
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // 🔄 KULLANICILAR ARASI TRANSFER
  Future<void> transferMoney({
    required String toUid,
    required double amount,
    String description = "Transfer",
  }) async {
    final fromUid = _auth.currentUser!.uid;

    await _firestore.runTransaction((transaction) async {
      final fromRef = _firestore.collection("wallets").doc(fromUid);
      final toRef = _firestore.collection("wallets").doc(toUid);

      final fromSnap = await transaction.get(fromRef);
      final toSnap = await transaction.get(toRef);

      if (!fromSnap.exists || !toSnap.exists) throw Exception("Cüzdan bulunamadı.");

      final fromBalance = (fromSnap.data()?["balance"] as num).toDouble();
      if (fromBalance < amount) throw Exception("Yetersiz bakiye.");

      // Bakiyeleri güncelle
      transaction.update(fromRef, {"balance": FieldValue.increment(-amount)});
      transaction.update(toRef, {"balance": FieldValue.increment(amount)});

      // Gönderen için log
      transaction.set(fromRef.collection('transactions').doc(), {
        'amount': amount,
        'type': 'transfer_sent',
        'status': 'success',
        'toUid': toUid,
        'description': '$description (Gönderildi)',
        'createdAt': FieldValue.serverTimestamp(),
      });

      // Alan için log
      transaction.set(toRef.collection('transactions').doc(), {
        'amount': amount,
        'type': 'transfer_received',
        'status': 'success',
        'fromUid': fromUid,
        'description': '$description (Alındı)',
        'createdAt': FieldValue.serverTimestamp(),
      });
    });
  }

  // 🧾 İLAN YAYINLAMA ÖDEMESİ
  Future<bool> payForJob({
    required String userId,
    required double amount,
    required String jobId,
  }) async {
    try {
      final walletRef = _firestore.collection('wallets').doc(userId);
      
      await _firestore.runTransaction((transaction) async {
        DocumentSnapshot snap = await transaction.get(walletRef);
        double currentBalance = (snap.data() as Map<String, dynamic>?)?['balance'] ?? 0.0;

        if (currentBalance < amount) throw Exception("Yetersiz bakiye");

        transaction.update(walletRef, {
          'balance': currentBalance - amount,
          'lastUpdate': FieldValue.serverTimestamp(),
        });

        final txRef = walletRef.collection('transactions').doc();
        transaction.set(txRef, {
          'amount': amount,
          'type': 'payment',
          'status': 'success',
          'jobId': jobId,
          'description': 'İlan yayınlama ücreti',
          'createdAt': FieldValue.serverTimestamp(),
        });
      });
      return true;
    } catch (e) {
      debugPrint("❌ İlan ödeme hatası: $e");
      return false;
    }
  }

  // 💸 PARA ÇEKME (BANKA)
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
      'status': 'pending', // Admin onayı bekliyor
      'description': 'Para Çekme Talebi ($iban)',
      'createdAt': FieldValue.serverTimestamp(),
    });

    await batch.commit();
  }

  @override
  void dispose() {
    _walletSubscription?.cancel();
    super.dispose();
  }
}