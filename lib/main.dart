import 'package:flutter/material.dart';
import 'splash_screen.dart';
import 'login.dart';
import 'register.dart';
import 'home.dart';
import 'screening.dart';
import 'konsultasi.dart';
import 'info_rujukan.dart';
import 'akun.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'BreathUp',

      theme: ThemeData(
        primarySwatch: Colors.blue,
        fontFamily: "Montserrat",
      ),

      home: const SplashScreen(),

      routes: {
        '/login': (context) => const LoginScreen(),
        '/register': (context) => const RegisterScreen(),
        '/home': (context) => const HomeScreen(),

        // Screening
        '/screening': (context) => const TBCHomePage(),

        '/konsultasi': (context) => const KonsultasiPage(),
        '/info_rujukan': (context) => const InfoRujukanPage(),
        '/akun': (context) => const AkunPage(),
      },
    );
  }
}
