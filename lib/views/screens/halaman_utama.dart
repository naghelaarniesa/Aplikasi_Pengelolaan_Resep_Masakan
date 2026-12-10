import 'package:aplikasi_pengelolaan_resep_masakan/views/widgets/navigasi.dart';
import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned(
            left: 76,
            top: 60,
            child: Text("RESEP MAMA",
            style: TextStyle(
              fontSize:26,
              fontWeight: FontWeight.bold,
              fontStyle: FontStyle.normal,
              color: const Color.fromARGB(255, 60, 40, 33),
              letterSpacing:1.0,
              fontFamily: 'Pacifico',
            ),)
          ),
          Positioned(
            left: 6,
            top: 30,
            child: Text("RESEP MAMA",
            style: TextStyle(
              fontSize:44,
              fontWeight: FontWeight.bold,
              fontStyle: FontStyle.normal,
              color: const Color.fromARGB(50, 60, 40, 33),
              letterSpacing:1.0,
              fontFamily: 'Pacifico',
            ),)
          ),
          Positioned(
            left: 20,
            top: 610,
            bottom: 30,
            child: SafeArea(
              child: FloatingNavBar(
                currentIndex: 0,
                onTap: (index) {
                },
              ),
            )
          )
        ],
      ),   
      backgroundColor: const Color.fromARGB(255, 255, 208, 137),
    );
  }
}
