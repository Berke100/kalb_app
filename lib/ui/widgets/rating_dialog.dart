import 'package:flutter/material.dart';

class RatingDialog extends StatefulWidget {
  final String targetName;
  final Function(double rating, String comment) onSubmitted;

  const RatingDialog({
    super.key, 
    required this.targetName, 
    required this.onSubmitted
  });

  @override
  State<RatingDialog> createState() => _RatingDialogState();
}

class _RatingDialogState extends State<RatingDialog> {
  double _currentRating = 0;
  final _commentController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      backgroundColor: Colors.white,
      contentPadding: const EdgeInsets.all(24),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.stars_rounded, size: 48, color: Colors.black),
          const SizedBox(height: 16),
          Text(
            "${widget.targetName} NASILDI?",
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14, letterSpacing: 1),
          ),
          const SizedBox(height: 8),
          const Text(
            "Deneyimini puanlayarak topluluğa yardımcı ol.",
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey, fontSize: 11),
          ),
          const SizedBox(height: 24),
          // Yıldızlar
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(5, (index) {
              return IconButton(
                onPressed: () => setState(() => _currentRating = index + 1.0),
                icon: Icon(
                  index < _currentRating ? Icons.star_rounded : Icons.star_outline_rounded,
                  color: index < _currentRating ? Colors.amber : Colors.grey.shade300,
                  size: 36,
                ),
              );
            }),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _commentController,
            maxLines: 3,
            style: const TextStyle(fontSize: 13),
            decoration: InputDecoration(
              hintText: "Geri bildirimin (Opsiyonel)",
              hintStyle: TextStyle(color: Colors.grey.shade300),
              filled: true,
              fillColor: const Color(0xFFF9F9F9),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _currentRating == 0 ? null : () {
                widget.onSubmitted(_currentRating, _commentController.text);
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.black),
              child: const Text("GÖNDER"),
            ),
          ),
        ],
      ),
    );
  }
}