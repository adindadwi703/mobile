import 'package:flutter/material.dart';

class BottomNav extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onTap;

  const BottomNav({
    super.key,
    required this.selectedIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      currentIndex: selectedIndex,
      selectedItemColor: const Color(0xff0A517A),
      unselectedItemColor: Colors.grey,

      type: BottomNavigationBarType.fixed, // ikon tidak geser

      onTap: onTap, // 👉 WAJIB, AGAR BISA DIKLIK

      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.home_outlined),
          activeIcon: Icon(Icons.home),
          label: "Home",
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.chat),
          label: "Konsultasi",
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.local_hospital),
          label: "Rujukan",
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.person),
          label: "Akun",
        ),
      ],
    );
  }
}
