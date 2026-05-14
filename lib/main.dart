
import 'package:calc_app/calculatot_screen.dart';
import 'package:flutter/material.dart';
void main() {
  runApp(const calcApp());
}
class calcApp extends StatelessWidget {
  const calcApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
  home: Scaffold(
    
    appBar: AppBar(
      backgroundColor: const Color(0xFF093C5D),
      title: Center
      (child:
      Text
      ("Calculator" ,
      style: TextStyle
      
      (color: Colors.white ,
      fontSize: 30),
      ),
      ),
    ),
    body: const Homescreen(),
  ),
);
  }
}
