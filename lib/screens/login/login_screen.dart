// // import 'dart:convert';

// // import 'package:flutter/material.dart';
// // import 'package:http/http.dart' as http;

// // import '../../config/api_config.dart';
// // import '../../services/auth_service.dart';

// // import '../admin/admin_dashboard.dart';
// // import '../admin/admin_home.dart';
// // import '../cliente/dashboard_cliente.dart';
// // import '../secretaria/dashboard_secretaria.dart';
// import 'dart:convert';

// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;

// import '../../config/api_config.dart';

// import '../admin/admin_home.dart';
// import '../cliente/dashboard_cliente.dart';
// import '../secretaria/dashboard_secretaria.dart';

// class LoginScreen extends StatefulWidget {

//   const LoginScreen({super.key});

//   @override
//   State<LoginScreen> createState() =>
//       _LoginScreenState();
// }

// class _LoginScreenState
//     extends State<LoginScreen> {

//   final TextEditingController
//       usernameController =
//       TextEditingController();

//   final TextEditingController
//       passwordController =
//       TextEditingController();

//   bool loading = false;

//   Future<void> login() async {

//     setState(() {
//       loading = true;
//     });

//     final response = await http.post(

//       Uri.parse(
//         "${ApiConfig.baseUrl}/auth/login.php",
//       ),

//       headers: {
//         "Content-Type": "application/json",
//       },

//       body: jsonEncode({

//         "username":
//             usernameController.text,

//         "password":
//             passwordController.text,

//       }),
//     );

//     final data = jsonDecode(response.body);

//     setState(() {
//       loading = false;
//     });

//     if (data["success"] == true) {

//       final usuario = data["usuario"];

//       // ADMIN
//       if (usuario["rol"] ==
//           "Administrador") {

//         Navigator.pushReplacement(
//           context,

//           MaterialPageRoute(
//             builder: (_) => AdminHome(
//               usuario: usuario,
//             ),
//           ),
//         );
//       }

//       // CLIENTE
//       else if (usuario["rol"] ==
//           "Cliente") {

//         Navigator.pushReplacement(
//           context,

//           MaterialPageRoute(
//             builder: (_) =>
//                 DashboardCliente(
//               usuario: usuario,
//             ),
//           ),
//         );
//       }

//       // SECRETARIA
//       else {

//         Navigator.pushReplacement(
//           context,

//           MaterialPageRoute(
//             builder: (_) =>
//                 DashboardSecretaria(
//               usuario: usuario,
//             ),
//           ),
//         );
//       }
//     }

//     else {

//       ScaffoldMessenger.of(context)
//           .showSnackBar(

//         SnackBar(
//           content: Text(
//             data["message"],
//           ),
//         ),

//       );
//     }
//   }

//   @override
//   Widget build(BuildContext context) {

//     return Scaffold(

//       backgroundColor:
//           const Color(0xff0f172a),

//       body: Center(

//         child: Container(

//           width: 400,

//           padding:
//               const EdgeInsets.all(30),

//           decoration: BoxDecoration(

//             color: Colors.white,

//             borderRadius:
//                 BorderRadius.circular(20),

//           ),

//           child: Column(

//             mainAxisSize:
//                 MainAxisSize.min,

//             children: [

//               const Text(

//                 "TALLER MECÁNICO",

//                 style: TextStyle(
//                   fontSize: 28,
//                   fontWeight:
//                       FontWeight.bold,
//                 ),
//               ),

//               const SizedBox(height: 30),

//               TextField(

//                 controller:
//                     usernameController,

//                 decoration:
//                     const InputDecoration(
//                   labelText: "Usuario",
//                   border:
//                       OutlineInputBorder(),
//                 ),
//               ),

//               const SizedBox(height: 20),

//               TextField(

//                 controller:
//                     passwordController,

//                 obscureText: true,

//                 decoration:
//                     const InputDecoration(
//                   labelText: "Contraseña",
//                   border:
//                       OutlineInputBorder(),
//                 ),
//               ),

