import 'package:flutter/material.dart';

class SidebarCliente extends StatelessWidget {
  final int indexSeleccionado;
  final Function(int) onMenuSelected;

  const SidebarCliente({
    super.key,
    required this.indexSeleccionado,
    required this.onMenuSelected,
  });

  Widget item(int index, IconData icono, String texto) {
    final activo = indexSeleccionado == index;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: activo ? const Color(0xff65451f) : Colors.transparent,
        borderRadius: BorderRadius.circular(14),
      ),
      child: ListTile(
        leading: Icon(
          icono,
          color: activo ? Colors.orange : Colors.white,
        ),
        title: Text(
          texto,
          style: TextStyle(
            color: activo ? Colors.orange : Colors.white,
            fontWeight: activo ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        onTap: () => onMenuSelected(index),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 260,
      color: const Color(0xff0f172a),
      child: Column(
        children: [
          const SizedBox(height: 28),
          const CircleAvatar(
            radius: 45,
            backgroundColor: Colors.orange,
            child: Icon(Icons.directions_car, size: 42, color: Colors.white),
          ),
          const SizedBox(height: 18),
          const Text(
            "TALLER MECÁNICO",
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 25),

          item(0, Icons.dashboard, "Inicio"),
          item(1, Icons.directions_car, "Mis Vehículos"),
          item(2, Icons.calendar_month, "Mis Reservas"),
          item(3, Icons.build, "Mis Mantenimientos"),
          item(4, Icons.receipt_long, "Mis Recibos"),
          item(5, Icons.notifications, "Notificaciones"),

          const Spacer(),
          const Divider(color: Colors.white24),

          ListTile(
            leading: const Icon(Icons.logout, color: Colors.white),
            title: const Text(
              "Cerrar Sesión",
              style: TextStyle(color: Colors.white),
            ),
            onTap: () => onMenuSelected(99),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}