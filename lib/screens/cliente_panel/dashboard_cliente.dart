import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../config/api_config.dart';

class DashboardCliente extends StatefulWidget {
  final Map usuario;

  const DashboardCliente({
    super.key,
    required this.usuario,
  });

  @override
  State<DashboardCliente> createState() => _DashboardClienteState();
}

class _DashboardClienteState extends State<DashboardCliente> {
  bool loading = true;
  Map data = {};

  int get idPersona => int.parse(widget.usuario["idPersona"].toString());

  @override
  void initState() {
    super.initState();
    cargarDashboard();
  }

  Future<void> cargarDashboard() async {
    setState(() => loading = true);

    final response = await http.get(
      Uri.parse(
        "${ApiConfig.baseUrl}/cliente/dashboard_cliente.php?idPersona=$idPersona",
      ),
    );

    final json = jsonDecode(response.body);

    if (json["success"] == true) {
      data = json;
    }

    setState(() => loading = false);
  }

  String dinero(dynamic valor) {
    final n = double.tryParse(valor.toString()) ?? 0;
    return "Bs. ${n.toStringAsFixed(2)}";
  }

  BoxDecoration caja() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: const Color(0xffdbe3ef)),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.04),
          blurRadius: 12,
          offset: const Offset(0, 5),
        ),
      ],
    );
  }

  Widget tarjeta(String titulo, String valor, IconData icono, Color color) {
    return Container(
      height: 110,
      padding: const EdgeInsets.all(16),
      decoration: caja(),
      child: Row(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: color.withOpacity(0.15),
            child: Icon(icono, color: color, size: 28),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              "$valor\n$titulo",
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                height: 1.4,
                fontSize: 15,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget panel(String titulo, Widget child) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: caja(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            titulo,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const Divider(height: 25),
          child,
        ],
      ),
    );
  }

  Widget ultimasReservas() {
    final reservas = data["ultimasReservas"] ?? [];

    if (reservas.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(25),
        child: Center(child: Text("No tienes reservas")),
      );
    }

    return Column(
      children: reservas.map<Widget>((r) {
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            color: const Color(0xfff8fafc),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              const Icon(Icons.calendar_month, color: Colors.blue),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  "${r["numeroTicket"]} - ${r["placa"]}",
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text(
                r["estado"].toString(),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget ultimosMantenimientos() {
    final mantenimientos = data["ultimosMantenimientos"] ?? [];

    if (mantenimientos.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(25),
        child: Center(child: Text("No tienes mantenimientos")),
      );
    }

    return Column(
      children: mantenimientos.map<Widget>((m) {
        final progreso = int.tryParse(m["progreso"].toString()) ?? 0;

        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            color: const Color(0xfff8fafc),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              const Icon(Icons.build, color: Colors.orange),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  "${m["placa"]} - ${m["tipoMantenimiento"]}",
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              SizedBox(
                width: 120,
                child: LinearProgressIndicator(
                  value: progreso / 100,
                  minHeight: 9,
                ),
              ),
              const SizedBox(width: 8),
              Text("$progreso%"),
            ],
          ),
        );
      }).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final nombre = widget.usuario["nombres"] ??
        widget.usuario["username"] ??
        "Cliente";

    return Container(
      color: const Color(0xfff1f5f9),
      child: loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(28, 18, 28, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Bienvenido, $nombre",
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    "Panel del cliente para consultar vehículos, reservas, mantenimientos, pagos y notificaciones.",
                    style: TextStyle(fontSize: 17, color: Colors.black54),
                  ),
                  const SizedBox(height: 22),

                  GridView.count(
                    crossAxisCount: 4,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                    childAspectRatio: 2.8,
                    children: [
                      tarjeta(
                        "Vehículos registrados",
                        "${data["vehiculos"] ?? 0}",
                        Icons.directions_car,
                        Colors.orange,
                      ),
                      tarjeta(
                        "Reservas realizadas",
                        "${data["reservas"] ?? 0}",
                        Icons.calendar_month,
                        Colors.blue,
                      ),
                      tarjeta(
                        "Reservas pendientes",
                        "${data["reservasPendientes"] ?? 0}",
                        Icons.hourglass_bottom,
                        Colors.amber,
                      ),
                      tarjeta(
                        "Mantenimientos activos",
                        "${data["mantenimientosActivos"] ?? 0}",
                        Icons.build,
                        Colors.purple,
                      ),
                      tarjeta(
                        "Recibos emitidos",
                        "${data["recibos"] ?? 0}",
                        Icons.receipt_long,
                        Colors.teal,
                      ),
                      tarjeta(
                        "Total pagado",
                        dinero(data["pagado"] ?? 0),
                        Icons.payments,
                        Colors.green,
                      ),
                      tarjeta(
                        "Notificaciones nuevas",
                        "${data["notificaciones"] ?? 0}",
                        Icons.notifications,
                        Colors.red,
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: panel(
                          "Últimas Reservas",
                          ultimasReservas(),
                        ),
                      ),
                      const SizedBox(width: 18),
                      Expanded(
                        child: panel(
                          "Últimos Mantenimientos",
                          ultimosMantenimientos(),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
    );
  }
}