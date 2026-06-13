import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../config/api_config.dart';

class RecibosScreen extends StatefulWidget {
  const RecibosScreen({super.key});

  @override
  State<RecibosScreen> createState() => _RecibosScreenState();
}

class _RecibosScreenState extends State<RecibosScreen> {
  List recibos = [];
  List recibosFiltrados = [];
  bool loading = true;

  final buscarController = TextEditingController();

  @override
  void initState() {
    super.initState();
    cargarRecibos();
  }

  double convertir(dynamic valor) {
    return double.tryParse(valor?.toString() ?? "0") ?? 0;
  }

  Future<void> cargarRecibos() async {
    setState(() => loading = true);

    try {
      final response = await http.get(
        Uri.parse("${ApiConfig.baseUrl}/recibos/listar_recibos.php"),
      );

      final data = jsonDecode(response.body);

      if (data is List) {
        recibos = data;
        recibosFiltrados = data;
      } else {
        recibos = [];
        recibosFiltrados = [];
      }
    } catch (e) {
      recibos = [];
      recibosFiltrados = [];
    }

    setState(() => loading = false);
  }

  void buscar() {
    final texto = buscarController.text.toLowerCase();

    setState(() {
      recibosFiltrados = recibos.where((r) {
        return r["numeroRecibo"].toString().toLowerCase().contains(texto) ||
            r["placa"].toString().toLowerCase().contains(texto) ||
            "${r["nombres"]} ${r["apellidoPaterno"]}"
                .toLowerCase()
                .contains(texto) ||
            r["tipoPago"].toString().toLowerCase().contains(texto) ||
            r["numeroTicket"].toString().toLowerCase().contains(texto);
      }).toList();
    });
  }

  void limpiarBusqueda() {
    buscarController.clear();
    setState(() => recibosFiltrados = recibos);
  }

  double totalEmitido() {
    double total = 0;
    for (final r in recibos) {
      total += convertir(r["monto"]);
    }
    return total;
  }

  double totalGeneralSistema() {
    double total = 0;
    for (final r in recibos) {
      total += convertir(r["totalGeneral"]);
    }
    return total;
  }

