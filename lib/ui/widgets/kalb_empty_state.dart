import 'package:flutter/material.dart';

class KalbEmptyState extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;

  const KalbEmptyState({
    super.key, 
    required this.title, 
    required this.subtitle, 
    this.icon = Icons.inbox_outlined
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // 🎨 İkonu daha yumuşak ve büyük yaptık
            Icon(icon, size: 80, color: Colors.grey.shade100), 
            const SizedBox(height: 24),
            Text(
              title.toUpperCase(),
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900, letterSpacing: 1.2),
            ),
            const SizedBox(height: 12),
            Text(
              subtitle,
              style: TextStyle(color: Colors.grey.shade500, fontSize: 13, height: 1.5),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}