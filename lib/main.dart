import 'package:flutter/material.dart';
import 'package:bridgehear/theme.dart';
import 'package:bridgehear/screens/home_screen.dart';

void main() {
  runApp(const BridgeHearApp());
}

class BridgeHearApp extends StatelessWidget {
  const BridgeHearApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BridgeHear - Breaking Communication Barriers',
      debugShowCheckedModeBanner: false,
      theme: lightTheme,
      darkTheme: darkTheme,
      themeMode: ThemeMode.system,
      home: const HomeScreen(),
    );
  }
}
