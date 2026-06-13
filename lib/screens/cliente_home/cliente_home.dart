import 'package:flutter/material.dart';

import '../../widgets/sidebar_cliente.dart';
import '../login/login_screen.dart';

import '../cliente_panel/dashboard_cliente.dart';
import '../cliente_panel/mis_vehiculos_cliente.dart';
import '../cliente_panel/mis_reservas_cliente.dart';
import '../cliente_panel/mis_mantenimientos_cliente.dart';
import '../cliente_panel/mis_recibos_cliente.dart';
import '../cliente_panel/notificaciones_cliente.dart';

class ClienteHome extends StatefulWidget {
  final Map usuario;

  const ClienteHome({
    super.key,
    required this.usuario,
  });

  @override
  State<ClienteHome> createState() => _ClienteHomeState();
}

class _ClienteHomeState extends State<ClienteHome> {
  int selectedIndex = 0;

  Widget pantalla() {
    switch (selectedIndex) {
      case 0:
        return DashboardCliente(usuario: widget.usuario);
      case 1:
        return MisVehiculosCliente(usuario: widget.usuario);
      case 2:
        return MisReservasCliente(usuario: widget.usuario);
      case 3:
        return MisMantenimientosCliente(usuario: widget.usuario);
      case 4:
        return MisRecibosCliente(usuario: widget.usuario);
      case 5:
        return NotificacionesCliente(usuario: widget.usuario);
      default:
        return DashboardCliente(usuario: widget.usuario);
    }
  }

  void cerrarSesion() {
  Navigator.of(context).pushAndRemoveUntil(
    MaterialPageRoute(
      builder: (_) => const LoginScreen(),
    ),
    (route) => false,
  );
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          SidebarCliente(
            indexSeleccionado: selectedIndex,
            onMenuSelected: (index) {
              if (index == 99) {
                cerrarSesion();
              } else {
                setState(() {
                  selectedIndex = index;
                });
              }
            },
          ),
          Expanded(child: pantalla()),
        ],
      ),
    );
  }
}