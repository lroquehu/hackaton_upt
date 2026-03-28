import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'controllers/product_controller.dart';
import 'controllers/theme_controller.dart';
import 'screens/commerce_main_screen.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ProductController()),
        ChangeNotifierProvider(create: (_) => ThemeController()),
      ],
      child: const CommerceApp(),
    ),
  );
}

class CommerceApp extends StatelessWidget {
  const CommerceApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeController = context.watch<ThemeController>();

    return MaterialApp(
      title: 'EcoShop MVC',
      debugShowCheckedModeBanner: false,
      theme: themeController.currentTheme,
      home: const CommerceMainScreen(),
    );
  }
}
