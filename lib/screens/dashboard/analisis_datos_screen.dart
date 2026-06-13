import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../config/api_config.dart';

class AnalisisDatosScreen extends StatefulWidget {
  const AnalisisDatosScreen({super.key});

  @override
  State<AnalisisDatosScreen> createState() => _AnalisisDatosScreenState();
}

class _AnalisisDatosScreenState extends State<AnalisisDatosScreen> {
  bool loading = true;
  Map data = {};

  DateTime inicio = DateTime(DateTime.now().year, DateTime.now().month, 1);
  DateTime fin = DateTime.now();

  final buscarController = TextEditingController();

  @override
  void initState() {
    super.initState();
    cargarDatos();
  }

  String fechaSql(DateTime f) {
    return "${f.year.toString().padLeft(4, '0')}-"
        "${f.month.toString().padLeft(2, '0')}-"
        "${f.day.toString().padLeft(2, '0')}";
  }

  String dinero(dynamic v) {
    final n = double.tryParse(v.toString()) ?? 0;
    return "Bs. ${n.toStringAsFixed(2)}";
  }

  Future<void> cargarDatos() async {
    setState(() => loading = true);

    try {
      final url =
          "${ApiConfig.baseUrl}/dashboard/analisis_datos.php"
          "?inicio=${fechaSql(inicio)}"
          "&fin=${fechaSql(fin)}"
          "&buscar=${buscarController.text.trim()}";

      final response = await http.get(Uri.parse(url));
      final json = jsonDecode(response.body);

      if (json["success"] == true) {
        data = json;
      } else {
        mensaje(json["error"] ?? "Error al cargar análisis", Colors.red);
      }
    } catch (e) {
      mensaje("Error: $e", Colors.red);
    }

    setState(() => loading = false);
  }

  Future<void> seleccionarInicio() async {
    final f = await showDatePicker(
      context: context,
      initialDate: inicio,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );

    if (f != null) {
      setState(() => inicio = f);
      cargarDatos();
    }
  }

  Future<void> seleccionarFin() async {
    final f = await showDatePicker(
      context: context,
      initialDate: fin,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );

    if (f != null) {
      setState(() => fin = f);
      cargarDatos();
    }
  }

  void mensaje(String texto, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(texto), backgroundColor: color),
    );
  }

  BoxDecoration caja() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.06),
          blurRadius: 12,
          offset: const Offset(0, 5),
        ),
      ],
    );
  }

  Widget tarjeta(String titulo, String valor, IconData icono, Color color) {
    return Expanded(
      child: Container(
        height: 110,
        padding: const EdgeInsets.all(18),
        decoration: caja(),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: color.withOpacity(0.15),
              child: Icon(icono, color: color),
            ),
            const SizedBox(width: 14),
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

  Widget panel(String titulo, Widget child) {
    return Container(
      padding: const EdgeInsets.all(20),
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

  Widget graficoBarras(List datos, String etiqueta, String valorCampo) {
    if (datos.isEmpty) {
      return const SizedBox(
        height: 230,
        child: Center(child: Text("Sin datos")),
      );
    }

    double maximo = 1;

    for (final d in datos) {
      final v = double.tryParse(d[valorCampo].toString()) ?? 0;
      if (v > maximo) maximo = v;
    }

    return SizedBox(
      height: 240,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: datos.map<Widget>((d) {
          final v = double.tryParse(d[valorCampo].toString()) ?? 0;
          final alto = v == 0 ? 8.0 : (v / maximo) * 150;

          return Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  v.toStringAsFixed(0),
                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                Container(
                  height: alto.clamp(8, 150),
                  width: 34,
                  decoration: BoxDecoration(
                    color: const Color(0xff1e293b),
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  d[etiqueta].toString(),
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 11),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget tablaPagos() {
    final pagos = data["detallePagos"] ?? [];

    if (pagos.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(35),
        child: Center(child: Text("No hay pagos en el rango seleccionado")),
      );
    }

    return DataTable(
      columns: const [
        DataColumn(label: Text("Fecha")),
        DataColumn(label: Text("Cliente")),
        DataColumn(label: Text("Placa")),
        DataColumn(label: Text("Método")),
        DataColumn(label: Text("Monto")),
      ],
      rows: pagos.map<DataRow>((p) {
        return DataRow(
          cells: [
            DataCell(Text(p["fechaPago"].toString())),
            DataCell(Text("${p["nombres"]} ${p["apellidoPaterno"]}")),
            DataCell(Text(p["placa"].toString())),
            DataCell(Text(p["tipoPago"].toString())),
            DataCell(Text(dinero(p["monto"]))),
          ],
        );
      }).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final kpis = data["kpis"] ?? {};
    final ingresosMes = data["ingresosMes"] ?? [];
    final pagosTipo = data["pagosTipo"] ?? [];
    final repuestosUsados = data["repuestosUsados"] ?? [];

    return Container(
      color: const Color(0xffeef3f8),
      child: loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(28, 18, 28, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Análisis de Datos",
                    style: TextStyle(fontSize: 31, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    "KPIs, filtros dinámicos, búsqueda avanzada y visualización de información del taller.",
                    style: TextStyle(color: Colors.black54),
                  ),
                  const SizedBox(height: 20),

                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: caja(),
                    child: Row(
                      children: [
                        OutlinedButton.icon(
                          onPressed: seleccionarInicio,
                          icon: const Icon(Icons.calendar_month),
                          label: Text("Inicio: ${fechaSql(inicio)}"),
                        ),
                        const SizedBox(width: 10),
                        OutlinedButton.icon(
                          onPressed: seleccionarFin,
                          icon: const Icon(Icons.calendar_today),
                          label: Text("Fin: ${fechaSql(fin)}"),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: TextField(
                            controller: buscarController,
                            decoration: const InputDecoration(
                              labelText: "Buscar cliente, placa o método de pago",
                              prefixIcon: Icon(Icons.search),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        ElevatedButton.icon(
                          onPressed: cargarDatos,
                          icon: const Icon(Icons.filter_alt),
                          label: const Text("Filtrar"),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  Row(
                    children: [
                      tarjeta(
                        "Ingresos",
                        dinero(kpis["ingresos"] ?? 0),
                        Icons.payments,
                        Colors.green,
                      ),
                      const SizedBox(width: 14),
                      tarjeta(
                        "Pagos",
                        "${kpis["pagos"] ?? 0}",
                        Icons.receipt_long,
                        Colors.blue,
                      ),
                      const SizedBox(width: 14),
                      tarjeta(
                        "Vehículos atendidos",
                        "${kpis["vehiculosAtendidos"] ?? 0}",
                        Icons.directions_car,
                        Colors.orange,
                      ),
                      const SizedBox(width: 14),
                      tarjeta(
                        "Mantenimientos",
                        "${kpis["mantenimientos"] ?? 0}",
                        Icons.build,
                        Colors.purple,
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: panel(
                          "Ingresos por mes",
                          graficoBarras(ingresosMes, "mes", "total"),
                        ),
                      ),
                      const SizedBox(width: 18),
                      Expanded(
                        child: panel(
                          "Ingresos por método de pago",
                          graficoBarras(pagosTipo, "tipoPago", "total"),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: panel(
                          "Repuestos más usados",
                          graficoBarras(repuestosUsados, "nombre", "cantidad"),
                        ),
                      ),
                      const SizedBox(width: 18),
                      Expanded(
                        child: panel(
                          "Detalle de pagos filtrados",
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: tablaPagos(),
                          ),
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