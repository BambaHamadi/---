import 'package:flutter/material.dart';
import 'bank_api.dart';
import 'screens/login_screen.dart';

void main() => runApp(const RafiqiApp(api: MockBankApi()));

class RafiqiApp extends StatelessWidget {
  final BankApi api;
  const RafiqiApp({super.key, required this.api});

  static const green = Color(0xFF075B50);
  static const gold = Color(0xFFD9A441);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'رفيقي',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF5F7F6),
        colorScheme: ColorScheme.fromSeed(seedColor: green, primary: green, secondary: gold),
        fontFamily: 'Arial',
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFF5F7F6), foregroundColor: Color(0xFF153B35),
          elevation: 0, centerTitle: true,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true, fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 17),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Color(0xFFE5EBE8))),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Color(0xFFE5EBE8))),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: green, width: 1.5)),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(54), backgroundColor: green,
            foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ),
      ),
      builder: (context, child) => Directionality(textDirection: TextDirection.rtl, child: child!),
      home: LoginScreen(api: api),
    );
  }
}
