import 'package:flutter/material.dart';
import '../../models/usuario_model.dart';

class DashboardSecretaria extends StatelessWidget {

  final UsuarioModel usuario;

  const DashboardSecretaria({
    super.key,
    required this.usuario,
  });

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title: const Text("Secretaria"),
      ),

      body: Center(
        child: Text(
          "Bienvenida SECRETARIA ${usuario.nombre}",
          style: const TextStyle(fontSize: 24),
        ),
      ),

    );
  }
}