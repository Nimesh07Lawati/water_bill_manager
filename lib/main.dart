import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:water_bill_manager/core/application_shell/app_shell.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        textTheme:
            GoogleFonts.poppinsTextTheme(), // 👈 this applies Poppins everywhere
      ),
      home: const MainShell(),
    );
  }
}
