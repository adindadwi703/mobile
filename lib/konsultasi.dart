import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:url_launcher/url_launcher_string.dart';
import 'bottom_nav.dart';

class KonsultasiPage extends StatefulWidget {
  const KonsultasiPage({super.key});

  @override
  State<KonsultasiPage> createState() => _KonsultasiPageState();
}

class _KonsultasiPageState extends State<KonsultasiPage> {
  int _selectedIndex = 1;

  // ======================================================
  // FIX WHATSAPP FUNCTION — 100% STABIL
  // ======================================================
  Future<void> _openWhatsApp(String noWa) async {
    final pesan =
        "Halo Dokter, saya ingin melakukan konsultasi mengenai kondisi paru-paru saya.";

    // Pastikan format internasional
    if (noWa.startsWith("08")) {
      noWa = "62" + noWa.substring(1);
    }

    final String direct =
        "whatsapp://send?phone=$noWa&text=${Uri.encodeComponent(pesan)}";

    final String web =
        "https://wa.me/$noWa?text=${Uri.encodeComponent(pesan)}";

    print(">>> NOMOR WA: $noWa");
    print(">>> DIRECT: $direct");
    print(">>> WEB: $web");

    try {
      // 1️⃣ Coba buka WA langsung
      await launchUrlString(
        direct,
        mode: LaunchMode.externalApplication,
      );
    } catch (e1) {
      print("Direct WA gagal → $e1");

      try {
        // 2️⃣ Jika gagal, buka WA Web
        await launchUrlString(
          web,
          mode: LaunchMode.externalApplication,
        );
      } catch (e2) {
        print("Web WA gagal → $e2");

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Tidak bisa membuka WhatsApp")),
        );
      }
    }
  }

  // ======================================================
  // FETCH API
  // ======================================================
  Future<List<dynamic>> fetchKonsultasi() async {
    try {
      final response = await http.get(
        Uri.parse("http://192.168.1.10:5000/api/konsultasi"),
      );

      print("STATUS: ${response.statusCode}");
      print("BODY: ${response.body}");

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception("Gagal mengambil data konsultasi");
      }
    } catch (e) {
      print("FETCH ERROR: $e");
      rethrow;
    }
  }

  void _onNavTap(int index) {
    setState(() => _selectedIndex = index);

    switch (index) {
      case 0:
        Navigator.pushReplacementNamed(context, '/home');
        break;
      case 1:
        break;
      case 2:
        Navigator.pushReplacementNamed(context, '/info_rujukan');
        break;
      case 3:
        Navigator.pushReplacementNamed(context, '/akun');
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 243, 243, 243),

      appBar: AppBar(
        title: const Text(
          "KONSULTASI ONLINE",
          style: TextStyle(
            color: Color(0xff0A517A),
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: const Color(0xff7CCEF3),
        elevation: 0,
        centerTitle: true,
        automaticallyImplyLeading: false,
      ),

      body: FutureBuilder<List<dynamic>>(
        future: fetchKonsultasi(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xff0A517A)),
            );
          }

          if (snapshot.hasError) {
            return const Center(
              child: Text("Gagal memuat data konsultasi"),
            );
          }

          final data = snapshot.data ?? [];

          return SingleChildScrollView(
            child: Column(
              children: [
                const SizedBox(height: 10),
                const Text(
                  "Konsultasi mudah dengan tenaga medis kapan saja",
                  style: TextStyle(color: Colors.black, fontSize: 14),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 25),
                const Text(
                  "Rekomendasi Dokter Paru Paru",
                  style: TextStyle(
                    color: Color(0xff0A517A),
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 25),
                  child: GridView.builder(
                    physics: const NeverScrollableScrollPhysics(),
                    shrinkWrap: true,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 20,
                      mainAxisSpacing: 25,
                      childAspectRatio: 0.78,
                    ),
                    itemCount: data.length,
                    itemBuilder: (context, index) {
                      final dokter = data[index];

                      final imgUrl =
                          "http://192.168.1.10:5000/static/uploads/${dokter['gambar']}";

                      return InkWell(
                        onTap: () {
                          _openWhatsApp(dokter['nomor_wa']);
                        },
                        child: _doctorCard(
                          imageUrl: imgUrl,
                          nama: dokter['nama_dokter'],
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 30),
              ],
            ),
          );
        },
      ),

      bottomNavigationBar: BottomNav(
        selectedIndex: _selectedIndex,
        onTap: _onNavTap,
      ),
    );
  }

  // ======================================================
  // CARD DOKTER
  // ======================================================
  Widget _doctorCard({required String imageUrl, required String nama}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
          ),
        ],
      ),
      child: Column(
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(14),
                topRight: Radius.circular(14),
              ),
              child: Image.network(
                imageUrl,
                fit: BoxFit.cover,
                width: double.infinity,
                errorBuilder: (context, error, stackTrace) =>
                    const Icon(Icons.broken_image, size: 50),
              ),
            ),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: const BoxDecoration(
              color: Color(0xff7CCEF3),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(14),
                bottomRight: Radius.circular(14),
              ),
            ),
            child: Text(
              nama,
              style: const TextStyle(
                color: Color(0xff0A517A),
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}
