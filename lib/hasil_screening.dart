import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HasilScreeningPage extends StatelessWidget {
  final String hasil;
  final String risk;

  const HasilScreeningPage({
    super.key,
    required this.hasil,
    required this.risk,
  });

  @override
  Widget build(BuildContext context) {
    // ======================================================
    // SIMPAN HASIL SCREENING KE SHARED PREFERENCES
    // ======================================================
    Future.microtask(() async {
      final prefs = await SharedPreferences.getInstance();

      await prefs.setString(
        'hasil_screening',
        risk.toLowerCase().contains("tinggi")
            ? "Risiko TBC Tinggi"
            : "Risiko TBC Rendah",
      );
    });

    // ======================================================
    // TENTUKAN WARNA BERDASARKAN RISIKO
    // ======================================================
    Color boxColor;

    if (risk.toLowerCase().contains("tinggi")) {
      boxColor = Colors.red.shade400;
    } else if (risk.toLowerCase().contains("rendah")) {
      boxColor = Colors.green.shade400;
    } else {
      boxColor = const Color(0xFFDCDCDC);
    }

    return Scaffold(
      backgroundColor: const Color(0xFF7CC9E9),

      appBar: AppBar(
        backgroundColor: const Color(0xFF7CC9E9),
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF0A517A)),
      ),

      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 40),

            // ======================
            // JUDUL DI ATAS SAJA
            // ======================
            const Text(
              "HASIL SCREENING",
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w900,
                color: Color(0xFF0A517A),
              ),
            ),

            // ======================
            // KOTAK DI TENGAH
            // ======================
            Expanded(
              child: Center(
                child: Container(
                  width: MediaQuery.of(context).size.width * 0.85,
                  padding: const EdgeInsets.symmetric(
                    vertical: 50,
                    horizontal: 20,
                  ),
                  decoration: BoxDecoration(
                    color: boxColor,
                    borderRadius: BorderRadius.circular(40),
                  ),
                  child: Text(
                    hasil,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