//               const SizedBox(height: 30),

//               SizedBox(

//                 width: double.infinity,

//                 height: 50,

//                 child: ElevatedButton(

//                   onPressed:
//                       loading ? null : login,

//                   child: loading
//                       ? const CircularProgressIndicator()
//                       : const Text(
//                           "INGRESAR",
//                         ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../../config/api_config.dart';

import '../admin/admin_home.dart';
import '../cliente_home/cliente_home.dart';
import '../secretaria/dashboard_secretaria.dart';
import 'registro_cliente_screen.dart';
import 'recuperar_password_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();

  bool loading = false;
  bool ocultarPassword = true;

  Future<void> login() async {
    if (usernameController.text.trim().isEmpty ||
        passwordController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Ingrese usuario y contraseña")),
      );
      return;
    }

    setState(() => loading = true);

    try {
      final response = await http.post(
        Uri.parse("${ApiConfig.baseUrl}/auth/login.php"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "username": usernameController.text.trim(),
          "password": passwordController.text.trim(),
        }),
      );

      final data = jsonDecode(response.body);

      setState(() => loading = false);

      if (data["success"] == true) {
        final usuario = data["usuario"];
        final rol = usuario["rol"].toString();

        if (rol == "Administrador") {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => AdminHome(usuario: usuario),
            ),
          );
        } else if (rol == "Cliente") {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => ClienteHome(usuario: usuario),
            ),
          );
        } else {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => DashboardSecretaria(usuario: usuario),
            ),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              data["message"] ?? "Usuario o contraseña incorrectos",
            ),
          ),
        );
      }
    } catch (e) {
      setState(() => loading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error de conexión: $e")),
      );
    }
  }

  void irRegistro() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const RegistroClienteScreen(),
      ),
    );
  }

  void irRecuperarPassword() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const RecuperarPasswordScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xff0f172a),
      body: Center(
        child: Container(
          width: 430,
          padding: const EdgeInsets.all(34),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.18),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircleAvatar(
                  radius: 46,
                  backgroundColor: Colors.orange,
                  child: Icon(
                    Icons.directions_car,
                    color: Colors.white,
                    size: 42,
                  ),
                ),

                const SizedBox(height: 18),

                const Text(
                  "TALLER MECÁNICO",
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 6),

                const Text(
                  "Ingreso al sistema",
                  style: TextStyle(
                    color: Colors.black54,
                    fontSize: 15,
                  ),
                ),

                const SizedBox(height: 30),

                TextField(
                  controller: usernameController,
                  decoration: const InputDecoration(
                    labelText: "Usuario",
                    prefixIcon: Icon(Icons.person),
                    border: OutlineInputBorder(),
                  ),
                ),

                const SizedBox(height: 18),

                TextField(
                  controller: passwordController,
                  obscureText: ocultarPassword,
                  decoration: InputDecoration(
                    labelText: "Contraseña",
                    prefixIcon: const Icon(Icons.lock),
                    border: const OutlineInputBorder(),
                    suffixIcon: IconButton(
                      icon: Icon(
                        ocultarPassword
                            ? Icons.visibility
                            : Icons.visibility_off,
                      ),
                      onPressed: () {
                        setState(() {
                          ocultarPassword = !ocultarPassword;
                        });
                      },
                    ),
                  ),
                  onSubmitted: (_) => login(),
                ),

                const SizedBox(height: 10),

                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: irRecuperarPassword,
                    child: const Text("¿Olvidaste tu contraseña?"),
                  ),
                ),

                const SizedBox(height: 18),

                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: loading ? null : login,
                    child: loading
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              strokeWidth: 3,
                              color: Colors.white,
                            ),
                          )
                        : const Text(
                            "INGRESAR",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),

                const SizedBox(height: 12),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text("¿No tienes cuenta?"),
                    TextButton(
                      onPressed: irRegistro,
                      child: const Text(
                        "Crear cuenta",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}