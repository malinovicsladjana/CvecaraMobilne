import 'package:flutter/material.dart';
import 'package:cvecara/consts/theme_data.dart';
import 'package:cvecara/screens/home_screen.dart';
import 'package:cvecara/data/auth_data.dart';
import 'package:provider/provider.dart';

void main() {
  runApp(
    ChangeNotifierProvider(create: (_) => AuthData(), child: const MyApp()),
  );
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