  Widget chipEstado(String estado) {
    Color color = Colors.green;

    if (estado == "Pendiente") color = Colors.orange;
    if (estado == "Rechazado" || estado == "Anulado") color = Colors.red;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        estado,
        style: TextStyle(color: color, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget tarjetaResumen(
    String titulo,
    String valor,
    IconData icono,
    Color color,
  ) {
    return Expanded(
      child: Container(
        height: 105,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: const Color(0xffdbe3ef)),
          borderRadius: BorderRadius.circular(18),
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
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  height: 1.4,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget detalle(String titulo, String valor) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 160,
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

  Widget filaTotal(String titulo, dynamic valor, {bool fuerte = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Expanded(
            child: Text(
              titulo,
              style: TextStyle(
                fontWeight: fuerte ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
          Text(
            "Bs. ${convertir(valor).toStringAsFixed(2)}",
            style: TextStyle(
              fontWeight: fuerte ? FontWeight.bold : FontWeight.normal,
              color: fuerte ? Colors.green : Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  void modalDetalle(Map r) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.receipt_long, color: Colors.orange),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                "Recibo ${r["numeroRecibo"]}",
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        content: SizedBox(
          width: 720,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.orange.withOpacity(0.12),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.receipt_long,
                      size: 50,
                      color: Colors.orange,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                const Center(
                  child: Text(
                    "TALLER MECÁNICO",
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const Center(
                  child: Text(
                    "Comprobante de pago",
                    style: TextStyle(color: Colors.black54),
                  ),
                ),
                const Divider(height: 30),

                const Text(
                  "Datos del recibo",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                detalle("Nro. recibo", r["numeroRecibo"].toString()),
                detalle("Fecha emisión", r["fechaEmision"].toString()),
                detalle("Estado", r["estadoPago"].toString()),

                const SizedBox(height: 12),
                const Text(
                  "Datos del cliente",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                detalle("Cliente", "${r["nombres"]} ${r["apellidoPaterno"]}"),
                detalle(
                  "CI",
                  r["documentoIdentidad"]?.toString() ?? "No registrado",
                ),
                detalle(
                  "Teléfono",
                  r["telefono"]?.toString() ?? "No registrado",
                ),

                const SizedBox(height: 12),
                const Text(
                  "Datos del mantenimiento",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                detalle("Ticket", r["numeroTicket"].toString()),
                detalle("Vehículo", r["placa"].toString()),
                detalle("Concepto", r["conceptoPago"].toString()),

                const SizedBox(height: 12),
                const Text(
                  "Datos del pago",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                detalle("Método de pago", r["tipoPago"].toString()),
                detalle("Fecha pago", r["fechaPago"].toString()),
                detalle(
                  "Nro. transacción",
                  r["numeroTransaccion"]?.toString().isEmpty == true
                      ? "No registrado"
                      : r["numeroTransaccion"]?.toString() ?? "No registrado",
                ),

                const Divider(height: 30),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xfff8fafc),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xffe2e8f0)),
                  ),
                  child: Column(
                    children: [
                      filaTotal(
                        "Servicio / mano de obra",
                        r["totalMantenimiento"],
                      ),
                      filaTotal(
                        "Repuestos incluidos",
                        r["totalRepuestos"],
                      ),
                      const Divider(),
                      filaTotal(
                        "Total general",
                        r["totalGeneral"],
                        fuerte: true,
                      ),
                      filaTotal(
                        "Monto pagado en este recibo",
                        r["monto"],
                        fuerte: true,
                      ),
                      filaTotal(
                        "Total pagado acumulado",
                        r["totalPagado"],
                      ),
                      filaTotal(
                        "Saldo pendiente",
                        r["saldoPendiente"],
                        fuerte: true,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),
                Text(
                  "Observación: ${r["observacion"]?.toString().isEmpty == true ? "Sin observación" : r["observacion"]?.toString() ?? "Sin observación"}",
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cerrar"),
          ),
          ElevatedButton.icon(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text("La impresión/PDF se puede implementar después"),
                ),
              );
            },
            icon: const Icon(Icons.print),
            label: const Text("Imprimir"),
          ),
        ],
      ),
    );
  }

  Widget tablaRecibos() {
    return DataTable(
      columnSpacing: 28,
      columns: const [
        DataColumn(label: Text("Nro. Recibo")),
        DataColumn(label: Text("Cliente")),
        DataColumn(label: Text("Vehículo")),
        DataColumn(label: Text("Pagado")),
        DataColumn(label: Text("Total general")),
        DataColumn(label: Text("Saldo")),
        DataColumn(label: Text("Estado")),
        DataColumn(label: Text("Acciones")),
      ],
      rows: recibosFiltrados.map((r) {
        return DataRow(
          cells: [
            DataCell(
              Text(
                r["numeroRecibo"].toString(),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.blue,
                ),
              ),
            ),
            DataCell(
              SizedBox(
                width: 170,
                child: Text(
                  "${r["nombres"]} ${r["apellidoPaterno"]}",
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            DataCell(
              Text(
                r["placa"].toString(),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            DataCell(
              Text(
                "Bs. ${convertir(r["monto"]).toStringAsFixed(2)}",
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
            ),
            DataCell(
              Text(
                "Bs. ${convertir(r["totalGeneral"]).toStringAsFixed(2)}",
              ),
            ),
            DataCell(
              Text(
                "Bs. ${convertir(r["saldoPendiente"]).toStringAsFixed(2)}",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: convertir(r["saldoPendiente"]) > 0
                      ? Colors.orange
                      : Colors.green,
                ),
              ),
            ),
            DataCell(chipEstado(r["estadoPago"].toString())),
            DataCell(
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: "Ver detalle",
                    icon: const Icon(Icons.visibility, color: Colors.blue),
                    onPressed: () => modalDetalle(r),
                  ),
                  IconButton(
                    tooltip: "Imprimir",
                    icon: const Icon(Icons.print, color: Colors.orange),
                    onPressed: () => modalDetalle(r),
                  ),
                ],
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
              padding: const EdgeInsets.fromLTRB(28, 8, 28, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Gestión de Recibos",
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 18),

                  Row(
                    children: [
                      tarjetaResumen(
                        "Recibos emitidos",
                        recibos.length.toString(),
                        Icons.receipt_long,
                        Colors.blue,
                      ),
                      const SizedBox(width: 14),
                      tarjetaResumen(
                        "Total pagado",
                        "Bs. ${totalEmitido().toStringAsFixed(2)}",
                        Icons.payments,
                        Colors.green,
                      ),
                      const SizedBox(width: 14),
                      tarjetaResumen(
                        "Total general",
                        "Bs. ${totalGeneralSistema().toStringAsFixed(2)}",
                        Icons.summarize,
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
                              labelText:
                                  "Buscar por recibo, cliente, placa, ticket o método",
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
                          onPressed: limpiarBusqueda,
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
                    child: recibosFiltrados.isEmpty
                        ? const Padding(
                            padding: EdgeInsets.all(40),
                            child: Center(
                              child: Text("No hay recibos registrados"),
                            ),
                          )
                        : SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: tablaRecibos(),
                          ),
                  ),
                ],
              ),
            ),
    );
  }
}