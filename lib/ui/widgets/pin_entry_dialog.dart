import 'package:flutter/material.dart';

class PinEntryDialog extends StatefulWidget {
  final Function(String) onConfirm;
  const PinEntryDialog({super.key, required this.onConfirm});

  @override
  State<PinEntryDialog> createState() => _PinEntryDialogState();
}

class _PinEntryDialogState extends State<PinEntryDialog> {
  final TextEditingController _pinController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Text("İŞLEM PIN'İ", textAlign: TextAlign.center, 
        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: 2)),
      content: TextField(
        controller: _pinController,
        keyboardType: TextInputType.number,
        obscureText: true,
        maxLength: 4,
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, letterSpacing: 10),
        decoration: const InputDecoration(
          hintText: "••••",
          counterText: "",
          border: InputBorder.none,
        ),
      ),
      actions: [
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () {
              if (_pinController.text.length == 4) {
                widget.onConfirm(_pinController.text);
                Navigator.pop(context);
              }
            },
            child: const Text("ONAYLA"),
          ),
        ),
      ],
    );
  }
}