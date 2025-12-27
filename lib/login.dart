import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'register.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  final _formKey = GlobalKey<FormState>(); // ✅ GLOBALKEY FORM
  bool rememberMe = false;

  // ==========================
  // FUNGSI LOGIN + SIMPAN JWT
  // ==========================
  Future<void> login() async {
    // ✅ VALIDASI FORM
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final url = Uri.parse("http://192.168.1.10:5000/api/login");

    final body = {
      "email": emailController.text.trim(),
      "password": passwordController.text.trim(),
    };

    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(body),
      );

      Map<String, dynamic> data = {};

      try {
        data = jsonDecode(response.body);
      } catch (e) {
        showError("Response server tidak valid");
        return;
      }

      final user = data["user"];
      final token = data["token"];
      final message = data["message"] ?? "Terjadi kesalahan";

      if (response.statusCode == 200) {
        if (token == null || token is! String) {
          showError("Token tidak ditemukan dari server");
          return;
        }

        if (user == null || user is! Map) {
          showError("User data tidak valid");
          return;
        }

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString("token", token);
        await prefs.setInt("user_id", user["id"]);
        await prefs.setString("username", user["nama"]);
        await prefs.setString('email', user['email']);
        await prefs.setBool("remember_me", rememberMe);

        showSuccess(message);

        Future.delayed(const Duration(milliseconds: 700), () {
          Navigator.pushNamed(
            context,
            '/home',
            arguments: {
              "id": user["id"],
              "nama": user["nama"],
              "email": user["email"],
              "token": token,
            },
          );
        });
      } else {
        showError(message);
      }
    } catch (e) {
      showError("Tidak bisa terhubung ke server: $e");
    }
  }

  void showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: Colors.red),
    );
  }

  void showSuccess(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: Colors.green),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF77C3E2),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 60),

            SizedBox(
              width: 250,
              height: 200,
              child: Image.asset("assets/loginregister1.png",
                  fit: BoxFit.contain),
            ),

            const SizedBox(height: 20),

            Container(
              width: double.infinity,
              margin: const EdgeInsets.symmetric(horizontal: 20),
              padding: const EdgeInsets.all(25),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.15),
                    blurRadius: 6,
                    offset: const Offset(0, 3),
                  )
                ],
              ),
              child: Form( // ✅ FORM
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const Text(
                      "Selamat Datang di BreatheUp!",
                      style: TextStyle(
                        color: Color(0xFF77C3E2),
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 5),

                    const Text(
                      "Login",
                      style: TextStyle(
                        color: Colors.black87,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    const SizedBox(height: 25),

                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text("Email",
                            style: TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 5),
                        _inputField(
                          hint: "Email",
                          icon: Icons.person_outline,
                          controller: emailController,
                        ),

                        const SizedBox(height: 15),

                        const Text("Password",
                            style: TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 5),
                        _inputField(
                          hint: "Password",
                          icon: Icons.visibility_off_outlined,
                          obscure: true,
                          controller: passwordController,
                        ),
                      ],
                    ),

                    const SizedBox(height: 15),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text("Don't have an account?"),
                        const SizedBox(width: 4),
                        GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    const RegisterScreen(),
                              ),
                            );
                          },
                          child: const Text(
                            "Create account",
                            style: TextStyle(
                              color: Colors.black,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 10),

                    Row(
                      children: [
                        Checkbox(
                          value: rememberMe,
                          activeColor: const Color(0xFF77C3E2),
                          onChanged: (value) {
                            setState(() {
                              rememberMe = value!;
                            });
                          },
                        ),
                        const Text("Remember Me"),
                      ],
                    ),

                    const SizedBox(height: 10),

                    GestureDetector(
                      onTap: login,
                      child: Container(
                        width: 150,
                        height: 45,
                        decoration: BoxDecoration(
                          color: const Color(0xFF77C3E2),
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: const Center(
                          child: Text(
                            "Login",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  // ==========================
  // INPUT FIELD + VALIDATOR
  // ==========================
  static Widget _inputField({
    required String hint,
    required IconData icon,
    bool obscure = false,
    TextEditingController? controller,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscure,
      validator: (value) {
        if (value == null || value.isEmpty) {
          return "$hint tidak boleh kosong";
        }
        return null;
      },
      decoration: InputDecoration(
        filled: true,
        fillColor: const Color(0xFFF3F3F3),
        hintText: hint,
        suffixIcon: Icon(icon),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:
              const BorderSide(color: Color(0xFF77C3E2), width: 1),
        ),
      ),
    );
  }
}
