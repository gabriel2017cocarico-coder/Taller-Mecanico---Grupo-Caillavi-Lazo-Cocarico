import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../config/api_config.dart';

class MisRecibosCliente extends StatefulWidget {
  final Map usuario;

  const MisRecibosCliente({
    super.key,
    required this.usuario,
  });

  @override
  State<MisRecibosCliente> createState() => _MisRecibosClienteState();
}

class _MisRecibosClienteState extends State<MisRecibosCliente> {
  List recibos = [];
  List filtrados = [];
  bool loading = true;

  final buscarController = TextEditingController();

  int get idPersona => int.parse(widget.usuario["idPersona"].toString());

  @override
  void initState() {
    super.initState();
    cargarRecibos();
  }

  Future<void> cargarRecibos() async {
    setState(() => loading = true);

    final response = await http.get(
      Uri.parse(
        "${ApiConfig.baseUrl}/cliente/listar_mis_recibos.php?idPersona=$idPersona",
      ),
    );

    final data = jsonDecode(response.body);

    if (data is List) {
      recibos = data;
      filtrados = data;
    } else {
      recibos = [];
      filtrados = [];
    }

    setState(() => loading = false);
  }

  void buscar() {
    final texto = buscarController.text.toLowerCase();

    setState(() {
      filtrados = recibos.where((r) {
        return r["numeroRecibo"].toString().toLowerCase().contains(texto) ||
            r["placa"].toString().toLowerCase().contains(texto) ||
            r["tipoPago"].toString().toLowerCase().contains(texto) ||
            r["conceptoPago"].toString().toLowerCase().contains(texto);
      }).toList();
    });
  }

  void limpiar() {
    buscarController.clear();
    setState(() => filtrados = recibos);
  }

  double totalPagado() {
    double total = 0;
    for (final r in recibos) {
      total += double.tryParse(r["total"].toString()) ?? 0;
    }
    return total;
  }

  void modalDetalle(Map r) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text("Recibo ${r["numeroRecibo"]}"),
        content: SizedBox(
          width: 560,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.receipt_long, size: 55, color: Colors.orange),
              const SizedBox(height: 8),
              detalle("Nro. recibo", r["numeroRecibo"].toString()),
              detalle("Fecha emisión", r["fechaEmision"].toString()),
              detalle("Vehículo", "${r["placa"]} - ${r["marca"]} ${r["modelo"]}"),
              detalle("Ticket", r["numeroTicket"].toString()),
              detalle("Método", r["tipoPago"].toString()),
              detalle("Concepto", r["conceptoPago"].toString()),
              detalle("Monto", "Bs. ${r["monto"]}"),
              detalle("Total", "Bs. ${r["total"]}"),
              detalle("Transacción", r["numeroTransaccion"]?.toString() ?? "No registrado"),
              detalle("Observación", r["observacion"]?.toString() ?? "Sin observación"),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cerrar")),
          ElevatedButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.print),
            label: const Text("Imprimir"),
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
            width: 135,
            child: Text("$titulo:", style: const TextStyle(fontWeight: FontWeight.bold)),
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
            Expanded(
              child: Text(
                "$titulo\n$valor",
                style: const TextStyle(fontWeight: FontWeight.bold, height: 1.4),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget tabla() {
    return DataTable(
      columnSpacing: 32,
      columns: const [
        DataColumn(label: Text("Recibo")),
        DataColumn(label: Text("Vehículo")),
        DataColumn(label: Text("Método")),
        DataColumn(label: Text("Total")),
        DataColumn(label: Text("Acción")),
      ],
      rows: filtrados.map((r) {
        return DataRow(
          cells: [
            DataCell(Text(r["numeroRecibo"].toString(), style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue))),
            DataCell(Text(r["placa"].toString())),
            DataCell(Text(r["tipoPago"].toString())),
            DataCell(Text("Bs. ${r["total"]}", style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green))),
            DataCell(
              IconButton(
                icon: const Icon(Icons.visibility, color: Colors.blue),
                onPressed: () => modalDetalle(r),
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
                  const Text("Mis Recibos", style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      tarjeta("Recibos emitidos", recibos.length.toString(), Icons.receipt_long, Colors.blue),
                      const SizedBox(width: 14),
                      tarjeta("Total pagado", "Bs. ${totalPagado().toStringAsFixed(2)}", Icons.payments, Colors.green),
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
                              labelText: "Buscar por recibo, placa, método o concepto",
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
                            child: Center(child: Text("No tienes recibos registrados")),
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