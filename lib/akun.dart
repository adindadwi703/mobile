import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

import 'bottom_nav.dart';

class AkunPage extends StatefulWidget {
  const AkunPage({super.key});

  @override
  State<AkunPage> createState() => _AkunPageState();
}

class _AkunPageState extends State<AkunPage> {
  File? _selectedImage;
  final String baseUrl = "http://192.168.1.10:5000/api";

  int _userId = 0;
  String _nama = "";
  String _email = "";
  String _hasilScreening = "-"; // 
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    loadSavedPhoto();
    loadUser();
  }

  // ======================================================
  // LOAD USER DATA + HASIL SCREENING
  // ======================================================
  Future<void> loadUser() async {
    final prefs = await SharedPreferences.getInstance();

    setState(() {
      _userId = prefs.getInt('user_id') ?? 0;
      _nama = prefs.getString('username') ?? '';
      _email = prefs.getString('email') ?? '';
      _hasilScreening = prefs.getString('hasil_screening') ?? "-";
      _loading = false;
    });
  }

  // ======================================================
  // LOAD & SAVE FOTO
  // ======================================================
  Future<void> loadSavedPhoto() async {
    final prefs = await SharedPreferences.getInstance();
    final String? savedPath = prefs.getString('profile_photo');

    if (savedPath != null && File(savedPath).existsSync()) {
      setState(() {
        _selectedImage = File(savedPath);
      });
    }
  }

  Future<void> savePhoto(String path) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('profile_photo', path);
  }

  Future<void> hapusFoto() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('profile_photo');

    setState(() => _selectedImage = null);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Foto berhasil dihapus"),
        backgroundColor: Colors.green,
      ),
    );
  }

  // ======================================================
  // UPDATE PROFILE API
  // ======================================================
  Future<bool> updateProfile({
    required int userId,
    required String nama,
    required String email,
    File? foto,
  }) async {
    try {
      final uri = Uri.parse("$baseUrl/profile/$userId");
      final request = http.MultipartRequest("PUT", uri);

      request.fields['nama'] = nama;
      request.fields['email'] = email;

      if (foto != null) {
        request.files.add(
          await http.MultipartFile.fromPath("foto", foto.path),
        );
      }

      request.headers['Accept'] = "application/json";

      final response = await request.send();
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  // ======================================================
  // EDIT DIALOG
  // ======================================================
  Future<void> showEditDialog({
    required String title,
    required String initialValue,
    required Function(String) onSave,
  }) async {
    final controller = TextEditingController(text: initialValue);

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text("Edit $title"),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(
            labelText: title,
            border: const OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Batal"),
          ),
          ElevatedButton(
            onPressed: () {
              onSave(controller.text.trim());
              Navigator.pop(context);
            },
            child: const Text("Simpan"),
          ),
        ],
      ),
    );
  }

  // ======================================================
  // PICK IMAGE
  // ======================================================
  Future<void> pickImage() async {
    final picker = ImagePicker();
    final XFile? photo =
        await picker.pickImage(source: ImageSource.gallery);

    if (photo == null || _userId == 0) return;

    final File newPhoto = File(photo.path);

    setState(() => _selectedImage = newPhoto);
    await savePhoto(photo.path);

    final success = await updateProfile(
      userId: _userId,
      nama: _nama,
      email: _email,
      foto: newPhoto,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
            success ? "Foto berhasil diperbarui" : "Foto gagal diperbarui"),
        backgroundColor: success ? Colors.green : Colors.red,
      ),
    );
  }

  // ======================================================
  // LOGOUT
  // ======================================================
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Logout berhasil"),
        backgroundColor: Colors.green,
      ),
    );

    Future.delayed(const Duration(milliseconds: 500), () {
      Navigator.pushNamedAndRemoveUntil(
        context,
        '/login',
        (route) => false,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xffDFF1FF),
      appBar: AppBar(
        backgroundColor: const Color(0xffDFF1FF),
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "Profil Akun",
          style: TextStyle(
            color: Color(0xff0A517A),
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      bottomNavigationBar: BottomNav(
        selectedIndex: 3,
        onTap: (index) {
          switch (index) {
            case 0:
              Navigator.pushReplacementNamed(context, '/home');
              break;
            case 1:
              Navigator.pushReplacementNamed(context, '/konsultasi');
              break;
            case 2:
              Navigator.pushReplacementNamed(context, '/info_rujukan');
              break;
          }
        },
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
        child: Column(
          children: [
            const SizedBox(height: 30),

            // ======================
            // FOTO PROFIL
            // ======================
            CircleAvatar(
              radius: 55,
              backgroundColor: Colors.grey.shade300,
              backgroundImage:
                  _selectedImage != null ? FileImage(_selectedImage!) : null,
              child: _selectedImage == null
                  ? const Icon(Icons.person,
                      size: 70, color: Colors.white)
                  : null,
            ),

            const SizedBox(height: 10),

            // ======================
            // TOMBOL EDIT & HAPUS FOTO
            // ======================
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton.icon(
                  onPressed: pickImage,
                  icon: const Icon(Icons.edit),
                  label: const Text("Edit Foto"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton.icon(
                  onPressed: _selectedImage != null ? hapusFoto : null,
                  icon: const Icon(Icons.delete),
                  label: const Text("Hapus Foto"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 25),

            // ======================
            // KONTAINER INFORMASI
            // ======================
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  // NAMA (EDITABLE)
                  ListTile(
                    leading: const Icon(Icons.person_outline),
                    title: const Text("Nama"),
                    subtitle: Text(_nama),
                    trailing: IconButton(
                      icon: const Icon(Icons.edit, color: Colors.blue),
                      onPressed: () {
                        showEditDialog(
                          title: "Nama",
                          initialValue: _nama,
                          onSave: (value) async {
                            if (value.isEmpty) return;

                            final success = await updateProfile(
                              userId: _userId,
                              nama: value,
                              email: _email,
                            );

                            if (success) {
                              final prefs =
                                  await SharedPreferences.getInstance();
                              await prefs.setString('username', value);
                              setState(() => _nama = value);

                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text("Nama berhasil diperbarui"),
                                  backgroundColor: Colors.green,
                                ),
                              );
                            }
                          },
                        );
                      },
                    ),
                  ),
                  const Divider(height: 1),

                  // EMAIL (EDITABLE)
                  ListTile(
                    leading: const Icon(Icons.email_outlined),
                    title: const Text("Email"),
                    subtitle: Text(_email),
                    trailing: IconButton(
                      icon: const Icon(Icons.edit, color: Colors.blue),
                      onPressed: () {
                        showEditDialog(
                          title: "Email",
                          initialValue: _email,
                          onSave: (value) async {
                            if (value.isEmpty) return;

                            final success = await updateProfile(
                              userId: _userId,
                              nama: _nama,
                              email: value,
                            );

                            if (success) {
                              final prefs =
                                  await SharedPreferences.getInstance();
                              await prefs.setString('email', value);
                              setState(() => _email = value);

                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text("Email berhasil diperbarui"),
                                  backgroundColor: Colors.green,
                                ),
                              );
                            }
                          },
                        );
                      },
                    ),
                  ),
                  const Divider(height: 1),

                  // HASIL SCREENING (POLOS)
                  ListTile(
                    leading: const Icon(Icons.health_and_safety),
                    title: const Text("Hasil Screening"),
                    subtitle: Text(_hasilScreening),
                  ),
                  const Divider(height: 1),

                  // LOGOUT
                  ListTile(
                    leading: const Icon(Icons.logout, color: Colors.red),
                    title: const Text(
                      "Logout",
                      style: TextStyle(color: Colors.red),
                    ),
                    onTap: logout,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
