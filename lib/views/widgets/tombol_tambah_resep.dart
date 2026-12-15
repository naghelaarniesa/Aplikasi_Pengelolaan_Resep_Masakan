import 'package:flutter/material.dart';

class TombolTambahResep extends StatelessWidget {
  const TombolTambahResep({
    super.key,
    required this.teks,
    required this.onPressed,
    this.sedangMemuat = false,
  });

  final String teks;
  final VoidCallback? onPressed;
  final bool sedangMemuat;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: SizedBox(
        width: double.infinity,
        height: 46,
        child: ElevatedButton(
          onPressed: sedangMemuat ? null : onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFA7D963),
            foregroundColor: const Color.fromARGB(255, 60, 40, 33),
            elevation: 0,
            shape: const StadiumBorder(),
          ),
          child: sedangMemuat
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(
                  teks,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
        ),
      ),
    );
  }
}