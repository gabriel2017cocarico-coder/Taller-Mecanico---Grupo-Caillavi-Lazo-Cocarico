import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../config/api_config.dart';

class RegistroClienteScreen extends StatefulWidget {
  const RegistroClienteScreen({super.key});

  @override
  State<RegistroClienteScreen> createState() => _RegistroClienteScreenState();
}

class _RegistroClienteScreenState extends State<RegistroClienteScreen> {
  final nombresController = TextEditingController();
  final apellidoController = TextEditingController();
  final ciController = TextEditingController();
  final telefonoController = TextEditingController();
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();

  bool loading = false;

  Future<void> registrar() async {
    setState(() => loading = true);

    final response = await http.post(
      Uri.parse("${ApiConfig.baseUrl}/auth/registrar_cliente.php"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "nombres": nombresController.text.trim(),
        "apellidoPaterno": apellidoController.text.trim(),
        "documentoIdentidad": ciController.text.trim(),
        "telefono": telefonoController.text.trim(),
        "username": usernameController.text.trim(),
        "password": passwordController.text.trim(),
      }),
    );

    final data = jsonDecode(response.body);

    setState(() => loading = false);

    if (data["success"] == true) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Cuenta creada correctamente")),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(data["message"] ?? data["error"] ?? "Error")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xff0f172a),
      body: Center(
        child: Container(
          width: 430,
          padding: const EdgeInsets.all(30),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
          ),
          child: SingleChildScrollView(
            child: Column(
              children: [
                const Text(
                  "Crear Cuenta",
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                ),
                TextField(controller: nombresController, decoration: const InputDecoration(labelText: "Nombres")),
                TextField(controller: apellidoController, decoration: const InputDecoration(labelText: "Apellido paterno")),
                TextField(controller: ciController, decoration: const InputDecoration(labelText: "CI")),
                TextField(controller: telefonoController, decoration: const InputDecoration(labelText: "Teléfono")),
                TextField(controller: usernameController, decoration: const InputDecoration(labelText: "Usuario")),
                TextField(controller: passwordController, obscureText: true, decoration: const InputDecoration(labelText: "Contraseña")),
                const SizedBox(height: 25),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: loading ? null : registrar,
                    child: loading
                        ? const CircularProgressIndicator()
                        : const Text("REGISTRAR"),
                  ),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Volver al login"),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}