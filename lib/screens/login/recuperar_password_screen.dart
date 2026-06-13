import 'dart:convert';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../config/api_config.dart';

class RecuperarPasswordScreen extends StatefulWidget {
  const RecuperarPasswordScreen({super.key});

  @override
  State<RecuperarPasswordScreen> createState() => _RecuperarPasswordScreenState();
}

class _RecuperarPasswordScreenState extends State<RecuperarPasswordScreen> {
  int paso = 1;
  bool loading = false;

  String codigoActual = "";

  final correoController = TextEditingController();
  final codigoController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmarController = TextEditingController();

  Future<void> enviarCodigo() async {
    if (correoController.text.trim().isEmpty) {
      mensaje("Ingrese su correo", Colors.orange);
      return;
    }

    setState(() => loading = true);

    final response = await http.post(
      Uri.parse("${ApiConfig.baseUrl}/auth/enviar_codigo.php"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "correo": correoController.text.trim(),
      }),
    );

    final data = jsonDecode(response.body);

    setState(() => loading = false);

    if (data["success"] == true) {
      codigoActual = data["codigo_prueba"].toString();

      mensaje(
        "Código generado: $codigoActual",
        Colors.green,
      );

      setState(() => paso = 2);
    } else {
      mensaje(data["error"] ?? "No se pudo enviar el código", Colors.red);
    }
  }

  Future<void> verificarCodigo() async {
    if (codigoController.text.trim().isEmpty) {
      mensaje("Ingrese el código", Colors.orange);
      return;
    }

    setState(() => loading = true);

    final response = await http.post(
      Uri.parse("${ApiConfig.baseUrl}/auth/verificar_codigo.php"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "correo": correoController.text.trim(),
        "codigo": codigoController.text.trim(),
      }),
    );

    final data = jsonDecode(response.body);

    setState(() => loading = false);

    if (data["success"] == true) {
      mensaje("Código verificado correctamente", Colors.green);
      setState(() => paso = 3);
    } else {
      mensaje(data["error"] ?? "Código incorrecto", Colors.red);
    }
  }

  // Future<void> restablecerPassword() async {
  //   if (passwordController.text.trim().isEmpty ||
  //       confirmarController.text.trim().isEmpty) {
  //     mensaje("Complete ambas contraseñas", Colors.orange);
  //     return;
  //   }

  //   if (passwordController.text.trim() != confirmarController.text.trim()) {
  //     mensaje("Las contraseñas no coinciden", Colors.red);
  //     return;
  //   }

  //   setState(() => loading = true);

  //   final response = await http.post(
  //     Uri.parse("${ApiConfig.baseUrl}/auth/restablecer_password.php"),
  //     headers: {"Content-Type": "application/json"},
  //     body: jsonEncode({
  //       "correo": correoController.text.trim(),
  //       "codigo": codigoController.text.trim(),
  //       "password": passwordController.text.trim(),
  //     }),
  //   );

  //   final data = jsonDecode(response.body);

  //   setState(() => loading = false);

  //   if (data["success"] == true) {
  //     mensaje("Contraseña actualizada correctamente", Colors.green);
  //     Navigator.pop(context);
  //   } else {
  //     mensaje(data["error"] ?? "No se pudo actualizar", Colors.red);
  //   }
  // }
  Future<void> restablecerPassword() async {
  if (passwordController.text.trim().isEmpty ||
      confirmarController.text.trim().isEmpty) {
    mensaje("Complete ambas contraseñas", Colors.orange);
    return;
  }

  if (passwordController.text.trim() != confirmarController.text.trim()) {
    mensaje("Las contraseñas no coinciden", Colors.red);
    return;
  }

  setState(() => loading = true);

  try {
    final response = await http.post(
      Uri.parse("${ApiConfig.baseUrl}/auth/restablecer_password.php"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "correo": correoController.text.trim(),
        "codigo": codigoController.text.trim(),
        "password": passwordController.text.trim(),
      }),
    ).timeout(const Duration(seconds: 15));

    final data = jsonDecode(response.body);

    setState(() => loading = false);

    if (data["success"] == true) {
      mensaje("Contraseña actualizada correctamente", Colors.green);

      await Future.delayed(const Duration(milliseconds: 800));

      if (!mounted) return;
      Navigator.pop(context);
    } else {
      mensaje(data["error"] ?? "No se pudo actualizar", Colors.red);
    }
  } catch (e) {
    setState(() => loading = false);
    mensaje("Error al restablecer: $e", Colors.red);
  }
}

  void mensaje(String texto, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(texto),
        backgroundColor: color,
      ),
    );
  }

  Widget pasoCorreo() {
    return Column(
      children: [
        const Text(
          "Recuperar contraseña",
          style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        const Text(
          "Ingrese el correo asociado a su cuenta.",
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.black54),
        ),
        const SizedBox(height: 25),
        TextField(
          controller: correoController,
          decoration: const InputDecoration(
            labelText: "Correo electrónico",
            prefixIcon: Icon(Icons.email),
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 25),
        boton("Enviar código", enviarCodigo),
      ],
    );
  }

  Widget pasoCodigo() {
    return Column(
      children: [
        const Text(
          "Verificar código",
          style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        Text(
          "Código enviado a ${correoController.text}",
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.black54),
        ),
        const SizedBox(height: 25),
        TextField(
          controller: codigoController,
          keyboardType: TextInputType.number,
          maxLength: 6,
          decoration: const InputDecoration(
            labelText: "Código de 6 dígitos",
            prefixIcon: Icon(Icons.verified),
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 15),
        boton("Verificar código", verificarCodigo),
        TextButton(
          onPressed: () => setState(() => paso = 1),
          child: const Text("Cambiar correo"),
        ),
      ],
    );
  }

  Widget pasoNuevaPassword() {
    return Column(
      children: [
        const Text(
          "Nueva contraseña",
          style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        const Text(
          "Ingrese y confirme su nueva contraseña.",
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.black54),
        ),
        const SizedBox(height: 25),
        TextField(
          controller: passwordController,
          obscureText: true,
          decoration: const InputDecoration(
            labelText: "Nueva contraseña",
            prefixIcon: Icon(Icons.lock),
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 18),
        TextField(
          controller: confirmarController,
          obscureText: true,
          decoration: const InputDecoration(
            labelText: "Confirmar contraseña",
            prefixIcon: Icon(Icons.lock_outline),
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 25),
        boton("Guardar contraseña", restablecerPassword),
      ],
    );
  }

  Widget boton(String texto, VoidCallback onPressed) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: loading ? null : onPressed,
        child: loading
            ? const CircularProgressIndicator(color: Colors.white)
            : Text(
                texto,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    Widget contenido;

    if (paso == 1) {
      contenido = pasoCorreo();
    } else if (paso == 2) {
      contenido = pasoCodigo();
    } else {
      contenido = pasoNuevaPassword();
    }

    return Scaffold(
      backgroundColor: const Color(0xff0f172a),
      body: Center(
        child: Container(
          width: 430,
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
          ),
          child: SingleChildScrollView(
            child: contenido,
          ),
        ),
      ),
    );
  }
}