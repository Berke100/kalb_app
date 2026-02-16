import 'package:flutter/material.dart';

class KalbFilterBar extends StatelessWidget {
  final Function(String) onFilterSelected;
  const KalbFilterBar({super.key, required this.onFilterSelected});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        children: [
          _buildFilterChip("En Yakın", true),
          const SizedBox(width: 10),
          _buildFilterChip("Yüksek Ücret", false),
          const SizedBox(width: 10),
          _buildFilterChip("Yeni İlanlar", false),
          const SizedBox(width: 10),
          _buildFilterChip("Günlük", false),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, bool isSelected) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: isSelected ? Colors.black : Colors.white, // KALB Siyah/Beyaz kontrastı
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isSelected ? Colors.black : Colors.grey.shade200),
      ),
      child: Center(
        child: Text(
          label.toUpperCase(),
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.black,
            fontSize: 10,
            fontWeight: FontWeight.w900,
            letterSpacing: 0.5,
          ),
        ),
      ),
    );
  }
}