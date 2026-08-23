import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flosy/auth_gate.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigateNext();
  }

  Future<void> _navigateNext() async {
    final minSplash = Future<void>.delayed(const Duration(seconds: 2));
    if (kIsWeb && FirebaseAuth.instance.currentUser == null) {
      try {
        await FirebaseAuth.instance
            .authStateChanges()
            .first
            .timeout(const Duration(seconds: 3));
      } catch (_) {}
    }
    await minSplash;
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const AuthGate()),
    );
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(28),
            ),
            child: const Icon(Icons.account_balance_wallet_rounded, size: 60, color: Colors.black,
            ),),
            const SizedBox(height: 24),
            const Text('FLOOSY',style: TextStyle(  color: Colors.white,fontSize: 24,fontWeight: FontWeight.bold,),),
            const SizedBox(height: 8),
            const Text('Best Way to Manage Your Finances',style: TextStyle(  color: Colors.white70,fontSize: 13, ),),
            const SizedBox(height: 48),
            const SizedBox(width: 28,height: 28,
            child: CircularProgressIndicator(
            color: Colors.white,
            strokeWidth: 2.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}