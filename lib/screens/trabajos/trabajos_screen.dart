import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../config/api_config.dart';

class TrabajosScreen extends StatefulWidget {
  const TrabajosScreen({super.key});

  @override
  State<TrabajosScreen> createState() => _TrabajosScreenState();
}

class _TrabajosScreenState extends State<TrabajosScreen> {
  List trabajos = [];
  List trabajosFiltrados = [];
  List mantenimientos = [];
  List mecanicos = [];

  bool loading = true;

  int activos = 0;
  int validando = 0;
  int completados = 0;

  int? idTrabajoEditando;
  int? idMantenimiento;
  int? idMecanico;

  String estado = "Esperando";

  final buscarController = TextEditingController();
  final progresoController = TextEditingController();
  final diagnosticoController = TextEditingController();

  @override
  void initState() {
    super.initState();
    cargarTodo();
  }

  Future<void> cargarTodo() async {
    setState(() => loading = true);

    await cargarDashboard();
    await cargarTrabajos();
    await cargarDatosFormulario();

    setState(() => loading = false);
  }

  Future<void> cargarDashboard() async {
    final response = await http.get(
      Uri.parse("${ApiConfig.baseUrl}/trabajos/dashboard_trabajos.php"),
    );

    final data = jsonDecode(response.body);

    activos = int.tryParse(data["activos"].toString()) ?? 0;
    validando = int.tryParse(data["validando"].toString()) ?? 0;
    completados = int.tryParse(data["completados"].toString()) ?? 0;
  }

  Future<void> cargarTrabajos() async {
    final response = await http.get(
      Uri.parse("${ApiConfig.baseUrl}/trabajos/listar_trabajos.php"),
    );

    final data = jsonDecode(response.body);

    if (data is List) {
      trabajos = data;
      trabajosFiltrados = data;
    } else {
      trabajos = [];
      trabajosFiltrados = [];
    }
  }

  Future<void> cargarDatosFormulario() async {
    final response = await http.get(
      Uri.parse("${ApiConfig.baseUrl}/trabajos/datos_formulario.php"),
    );

    final data = jsonDecode(response.body);

    if (data["success"] == true) {
      mantenimientos = data["mantenimientos"];
      mecanicos = data["mecanicos"];
    }
  }

  void buscarTrabajo() {
    final texto = buscarController.text.toLowerCase();

    setState(() {
      trabajosFiltrados = trabajos.where((t) {
        final placa = t["placa"].toString().toLowerCase();
        final mecanico =
            "${t["mecanicoNombre"]} ${t["mecanicoApellido"]}".toLowerCase();
        final estadoTrabajo = t["estado"].toString().toLowerCase();
        final notas = t["diagnosticoNotas"]?.toString().toLowerCase() ?? "";

        return placa.contains(texto) ||
            mecanico.contains(texto) ||
            estadoTrabajo.contains(texto) ||
            notas.contains(texto);
      }).toList();
    });
  }

  void limpiarBusqueda() {
    buscarController.clear();

    setState(() {
      trabajosFiltrados = trabajos;
    });
  }

  void limpiarFormulario() {
    idTrabajoEditando = null;
    idMantenimiento = null;
    idMecanico = null;
    estado = "Esperando";
    progresoController.text = "0";
    diagnosticoController.clear();
  }

  Future<void> crearTrabajo() async {
    if (idMantenimiento == null ||
        idMecanico == null ||
        progresoController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Complete todos los datos")),
      );
      return;
    }

    final progreso = int.tryParse(progresoController.text.trim()) ?? -1;

