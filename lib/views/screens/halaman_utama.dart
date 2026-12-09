import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned(
            left: 80,
            top: 50,
            child: Text("RESEP MAMA",
            style: TextStyle(
              fontSize:30,
              fontWeight: FontWeight.bold,
              fontStyle: FontStyle.normal,
              color: const Color.fromARGB(255, 60, 40, 33),
              letterSpacing:1.0,
              fontFamily: 'Roboto',
            ),)
          ),
        ],
      ),
      backgroundColor: Colors.orange[100],
    );
  }
}
