import 'package:flutter/material.dart';
import 'package:cvecara/consts/theme_data.dart';
import 'package:cvecara/screens/home_screen.dart';
import 'package:cvecara/data/auth_data.dart';
import 'package:cvecara/data/cart_data.dart';
import 'package:cvecara/data/shop_data.dart';
import 'package:provider/provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await CartData.load();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthData()),
        ChangeNotifierProvider(create: (_) => ShopData()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final isDarkMode = context.watch<AuthData>().isDarkMode;
    return MaterialApp(
      title: 'Bloom Florist & Gift Shop',
      debugShowCheckedModeBanner: false,
      theme: Style.themeData(),
      darkTheme: Style.themeData(brightness: Brightness.dark),
      themeMode: isDarkMode ? ThemeMode.dark : ThemeMode.light,
      home: const HomeScreen(),
    );
  }
}