    if (progreso < 0 || progreso > 100) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("El progreso debe estar entre 0 y 100")),
      );
      return;
    }

    final response = await http.post(
      Uri.parse("${ApiConfig.baseUrl}/trabajos/crear_trabajo.php"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "idMantenimiento": idMantenimiento,
        "idMecanico": idMecanico,
        "estado": estado,
        "progreso": progreso,
        "diagnosticoNotas": diagnosticoController.text.trim(),
      }),
    );

    final data = jsonDecode(response.body);

    if (data["success"] == true) {
      Navigator.pop(context);
      await cargarTodo();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(data["error"] ?? "No se pudo registrar")),
      );
    }
  }

  Future<void> actualizarTrabajo() async {
    final progreso = int.tryParse(progresoController.text.trim()) ?? -1;

    if (progreso < 0 || progreso > 100) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("El progreso debe estar entre 0 y 100")),
      );
      return;
    }

    final response = await http.post(
      Uri.parse("${ApiConfig.baseUrl}/trabajos/actualizar_trabajo.php"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "idTrabajo": idTrabajoEditando,
        "estado": estado,
        "progreso": progreso,
        "diagnosticoNotas": diagnosticoController.text.trim(),
      }),
    );

    final data = jsonDecode(response.body);

    if (data["success"] == true) {
      Navigator.pop(context);
      await cargarTodo();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(data["error"] ?? "No se pudo actualizar")),
      );
    }
  }

  Future<void> eliminarTrabajo(int idTrabajo) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Eliminar trabajo"),
        content: const Text("¿Está segura que desea eliminar este trabajo?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancelar"),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Eliminar"),
          ),
        ],
      ),
    );

    if (confirmar != true) return;

    final response = await http.post(
      Uri.parse("${ApiConfig.baseUrl}/trabajos/eliminar_trabajo.php"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "idTrabajo": idTrabajo,
      }),
    );

    final data = jsonDecode(response.body);

    if (data["success"] == true) {
      await cargarTodo();
    }
  }

  Future<void> finalizarTrabajo(int idTrabajo, String notas) async {
    final response = await http.post(
      Uri.parse("${ApiConfig.baseUrl}/trabajos/actualizar_trabajo.php"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "idTrabajo": idTrabajo,
        "estado": "Completado",
        "progreso": 100,
        "diagnosticoNotas": notas,
      }),
    );

    final data = jsonDecode(response.body);

    if (data["success"] == true) {
      await cargarTodo();
    }
  }

  void modalFormulario({Map? trabajo}) {
    limpiarFormulario();

    if (trabajo != null) {
      idTrabajoEditando = int.parse(trabajo["idTrabajo"].toString());
      estado = trabajo["estado"].toString();
      progresoController.text = trabajo["progreso"].toString();
      diagnosticoController.text =
          trabajo["diagnosticoNotas"]?.toString() ?? "";
    }

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (contextDialog, setStateDialog) {
          return AlertDialog(
            title: Text(
              trabajo == null ? "Registrar Trabajo" : "Actualizar Trabajo",
            ),
            content: SizedBox(
              width: 520,
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    if (trabajo == null)
                      DropdownButtonFormField<int>(
                        value: idMantenimiento,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: "Mantenimiento",
                        ),
                        items: mantenimientos.map<DropdownMenuItem<int>>((m) {
                          return DropdownMenuItem(
                            value: int.parse(m["idMantenimiento"].toString()),
                            child: Text(
                              "${m["numeroTicket"]} - ${m["placa"]} - ${m["nombres"]} ${m["apellidoPaterno"]}",
                              overflow: TextOverflow.ellipsis,
                            ),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setStateDialog(() => idMantenimiento = value);
                        },
                      ),
                    if (trabajo == null)
                      DropdownButtonFormField<int>(
                        value: idMecanico,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: "Mecánico asignado",
                        ),
                        items: mecanicos.map<DropdownMenuItem<int>>((m) {
                          return DropdownMenuItem(
                            value: int.parse(m["idMecanico"].toString()),
                            child: Text(
                              "${m["nombres"]} ${m["apellidoPaterno"]}",
                            ),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setStateDialog(() => idMecanico = value);
                        },
                      ),
                    DropdownButtonFormField<String>(
                      value: estado,
                      isExpanded: true,
                      decoration: const InputDecoration(labelText: "Estado"),
                      items: const [
                        DropdownMenuItem(
                          value: "Esperando",
                          child: Text("Esperando"),
                        ),
                        DropdownMenuItem(
                          value: "En Proceso",
                          child: Text("En Proceso"),
                        ),
                        DropdownMenuItem(
                          value: "Validando",
                          child: Text("Validando"),
                        ),
                        DropdownMenuItem(
                          value: "Completado",
                          child: Text("Completado"),
                        ),
                      ],
                      onChanged: (value) {
                        setStateDialog(() => estado = value!);
                      },
                    ),
                    TextField(
                      controller: progresoController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: "Progreso 0 - 100",
                      ),
                    ),
                    TextField(
                      controller: diagnosticoController,
                      maxLines: 4,
                      decoration: const InputDecoration(
                        labelText: "Diagnóstico / Notas",
                      ),
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(contextDialog),
                child: const Text("Cancelar"),
              ),
              ElevatedButton(
                onPressed: trabajo == null ? crearTrabajo : actualizarTrabajo,
                child: Text(trabajo == null ? "Guardar" : "Actualizar"),
              ),
            ],
          );
        },
      ),
    );
  }

  void modalDetalle(Map trabajo) {
    final progreso = int.tryParse(trabajo["progreso"].toString()) ?? 0;

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text("Detalle del trabajo #${trabajo["idTrabajo"]}"),
        content: SizedBox(
          width: 520,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                detalleItem("Vehículo", trabajo["placa"].toString()),
                detalleItem(
                  "Mecánico",
                  "${trabajo["mecanicoNombre"]} ${trabajo["mecanicoApellido"]}",
                ),
                detalleItem("Estado", trabajo["estado"].toString()),
                detalleItem("Progreso", "$progreso%"),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: progreso / 100,
                  minHeight: 12,
                ),
                const SizedBox(height: 18),
                const Text(
                  "Diagnóstico / Notas",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xfff8fafc),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xffe2e8f0)),
                  ),
                  child: Text(
                    trabajo["diagnosticoNotas"]?.toString().isEmpty == true
                        ? "Sin notas registradas"
                        : trabajo["diagnosticoNotas"]?.toString() ??
                            "Sin notas registradas",
                  ),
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
        ],
      ),
    );
  }

  Widget detalleItem(String titulo, String valor) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 115,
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

  Widget tarjetaResumen(
    String titulo,
    String valor,
    IconData icono,
    Color color,
  ) {
    return Expanded(
      child: Container(
        height: 108,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: const Color(0xffdbe3ef)),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 26,
              backgroundColor: color.withOpacity(0.15),
              child: Icon(icono, color: color),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                "$titulo\n$valor",
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  height: 1.35,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color colorEstado(String e) {
    if (e == "En Proceso") return Colors.orange;
    if (e == "Validando") return Colors.blue;
    if (e == "Completado") return Colors.green;
    if (e == "Esperando") return Colors.grey;
    return Colors.grey;
  }

  Widget estadoChip(String e) {
    final color = colorEstado(e);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        e,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget progresoWidget(int p) {
    return SizedBox(
      width: 150,
      child: Row(
        children: [
          Expanded(
            child: LinearProgressIndicator(
              value: p / 100,
              minHeight: 12,
              backgroundColor: const Color(0xffe2e8f0),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 42,
            child: Text(
              "$p%",
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget tablaTrabajos() {
    return DataTable(
      columnSpacing: 26,
      columns: const [
        DataColumn(label: Text("ID")),
        DataColumn(label: Text("Vehículo")),
        DataColumn(label: Text("Mecánico")),
        DataColumn(label: Text("Estado")),
        DataColumn(label: Text("Progreso")),
        DataColumn(label: Text("Acciones")),
      ],
      rows: trabajosFiltrados.map((t) {
        final progreso = int.tryParse(t["progreso"].toString()) ?? 0;

        return DataRow(
          cells: [
            DataCell(Text(t["idTrabajo"].toString())),
            DataCell(
              Text(
                t["placa"].toString(),
                style: const TextStyle(
                  color: Colors.blue,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            DataCell(
              SizedBox(
                width: 160,
                child: Text(
                  "${t["mecanicoNombre"]} ${t["mecanicoApellido"]}",
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            DataCell(estadoChip(t["estado"].toString())),
            DataCell(progresoWidget(progreso)),
            DataCell(
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: "Ver detalle",
                    icon: const Icon(Icons.visibility, color: Colors.blue),
                    onPressed: () => modalDetalle(t),
                  ),
                  IconButton(
                    tooltip: "Editar",
                    icon: const Icon(Icons.edit, color: Colors.orange),
                    onPressed: () => modalFormulario(trabajo: t),
                  ),
                  IconButton(
                    tooltip: "Finalizar",
                    icon: const Icon(Icons.check_circle, color: Colors.green),
                    onPressed: () {
                      finalizarTrabajo(
                        int.parse(t["idTrabajo"].toString()),
                        t["diagnosticoNotas"]?.toString() ?? "",
                      );
                    },
                  ),
                  IconButton(
                    tooltip: "Eliminar",
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () {
                      eliminarTrabajo(
                        int.parse(t["idTrabajo"].toString()),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        );
      }).toList(),
    );
  }

  Widget barraFiltro() {
    return Container(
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
                labelText: "Buscar por placa, mecánico, estado o nota",
                prefixIcon: Icon(Icons.search),
              ),
            ),
          ),
          const SizedBox(width: 12),
          ElevatedButton(
            onPressed: buscarTrabajo,
            child: const Text("Buscar"),
          ),
          const SizedBox(width: 8),
          OutlinedButton(
            onPressed: limpiarBusqueda,
            child: const Text("Limpiar"),
          ),
        ],
      ),
    );
  }

  Widget resumenTrabajos() {
    return Row(
      children: [
        tarjetaResumen(
          "Trabajos activos",
          activos.toString(),
          Icons.build,
          Colors.orange,
        ),
        const SizedBox(width: 14),
        tarjetaResumen(
          "Validaciones pendientes",
          validando.toString(),
          Icons.checklist,
          Colors.blue,
        ),
        const SizedBox(width: 14),
        tarjetaResumen(
          "Trabajos completados",
          completados.toString(),
          Icons.check_circle,
          Colors.green,
        ),
      ],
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
                  Row(
                    children: [
                      const Text(
                        "Gestión de Trabajos",
                        style: TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Spacer(),
                      ElevatedButton.icon(
                        onPressed: () => modalFormulario(),
                        icon: const Icon(Icons.add),
                        label: const Text("Registrar Trabajo"),
                      ),
                    ],
                  ),

                  const SizedBox(height: 18),

                  resumenTrabajos(),

                  const SizedBox(height: 18),

                  barraFiltro(),

                  const SizedBox(height: 18),

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: trabajosFiltrados.isEmpty
                        ? const Padding(
                            padding: EdgeInsets.all(40),
                            child: Center(
                              child: Text("No hay trabajos registrados"),
                            ),
                          )
                        : SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: tablaTrabajos(),
                          ),
                  ),
                ],
              ),
            ),
    );
  }
}