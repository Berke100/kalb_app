import 'package:flutter/material.dart';

class PinSecuritySheet {
  static Future<bool?> show(BuildContext context) {
    String pin = "";
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      builder: (context) => Padding(
        padding: EdgeInsets.fromLTRB(24, 32, 24, MediaQuery.of(context).viewInsets.bottom + 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(color: Colors.grey.shade200, borderRadius: BorderRadius.circular(2)),
            ),
            const SizedBox(height: 24),
            const Icon(Icons.lock_outline_rounded, size: 32),
            const SizedBox(height: 16),
            const Text(
              "GÜVENLİK DOĞRULAMASI", 
              style: TextStyle(fontWeight: FontWeight.w900, fontSize: 13, letterSpacing: 1.2)
            ),
            const SizedBox(height: 8),
            const Text(
              "İşlemi onaylamak için 4 haneli PIN kodunuzu girin.", 
              style: TextStyle(color: Colors.grey, fontSize: 13), 
              textAlign: TextAlign.center
            ),
            const SizedBox(height: 32),
            // Şık bir PIN Giriş Alanı
            TextField(
              autofocus: true,
              obscureText: true,
              keyboardType: TextInputType.number,
              maxLength: 4,
              textAlign: TextAlign.center,
              cursorColor: Colors.black,
              style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w900, letterSpacing: 25),
              decoration: const InputDecoration(
                counterText: "", 
                border: InputBorder.none,
                hintText: "••••",
                hintStyle: TextStyle(color: Color(0xFFEEEEEE), letterSpacing: 25),
              ),
              onChanged: (val) {
                if (val.length == 4) {
                  // ✅ DEMO PIN: 1234 (Kağan bunu sonra Firebase'den kontrol edecek)
                  Navigator.pop(context, val == "1234");
                }
              },
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}