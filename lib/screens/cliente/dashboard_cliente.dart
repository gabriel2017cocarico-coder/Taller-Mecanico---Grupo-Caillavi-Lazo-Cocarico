import 'package:flutter/material.dart';
import '../../models/usuario_model.dart';

class DashboardCliente extends StatelessWidget {

  final UsuarioModel usuario;

  const DashboardCliente({
    super.key,
    required this.usuario,
  });

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title: const Text("Cliente"),
      ),

      body: Center(
        child: Text(
          "Bienvenido CLIENTE ${usuario.nombre}",
          style: const TextStyle(fontSize: 24),
        ),
      ),

    );
  }
}