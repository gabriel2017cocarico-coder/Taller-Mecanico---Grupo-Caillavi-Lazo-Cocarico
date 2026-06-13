import 'package:flutter/material.dart';

import '../../widgets/sidebar_admin.dart';

import '../login/login_screen.dart';

import '../cliente/clientes_screen.dart';
import '../vehiculos/vehiculos_screen.dart';
import '../mecanicos/mecanicos_screen.dart';
import '../servicios/servicios_screen.dart';
import '../reservas/reservas_screen.dart';
import '../mantenimientos/mantenimientos_screen.dart';
import '../repuestos/repuestos_screen.dart';
import '../herramientas/herramientas_screen.dart';
import '../pagos/pagos_screen.dart';
import '../recibos/recibos_screen.dart';
import '../historial/historial_screen.dart';
import '../notificaciones/notificaciones_screen.dart';
import '../especialidades/especialidades_screen.dart';
import '../usuarios/usuarios_screen.dart';
import '../configuracion/configuracion_screen.dart';
import '../trabajos/trabajos_screen.dart';
import '../dashboard/analisis_datos_screen.dart';

import 'admin_dashboard.dart';

class AdminHome extends StatefulWidget {
  final Map usuario;

  const AdminHome({
    super.key,
    required this.usuario,
  });

  @override
  State<AdminHome> createState() => _AdminHomeState();
}

class _AdminHomeState extends State<AdminHome> {
  int selectedIndex = 0;

  Widget getPantalla() {
    switch (selectedIndex) {
      case 0:
        return DashboardAdmin(usuario: widget.usuario);
      case 1:
        return const ClientesScreen();
      case 2:
        return const VehiculosScreen();
      case 3:
        return const MecanicosScreen();
      case 4:
        return const ServiciosScreen();
      case 5:
        return const ReservasScreen();
      case 6:
        return const MantenimientosScreen();
      case 7:
        return const RepuestosScreen();
      case 8:
        return const HerramientasScreen();
      case 9:
        return const PagosScreen();
      case 10:
        return const RecibosScreen();
      case 11:
        return const HistorialScreen();
      case 12:
        return const NotificacionesScreen();
      case 13:
        return const EspecialidadesScreen();
      case 14:
        return const UsuariosScreen();
      case 15:
        return const ConfiguracionScreen();
      case 16:
        return const TrabajosScreen();
      case 17:
       return const AnalisisDatosScreen();
      default:
        return DashboardAdmin(usuario: widget.usuario);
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
          SidebarAdmin(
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
          Expanded(
            child: getPantalla(),
          ),
        ],
      ),
    );
  }
}