// import 'package:flutter/material.dart';

// class SidebarAdmin extends StatefulWidget {
//   final Function(int) onMenuSelected;
//   final int indexSeleccionado;

//   const SidebarAdmin({
//     super.key,
//     required this.onMenuSelected,
//     required this.indexSeleccionado,
//   });

//   @override
//   State<SidebarAdmin> createState() => _SidebarAdminState();
// }

// class _SidebarAdminState extends State<SidebarAdmin> {
//   final ScrollController scrollController = ScrollController();

//   Widget itemMenu(String titulo, IconData icono, int index) {
//     final activo = widget.indexSeleccionado == index;

//     return Container(
//       margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
//       decoration: BoxDecoration(
//         color: activo ? Colors.orange.withOpacity(0.30) : Colors.transparent,
//         borderRadius: BorderRadius.circular(10),
//       ),
//       child: ListTile(
//         dense: true,
//         leading: Icon(icono, color: activo ? Colors.orange : Colors.white),
//         title: Text(
//           titulo,
//           style: TextStyle(
//             color: activo ? Colors.orange : Colors.white,
//             fontWeight: activo ? FontWeight.bold : FontWeight.normal,
//           ),
//         ),
//         onTap: () => widget.onMenuSelected(index),
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       width: 250,
//       color: const Color(0xff0f172a),
//       child: Column(
//         children: [
//           const SizedBox(height: 15),
//           const CircleAvatar(
//             radius: 28,
//             backgroundColor: Colors.orange,
//             child: Icon(Icons.car_repair, color: Colors.white, size: 28),
//           ),
//           const SizedBox(height: 10),
//           const Text(
//             "TALLER MECÁNICO",
//             style: TextStyle(
//               color: Colors.white,
//               fontSize: 18,
//               fontWeight: FontWeight.bold,
//             ),
//           ),
//           const SizedBox(height: 12),

//           Expanded(
//             child: Scrollbar(
//               controller: scrollController,
//               thumbVisibility: true,
//               child: ListView(
//                 controller: scrollController,
//                 children: [
//                   itemMenu("Dashboard", Icons.dashboard, 0),
//                   itemMenu("Clientes", Icons.people, 1),
//                   itemMenu("Vehículos", Icons.car_repair, 2),
//                   itemMenu("Mecánicos", Icons.engineering, 3),
//                   itemMenu("Servicios", Icons.miscellaneous_services, 4),
//                   itemMenu("Reservas", Icons.calendar_month, 5),
//                   itemMenu("Mantenimientos", Icons.build, 6),
//                   itemMenu("Trabajos", Icons.assignment, 16),
//                   itemMenu("Repuestos", Icons.settings, 7),
//                   itemMenu("Herramientas", Icons.handyman, 8),
//                   itemMenu("Pagos", Icons.payments, 9),
//                   itemMenu("Recibos", Icons.receipt, 10),
//                   itemMenu("Historial", Icons.history, 11),
//                   itemMenu("Notificaciones", Icons.notifications, 12),
//                   itemMenu("Especialidades", Icons.school, 13),
//                   itemMenu("Usuarios", Icons.person, 14),
//                   itemMenu("Configuración", Icons.settings_applications, 15),
//                 ],
//               ),
//             ),
//           ),

//           const Divider(color: Colors.white24),
//           itemMenu("Cerrar Sesión", Icons.logout, 99),
//           const SizedBox(height: 8),
//         ],
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';

class SidebarAdmin extends StatefulWidget {
  final Function(int) onMenuSelected;
  final int indexSeleccionado;

  const SidebarAdmin({
    super.key,
    required this.onMenuSelected,
    required this.indexSeleccionado,
  });

  @override
  State<SidebarAdmin> createState() => _SidebarAdminState();
}

class _SidebarAdminState extends State<SidebarAdmin> {
  final ScrollController scrollController = ScrollController();

  Widget itemMenu(String titulo, IconData icono, int index) {
    final activo = widget.indexSeleccionado == index;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: activo ? Colors.orange.withOpacity(0.30) : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
      ),
      child: ListTile(
        dense: true,
        leading: Icon(icono, color: activo ? Colors.orange : Colors.white),
        title: Text(
          titulo,
          style: TextStyle(
            color: activo ? Colors.orange : Colors.white,
            fontWeight: activo ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        onTap: () => widget.onMenuSelected(index),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 250,
      color: const Color(0xff0f172a),
      child: Column(
        children: [
          const SizedBox(height: 15),
          const CircleAvatar(
            radius: 32,
            backgroundColor: Colors.orange,
            child: Icon(Icons.car_repair, color: Colors.white, size: 32),
          ),
          const SizedBox(height: 10),
          const Text(
            "TALLER MECÁNICO",
            style: TextStyle(
              color: Colors.white,
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),

          Expanded(
            child: Scrollbar(
              controller: scrollController,
              thumbVisibility: true,
              child: ListView(
                controller: scrollController,
                children: [
                  itemMenu("Dashboard", Icons.dashboard, 0),
                  itemMenu("Análisis de Datos", Icons.analytics, 17),
                  itemMenu("Clientes", Icons.people, 1),
                  itemMenu("Vehículos", Icons.car_repair, 2),
                  itemMenu("Mecánicos", Icons.engineering, 3),
                  itemMenu("Servicios", Icons.miscellaneous_services, 4),
                  itemMenu("Reservas", Icons.calendar_month, 5),
                  itemMenu("Mantenimientos", Icons.build, 6),
                  itemMenu("Trabajos", Icons.assignment, 16),
                  itemMenu("Repuestos", Icons.settings, 7),
                  itemMenu("Herramientas", Icons.handyman, 8),
                  itemMenu("Pagos", Icons.payments, 9),
                  itemMenu("Recibos", Icons.receipt_long, 10),
                  itemMenu("Historial", Icons.history, 11),
                  itemMenu("Notificaciones", Icons.notifications, 12),
                  itemMenu("Especialidades", Icons.school, 13),
                  itemMenu("Usuarios", Icons.person, 14),
                  itemMenu("Configuración", Icons.settings_applications, 15),
                ],
              ),
            ),
          ),

          const Divider(color: Colors.white24),
          itemMenu("Cerrar Sesión", Icons.logout, 99),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}