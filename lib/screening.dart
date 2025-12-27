import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'hasil_screening.dart';

class TBCHomePage extends StatefulWidget {
  const TBCHomePage({super.key});

  @override
  State<TBCHomePage> createState() => _TBCHomePageState();
}

class _TBCHomePageState extends State<TBCHomePage> {
  String? gender;
  final Map<String, String> answer = {};

  final TextEditingController namaController = TextEditingController();
  final TextEditingController usiaController = TextEditingController();
  final TextEditingController riwayatController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffa9daf5),
      appBar: AppBar(
        backgroundColor: const Color(0xffa9daf5),
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xff0A517A)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
        child: Column(
          children: [
            const Text(
              "TBC SCREENING FORM",
              style: TextStyle(
                color: Color(0xff0A517A),
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 5),
            const Text(
              "Isi formulir di bawah ini untuk menentukan risiko Anda terhadap TBC.",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white, fontSize: 16),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(25),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Nama Lengkap", style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 5),
                  TextField(controller: namaController, decoration: inputDecoration()),

                  const SizedBox(height: 15),

                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text("Usia", style: TextStyle(fontWeight: FontWeight.bold)),
                            const SizedBox(height: 5),
                            TextField(
                              controller: usiaController,
                              keyboardType: TextInputType.number,
                              decoration: inputDecoration(),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 15),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text("Jenis Kelamin", style: TextStyle(fontWeight: FontWeight.bold)),
                            const SizedBox(height: 5),
                            DropdownButtonFormField<String>(
                              value: gender,
                              items: const ["Pria", "Wanita"]
                                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                                  .toList(),
                              onChanged: (v) => setState(() => gender = v),
                              decoration: inputDecoration(),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 25),
                  const Text("Status Kesehatan",
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),

                  const SizedBox(height: 10),
                  symptomItem("Batuk berdahak lebih dari 2 minggu.", "batuk"),
                  symptomItem("Demam berlangsung lama.", "demam"),
                  symptomItem("Berkeringat di malam hari.", "keringat"),
                  symptomItem("Penurunan berat badan.", "berat_badan"),
                  symptomItem("Nafsu makan menurun.", "nafsu"),
                  symptomItem("Lemas dan cepat lelah.", "lelah"),

                  const SizedBox(height: 20),
                  const Text("Riwayat Penyakit Sebelumnya",
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 5),
                  TextField(controller: riwayatController, decoration: inputDecoration()),

                  const SizedBox(height: 25),
                  Center(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xff6db7e6),
                        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      onPressed: submitScreening,
                      child: const Text("Kirim Jawaban", style: TextStyle(color: Colors.white)),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ===============================
  // SUBMIT SCREENING (AMAN)
  // ===============================
  Future<void> submitScreening() async {
    if (namaController.text.isEmpty ||
        usiaController.text.isEmpty ||
        gender == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Mohon lengkapi data wajib")),
      );
      return;
    }

    try {
      final response = await http.post(
        Uri.parse("http://192.168.1.10:5000/api/screening"),
        headers: {
          "Content-Type": "application/json",
          "Accept": "application/json",
        },
        body: jsonEncode({
          "nama": namaController.text,
          "usia": usiaController.text,
          "jenisKelamin": gender,
          "riwayat": riwayatController.text,
          "jawaban": [
            answer["batuk"] == "Ya" ? 1 : 0,
            answer["demam"] == "Ya" ? 1 : 0,
            answer["keringat"] == "Ya" ? 1 : 0,
            answer["berat_badan"] == "Ya" ? 1 : 0,
            answer["nafsu"] == "Ya" ? 1 : 0,
            answer["lelah"] == "Ya" ? 1 : 0,
          ],
        }),
      );

      if (response.statusCode != 200) {
        throw Exception("Server error ${response.statusCode}");
      }

      final data = jsonDecode(response.body);

      if (!mounted) return;

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => HasilScreeningPage(
            hasil: data["detail"] ?? "-",
            risk: data["risk"] ?? "Tidak diketahui",
          ),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }
  }

  Widget symptomItem(String title, String key) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title),
        Row(
          children: [
            Expanded(
              child: RadioListTile<String>(
                value: "Ya",
                groupValue: answer[key],
                onChanged: (v) => setState(() => answer[key] = v!),
                title: const Text("Ya"),
                dense: true,
              ),
            ),
            Expanded(
              child: RadioListTile<String>(
                value: "Tidak",
                groupValue: answer[key],
                onChanged: (v) => setState(() => answer[key] = v!),
                title: const Text("Tidak"),
                dense: true,
              ),
            ),
          ],
        ),
      ],
    );
  }

  InputDecoration inputDecoration() {
    return InputDecoration(
      filled: true,
      fillColor: const Color(0xfff1f1f1),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
    );
  }
}
