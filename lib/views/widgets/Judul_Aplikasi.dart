import 'package:flutter/material.dart';

class JudulAplikasi extends StatelessWidget {
  const JudulAplikasi({super.key, this.teks = 'RESEP MAMA'});

  final String teks;

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Text(
          teks,
          style: const TextStyle(
            fontSize: 44,
            color: Color.fromARGB(50, 60, 40, 33),
            letterSpacing: 1.0,
            fontFamily: 'Pacifico',
          ),
        ),
        Text(
          teks,
          style: const TextStyle(
            fontSize: 26,
            color: Color.fromARGB(255, 60, 40, 33),
            letterSpacing: 1.0,
            fontFamily: 'Pacifico',
          ),
        ),
      ],
    );
  }
}