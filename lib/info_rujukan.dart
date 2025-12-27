import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:url_launcher/url_launcher.dart';
import 'bottom_nav.dart';

class InfoRujukanPage extends StatefulWidget {
  const InfoRujukanPage({super.key});

  @override
  State<InfoRujukanPage> createState() => _InfoRujukanPageState();
}

class _InfoRujukanPageState extends State<InfoRujukanPage> {
  int _selectedIndex = 2;

  // ================================
  //  FIXED: FUNGSI BUKA GOOGLE MAPS
  // ================================
  Future<void> _openMaps(String url) async {
    try {
      final Uri uri = Uri.parse(url);

      // 1️⃣ Coba buka pakai aplikasi Maps / Browser default
      if (await launchUrl(uri, mode: LaunchMode.externalApplication)) {
        return;
      }

      // 2️⃣ Jika gagal → coba buka via in-app browser
      if (await launchUrl(uri, mode: LaunchMode.inAppBrowserView)) {
        return;
      }

      print("Tidak bisa membuka URL Maps.");
    } catch (e) {
      print("ERROR MEMBUKA MAPS: $e");
    }
  }

  // ================================
  //  FETCH API
  // ================================
  Future<List<dynamic>> fetchRujukan() async {
    try {
      final response = await http.get(
        Uri.parse("http://192.168.1.10:5000/api/rujukan"),
      );

      print("STATUS: ${response.statusCode}");
      print("BODY: ${response.body}");

      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);
        return jsonResponse["data"];
      } else {
        throw Exception("Server Error");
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
        Navigator.pushReplacementNamed(context, '/konsultasi');
        break;
      case 2:
        break;
      case 3:
        Navigator.pushReplacementNamed(context, '/akun');
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 254, 254, 254),

      appBar: AppBar(
        title: const Text(
          "INFO RUJUKAN",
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
        future: fetchRujukan(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xff0A517A)),
            );
          }

          if (snapshot.hasError) {
            return const Center(child: Text("Gagal memuat data"));
          }

          final data = snapshot.data ?? [];

          return SingleChildScrollView(
            child: Column(
              children: [
                const SizedBox(height: 10),

                const Text(
                  "Daftar Rumah Sakit Rujukan Paru Terpercaya",
                  style: TextStyle(fontSize: 14, color: Colors.black),
                ),

                const SizedBox(height: 20),

                const Text(
                  "Rekomendasi Rumah Sakit Paru",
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
                      final rs = data[index];

                      final imgUrl =
                          "http://192.168.1.10:5000/static/uploads/${rs['gambar']}";

                      return InkWell(
                        onTap: () {
                          if (rs["maps_url"] != null &&
                              rs["maps_url"].toString().isNotEmpty) {
                            _openMaps(rs["maps_url"]);
                          }
                        },
                        child: _rsCard(
                          imageUrl: imgUrl,
                          nama: rs["nama_rs"],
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

      bottomNavigationBar:
          BottomNav(selectedIndex: _selectedIndex, onTap: _onNavTap),
    );
  }

  Widget _rsCard({required String imageUrl, required String nama}) {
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
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (c, e, s) =>
                    const Icon(Icons.broken_image, size: 50),
              ),
            ),
          ),

          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
            decoration: const BoxDecoration(
              color: Color(0xff7CCEF3),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(14),
                bottomRight: Radius.circular(14),
              ),
            ),
            child: Text(
              nama,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xff0A517A),
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
