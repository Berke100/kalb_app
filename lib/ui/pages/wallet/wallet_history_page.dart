import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../../../providers/wallet_provider.dart';
import '../../../models/wallet_transaction.dart';

class WalletHistoryPage extends StatelessWidget {
  const WalletHistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          'İŞLEM GEÇMİŞİ',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.w900, fontSize: 14, letterSpacing: 1.2),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
        centerTitle: true,
      ),
      body: Consumer<WalletProvider>(
        builder: (context, walletProvider, _) {
          final List<WalletTransaction> transactions = walletProvider.transactions;

          if (transactions.isEmpty) {
            return const Center(
              child: Text(
                'Henüz bir işlem bulunmuyor.',
                style: TextStyle(color: Colors.grey, fontSize: 13),
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(24),
            itemCount: transactions.length,
            separatorBuilder: (_, __) => Divider(color: Colors.grey.shade100, height: 32),
            itemBuilder: (context, index) {
              final tx = transactions[index];
              // 🔥 Tutarın rengini işleme göre belirleyelim
              final bool isTopUp = tx.type == 'top-up';

              return Row(
                children: [
                  // İkon Alanı
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: isTopUp ? Colors.black : Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      isTopUp ? Icons.add_rounded : Icons.remove_rounded,
                      color: isTopUp ? Colors.white : Colors.black,
                    ),
                  ),
                  const SizedBox(width: 16),
                  
                  // İşlem Detayı
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          // ✅ HATA ÇÖZÜMÜ: title yerine description kullanıyoruz
                          tx.description.toUpperCase(),
                          style: const TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 12,
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          DateFormat('dd.MM.yyyy  •  HH:mm').format(tx.createdAt),
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey.shade500,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  // Tutar
                  Text(
                    '${isTopUp ? "+" : "-"} ₺${tx.amount.toStringAsFixed(2)}',
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 14,
                      color: isTopUp ? Colors.green.shade700 : Colors.black,
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}