import 'package:flutter/material.dart';
import '../../viewmodel/pdf_provider.dart';
import '../../views/home/home_screen.dart';
import 'package:provider/provider.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => PdfProvider(),
      child: const MyApp(),
    ),
  );
  // runApp(const MyApp());
}

/// Entry widget for the application.
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: const HomeScreen(),
    );
  }
}
