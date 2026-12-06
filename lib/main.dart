import 'package:flutter/material.dart';
import 'package:cvecara/consts/theme_data.dart';
import 'package:cvecara/screens/home_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Bloom Florist & Gift Shop',
      debugShowCheckedModeBanner: false,
      theme: Style.themeData(),
      home: const HomeScreen(),
    );
  }
}
