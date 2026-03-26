import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'homepage.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp()); // << เพิ่ม runApp
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PlugStation',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: const Color(0xFFB03052),
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFB03052),
          foregroundColor: Color(0xFFFFFFFF),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFB03052),
          ),
        ),
        fontFamily: 'Prompt',
      ),
      home: const HomePage(), // เรียกหน้าแรก
    );
  }
}

/// ----------------------
/// หน้าแรก (Landing Page)
/// ----------------------
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(20), // เว้นรอบนอก
              child: Container(
                height: 700, //  เพิ่มความสูง
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Color(0xFFFFFFFF),
                  borderRadius: BorderRadius.circular(20), // มุมโค้งมน
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1), // เงาอ่อน
                      spreadRadius: 2,
                      blurRadius: 10,
                      offset: const Offset(0, 5), // เงาลงด้านล่าง
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment:
                      MainAxisAlignment.center, // จัดให้อยู่กลางกล่อง
                  children: [
                    Image.asset("images/logo.png", width: 300),
                    const SizedBox(height: 20),
                    const Text(
                      "ยินดีต้อนรับเข้าสู่ PlugStation ตู้กดของสำหรับเทคโนโลยี\n",
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 16),
                    ),
                    const SizedBox(height: 30),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const MyHomePang()),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          vertical: 15,
                          horizontal: 40,
                        ),
                        backgroundColor: const Color(0xFFB03052),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        "เริ่มสั่งซื้อ",
                        style: TextStyle(
                          fontSize: 18,
                          color: Color(0xFFFFFFFF),
                        ),
                      ),
                    ),
                    const SizedBox(height: 80),
                    const Text(
                      "This project is part of the 02739341 course\n"
                      "Introduction to Artificial Intelligence\n"
                      "นางสาวพิริยาภรณ์ แย้มสำรวล 6621601123\n",
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
