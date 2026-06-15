import 'dart:async';
import 'package:flutter/material.dart';
import 'onboarding_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    // ৩ সেকেন্ড পর অনবোর্ডিং স্ক্রিনে যাবে
    Timer(const Duration(seconds: 3), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const OnboardingScreen()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(
        255,
        255,
        255,
        255,
      ), // গাঢ় নীল ব্যাকগ্রাউন্ড
      body: Center(
        child: Image.asset(
          'assets/logo.png', // আপনার লোগো ফাইল
          width: 250, // লোগোর সাইজ
          fit: BoxFit.contain,
        ),
      ),
    );
  }
}
