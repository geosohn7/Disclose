import 'package:flutter/material.dart';
import 'screens/book_screen.dart';

void main() {
  runApp(const DiscloseApp());
}

class DiscloseApp extends StatelessWidget {
  const DiscloseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Disclose',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.brown),
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      home: const BookScreen(),
    );
  }
}
