import 'package:flutter/material.dart';

class KalbSkeleton extends StatelessWidget {
  const KalbSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Row(
        children: [
          // Sol taraftaki logo/resim yeri
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Başlık yeri
                Container(width: 150, height: 12, color: Colors.grey.shade100),
                const SizedBox(height: 8),
                // Alt bilgi yeri
                Container(width: 80, height: 10, color: Colors.grey.shade50),
              ],
            ),
          ),
          // Ücret yeri
          Container(width: 40, height: 12, color: Colors.grey.shade100),
        ],
      ),
    );
  }
}