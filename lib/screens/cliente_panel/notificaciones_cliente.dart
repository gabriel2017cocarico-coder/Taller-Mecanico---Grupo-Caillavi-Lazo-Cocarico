import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../config/api_config.dart';

class NotificacionesCliente extends StatefulWidget {
  final Map usuario;

  const NotificacionesCliente({
    super.key,
    required this.usuario,
  });

  @override
  State<NotificacionesCliente> createState() => _NotificacionesClienteState();
}

class _NotificacionesClienteState extends State<NotificacionesCliente> {
  List notificaciones = [];
  List filtradas = [];

  bool loading = true;

  final buscarController = TextEditingController();

  int get idPersona => int.parse(widget.usuario["idPersona"].toString());

  @override
  void initState() {
    super.initState();
    cargarNotificaciones();
  }

  Future<void> cargarNotificaciones() async {
    setState(() => loading = true);

    final response = await http.get(
      Uri.parse(
        "${ApiConfig.baseUrl}/cliente/listar_mis_notificaciones.php?idPersona=$idPersona",
      ),
    );

    final data = jsonDecode(response.body);

    if (data is List) {
      notificaciones = data;
      filtradas = data;
    } else {
      notificaciones = [];
      filtradas = [];
    }

    setState(() => loading = false);
  }

  void buscar() {
    final texto = buscarController.text.toLowerCase();

    setState(() {
      filtradas = notificaciones.where((n) {
        return n["mensaje"].toString().toLowerCase().contains(texto) ||
            n["fechaEnvio"].toString().toLowerCase().contains(texto);
      }).toList();
    });
  }

  void limpiar() {
    buscarController.clear();
    setState(() => filtradas = notificaciones);
  }

  int noLeidas() {
    return notificaciones.where((n) {
      return n["leido"].toString() == "0" || n["leido"].toString() == "false";
    }).length;
  }

  Future<void> marcarLeida(int idNotificacion) async {
    await http.post(
      Uri.parse("${ApiConfig.baseUrl}/cliente/marcar_notificacion_leida.php"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "idNotificacion": idNotificacion,
      }),
    );

    await cargarNotificaciones();
  }

  Widget tarjeta(String titulo, String valor, IconData icono, Color color) {
    return Expanded(
      child: Container(
        height: 105,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xffdbe3ef)),
        ),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: color.withOpacity(0.15),
              child: Icon(icono, color: color),
            ),
            const SizedBox(width: 12),
            Text(
              "$titulo\n$valor",
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void modalDetalle(Map n) {
    final leido = n["leido"].toString() == "1" ||
        n["leido"].toString() == "true";

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Detalle de Notificación"),
        content: SizedBox(
          width: 480,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                leido ? Icons.notifications_none : Icons.notifications_active,
                size: 55,
                color: leido ? Colors.grey : Colors.orange,
              ),
              const SizedBox(height: 14),
              detalle("Fecha", n["fechaEnvio"].toString()),
              detalle("Estado", leido ? "Leída" : "No leída"),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xfff8fafc),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xffe2e8f0)),
                ),
                child: Text(n["mensaje"].toString()),
              ),
            ],
          ),
        ),
        actions: [
          if (!leido)
            ElevatedButton(
              onPressed: () async {
                Navigator.pop(context);
                await marcarLeida(
                  int.parse(n["idNotificacion"].toString()),
                );
              },
              child: const Text("Marcar como leída"),
            ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cerrar"),
          ),
        ],
      ),
    );
  }

  Widget detalle(String titulo, String valor) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          SizedBox(
            width: 100,
            child: Text(
              "$titulo:",
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(child: Text(valor)),
        ],
      ),
    );
  }

  Widget tabla() {
    return DataTable(
      columnSpacing: 32,
      columns: const [
        DataColumn(label: Text("Fecha")),
        DataColumn(label: Text("Mensaje")),
        DataColumn(label: Text("Estado")),
        DataColumn(label: Text("Acción")),
      ],
      rows: filtradas.map((n) {
        final leido = n["leido"].toString() == "1" ||
            n["leido"].toString() == "true";

        return DataRow(
          cells: [
            DataCell(Text(n["fechaEnvio"].toString())),
            DataCell(
              SizedBox(
                width: 380,
                child: Text(
                  n["mensaje"].toString(),
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: leido ? FontWeight.normal : FontWeight.bold,
                  ),
                ),
              ),
            ),
            DataCell(
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                decoration: BoxDecoration(
                  color: leido
                      ? Colors.grey.withOpacity(0.15)
                      : Colors.orange.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  leido ? "Leída" : "Nueva",
                  style: TextStyle(
                    color: leido ? Colors.grey : Colors.orange,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            DataCell(
              IconButton(
                icon: const Icon(Icons.visibility, color: Colors.blue),
                onPressed: () => modalDetalle(n),
              ),
            ),
          ],
        );
      }).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xfff1f5f9),
      child: loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(28, 18, 28, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Mis Notificaciones",
                    style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      tarjeta(
                        "Total",
                        notificaciones.length.toString(),
                        Icons.notifications,
                        Colors.blue,
                      ),
                      const SizedBox(width: 14),
                      tarjeta(
                        "No leídas",
                        noLeidas().toString(),
                        Icons.notifications_active,
                        Colors.orange,
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: buscarController,
                            decoration: const InputDecoration(
                              labelText: "Buscar notificación",
                              prefixIcon: Icon(Icons.search),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        ElevatedButton(
                          onPressed: buscar,
                          child: const Text("Buscar"),
                        ),
                        const SizedBox(width: 8),
                        OutlinedButton(
                          onPressed: limpiar,
                          child: const Text("Limpiar"),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: filtradas.isEmpty
                        ? const Padding(
                            padding: EdgeInsets.all(40),
                            child: Center(
                              child: Text("No tienes notificaciones"),
                            ),
                          )
                        : SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: tabla(),
                          ),
                  ),
                ],
              ),
            ),
    );
  }
}