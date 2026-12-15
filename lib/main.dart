import 'package:flutter/material.dart';

import 'views/screens/halaman_utama.dart';

void main() {
  runApp(const AplikasiResepMama());
}

class AplikasiResepMama extends StatelessWidget {
  const AplikasiResepMama({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Resep Mama',
      debugShowCheckedModeBanner: false,
      home: const HomeScreen(),
    );
  }
}