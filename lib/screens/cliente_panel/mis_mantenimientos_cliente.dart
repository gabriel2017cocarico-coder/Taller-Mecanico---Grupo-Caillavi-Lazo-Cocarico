import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../config/api_config.dart';

class MisMantenimientosCliente extends StatefulWidget {
  final Map usuario;

  const MisMantenimientosCliente({
    super.key,
    required this.usuario,
  });

  @override
  State<MisMantenimientosCliente> createState() =>
      _MisMantenimientosClienteState();
}

class _MisMantenimientosClienteState extends State<MisMantenimientosCliente> {
  List mantenimientos = [];
  List filtrados = [];
  bool loading = true;

  final buscarController = TextEditingController();

  int get idPersona => int.parse(widget.usuario["idPersona"].toString());

  @override
  void initState() {
    super.initState();
    cargarMantenimientos();
  }

  Future<void> cargarMantenimientos() async {
    setState(() => loading = true);

    final response = await http.get(
      Uri.parse(
        "${ApiConfig.baseUrl}/cliente/listar_mis_mantenimientos.php?idPersona=$idPersona",
      ),
    );

    final data = jsonDecode(response.body);

    if (data is List) {
      mantenimientos = data;
      filtrados = data;
    } else {
      mantenimientos = [];
      filtrados = [];
    }

    setState(() => loading = false);
  }

  void buscar() {
    final texto = buscarController.text.toLowerCase();

    setState(() {
      filtrados = mantenimientos.where((m) {
        return m["placa"].toString().toLowerCase().contains(texto) ||
            m["numeroTicket"].toString().toLowerCase().contains(texto) ||
            m["estado"].toString().toLowerCase().contains(texto) ||
            m["tipoMantenimiento"].toString().toLowerCase().contains(texto);
      }).toList();
    });
  }

  void limpiar() {
    buscarController.clear();
    setState(() => filtrados = mantenimientos);
  }

  Color colorEstado(String estado) {
    if (estado == "Pendiente") return Colors.orange;
    if (estado == "En Diagnóstico") return Colors.blue;
    if (estado == "En Mantenimiento") return Colors.purple;
    if (estado == "Finalizado") return Colors.green;
    if (estado == "Entregado") return Colors.teal;
    return Colors.grey;
  }

  Widget chipEstado(String estado) {
    final color = colorEstado(estado);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: color.withOpacity(0.14),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        estado,
        style: TextStyle(color: color, fontWeight: FontWeight.bold),
      ),
    );
  }

  void modalDetalle(Map m) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text("Mantenimiento ${m["numeroTicket"]}"),
        content: SizedBox(
          width: 560,
          child: SingleChildScrollView(
            child: Column(
              children: [
                detalle("Ticket", m["numeroTicket"].toString()),
                detalle("Vehículo", "${m["placa"]} - ${m["marca"]} ${m["modelo"]}"),
                detalle("Tipo", m["tipoMantenimiento"].toString()),
                detalle("Estado", m["estado"].toString()),
                detalle("Progreso", "${m["progreso"]}%"),
                LinearProgressIndicator(
                  value: (int.tryParse(m["progreso"].toString()) ?? 0) / 100,
                  minHeight: 12,
                ),
                const SizedBox(height: 12),
                detalle(
                  "Mecánico",
                  "${m["mecanicoNombre"] ?? "No asignado"} ${m["mecanicoApellido"] ?? ""}",
                ),
                detalle("Kilometraje", m["kilometraje"]?.toString() ?? ""),
                detalle("Costo", "Bs. ${m["costoTotal"]}"),
                detalle("Diagnóstico", m["diagnostico"]?.toString() ?? "Sin diagnóstico"),
                detalle("Trabajo", m["descripcionTrabajo"]?.toString() ?? "Sin descripción"),
                detalle("Recomendaciones", m["recomendaciones"]?.toString() ?? "Sin recomendaciones"),
              ],
            ),
          ),
        ),
        actions: [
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 135,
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
              style: const TextStyle(fontWeight: FontWeight.bold, height: 1.4),
            ),
          ],
        ),
      ),
    );
  }

  Widget tabla() {
    return DataTable(
      columnSpacing: 28,
      columns: const [
        DataColumn(label: Text("Ticket")),
        DataColumn(label: Text("Vehículo")),
        DataColumn(label: Text("Tipo")),
        DataColumn(label: Text("Estado")),
        DataColumn(label: Text("Progreso")),
        DataColumn(label: Text("Acción")),
      ],
      rows: filtrados.map((m) {
        final progreso = int.tryParse(m["progreso"].toString()) ?? 0;

        return DataRow(
          cells: [
            DataCell(Text(m["numeroTicket"].toString())),
            DataCell(Text(m["placa"].toString())),
            DataCell(Text(m["tipoMantenimiento"].toString())),
            DataCell(chipEstado(m["estado"].toString())),
            DataCell(
              SizedBox(
                width: 130,
                child: Row(
                  children: [
                    Expanded(
                      child: LinearProgressIndicator(
                        value: progreso / 100,
                        minHeight: 10,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text("$progreso%"),
                  ],
                ),
              ),
            ),
            DataCell(
              IconButton(
                icon: const Icon(Icons.visibility, color: Colors.blue),
                onPressed: () => modalDetalle(m),
              ),
            ),
          ],
        );
      }).toList(),
    );
  }

  int contarActivos() {
    return mantenimientos.where((m) {
      final e = m["estado"].toString();
      return e != "Finalizado" && e != "Entregado";
    }).length;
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
                    "Mis Mantenimientos",
                    style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      tarjeta("Total", mantenimientos.length.toString(), Icons.build, Colors.blue),
                      const SizedBox(width: 14),
                      tarjeta("Activos", contarActivos().toString(), Icons.timelapse, Colors.orange),
                      const SizedBox(width: 14),
                      tarjeta("Finalizados", (mantenimientos.length - contarActivos()).toString(), Icons.check_circle, Colors.green),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: buscarController,
                            decoration: const InputDecoration(
                              labelText: "Buscar por ticket, placa, estado o tipo",
                              prefixIcon: Icon(Icons.search),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        ElevatedButton(onPressed: buscar, child: const Text("Buscar")),
                        const SizedBox(width: 8),
                        OutlinedButton(onPressed: limpiar, child: const Text("Limpiar")),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
                    child: filtrados.isEmpty
                        ? const Padding(
                            padding: EdgeInsets.all(40),
                            child: Center(child: Text("No tienes mantenimientos registrados")),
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