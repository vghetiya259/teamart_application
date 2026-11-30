import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'firebase_options.dart';
import 'splash_screen.dart';
import 'home_page.dart';
import 'shop_page.dart';
import 'order_page.dart';
import 'profile_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    // 1. Initialize Firebase
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    debugPrint('=========================================');
    debugPrint('SUCCESS: Firebase connected successfully!');

    // 2. Test Firestore connection by reading the 'Register' collection
    final snapshot = await FirebaseFirestore.instance
        .collection('Register')
        .get();
    debugPrint(
      'SUCCESS: Firestore connected! Documents found: ${snapshot.docs.length}',
    );

    for (var doc in snapshot.docs) {
      debugPrint('Document ID: ${doc.id} => Data: ${doc.data()}');
    }
    debugPrint('=========================================');
  } catch (e) {
    debugPrint('=========================================');
    debugPrint('ERROR: Firebase connection failed: $e');
    debugPrint('=========================================');
  }

  runApp(const TeaMartApp());
}

class TeaMartApp extends StatelessWidget {
  const TeaMartApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'TeaMart',
      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xFFF1DAB2),
        primaryColor: const Color(0xFF4A2E2B),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF4A2E2B),
          primary: const Color(0xFF4A2E2B),
        ),
      ),
      home: const SplashScreen(),
    );
  }
}

class MainNavigationScreen extends StatefulWidget {
  final String userName;
  final String? userEmail;

  const MainNavigationScreen({
    super.key,
    this.userName = 'Guest',
    this.userEmail,
  });

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      HomePage(userName: widget.userName, userEmail: widget.userEmail),
      ShopPage(userEmail: widget.userEmail),
      OrderPage(userEmail: widget.userEmail ?? 'guest@teamart.com'),
      ProfilePage(userEmail: widget.userEmail),
    ];

    return Scaffold(
      body: SafeArea(child: pages[_currentIndex]),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: const Color(0xFF4A2E2B),
        unselectedItemColor: Colors.grey,
        selectedLabelStyle: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 10,
        ),
        unselectedLabelStyle: const TextStyle(fontSize: 10),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_filled), label: 'Home'),
          BottomNavigationBarItem(
            icon: Icon(Icons.shopping_bag),
            label: 'Shop',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long),
            label: 'Order',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}
