import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

import 'sort_screen.dart';
import 'filter_screen.dart'; // ✅ Filter Screen Import

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Sort & Filter UI',
      theme: ThemeData(
        primarySwatch: Colors.green,
        scaffoldBackgroundColor: Colors.white,
      ),
      home: const StartScreen(), // ⚠️ IMPORTANT: new Start Screen
    );
  }
}

class StartScreen extends StatefulWidget {
  const StartScreen({super.key});

  @override
  State<StartScreen> createState() => _StartScreenState();
}

class _StartScreenState extends State<StartScreen> {

  @override
  void initState() {
    super.initState();

    // ⏳ Automatically open FilterScreen after 2 seconds
    Future.delayed(const Duration(seconds: 8), () {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const FilterScreen()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return const SortScreen();
  }
}

