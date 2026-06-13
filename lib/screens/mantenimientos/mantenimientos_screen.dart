import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../config/api_config.dart';

class MantenimientosScreen extends StatefulWidget {
  const MantenimientosScreen({super.key});

  @override
  State<MantenimientosScreen> createState() => _MantenimientosScreenState();
}

class _MantenimientosScreenState extends State<MantenimientosScreen> {
  List mantenimientos = [];
  List mantenimientosFiltrados = [];
  List reservas = [];
  List estados = [];
  List mecanicos = [];

  bool loading = true;

  int vista = 0;
  int? idReservaSeleccionada;
  int? idEstadoSeleccionado;
  int? idMecanicoSeleccionado;

  String tipo = "Preventivo";
  String filtroEstado = "Todos";

  final buscarController = TextEditingController();
  final fechaController = TextEditingController();
  final diagnosticoController = TextEditingController();
  final trabajoController = TextEditingController();
  final kilometrajeController = TextEditingController();
  final costoController = TextEditingController();

  @override
  void initState() {
    super.initState();
    cargarInicial();
  }

  Future<void> cargarInicial() async {
    setState(() => loading = true);
    await cargarMantenimientos();
    await cargarDatosFormulario();
    setState(() => loading = false);
  }

  Future<void> cargarMantenimientos() async {
    final response = await http.get(
      Uri.parse("${ApiConfig.baseUrl}/mantenimientos/listar_mantenimientos.php"),
    );

    final data = jsonDecode(response.body);

    if (data is List) {
      mantenimientos = data;
      mantenimientosFiltrados = data;
    } else {
      mantenimientos = [];
      mantenimientosFiltrados = [];
    }
  }

  Future<void> cargarDatosFormulario() async {
    final response = await http.get(
      Uri.parse("${ApiConfig.baseUrl}/mantenimientos/datos_formulario.php"),
    );

    final data = jsonDecode(response.body);

    if (data["success"] == true) {
      reservas = data["reservas"];
      estados = data["estados"];
      mecanicos = data["mecanicos"];
    }
  }

  void buscar() {
    final texto = buscarController.text.toLowerCase();

    setState(() {
      mantenimientosFiltrados = mantenimientos.where((m) {
        final placa = m["placa"].toString().toLowerCase();
        final cliente =
            "${m["clienteNombre"]} ${m["clienteApellido"]}".toLowerCase();
        final estado = m["estado"].toString();

        final coincideTexto = placa.contains(texto) || cliente.contains(texto);
        final coincideEstado =
            filtroEstado == "Todos" || estado == filtroEstado;

        return coincideTexto && coincideEstado;
      }).toList();
    });
  }

  void limpiarBusqueda() {
    buscarController.clear();
    filtroEstado = "Todos";
    setState(() {
      mantenimientosFiltrados = mantenimientos;
    });
  }

  void limpiarFormulario() {
    idReservaSeleccionada = null;
    idEstadoSeleccionado = null;
    idMecanicoSeleccionado = null;
    tipo = "Preventivo";
    fechaController.clear();
    diagnosticoController.clear();
    trabajoController.clear();
    kilometrajeController.clear();
    costoController.clear();
  }

  Future<void> crearMantenimiento() async {
    if (idReservaSeleccionada == null ||
        idEstadoSeleccionado == null ||
        idMecanicoSeleccionado == null ||
        fechaController.text.isEmpty ||
        kilometrajeController.text.isEmpty ||
        costoController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Complete todos los datos")),
      );
      return;
    }

    final response = await http.post(
      Uri.parse("${ApiConfig.baseUrl}/mantenimientos/crear_mantenimiento.php"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "fechaInicio": fechaController.text.trim(),
        "tipoMantenimiento": tipo,
        "diagnostico": diagnosticoController.text.trim(),
        "descripcionTrabajo": trabajoController.text.trim(),
        "kilometraje": int.parse(kilometrajeController.text.trim()),
        "costoTotal": double.parse(costoController.text.trim()),
        "idReserva": idReservaSeleccionada,
        "idEstado": idEstadoSeleccionado,
        "idMecanicoAsignado": idMecanicoSeleccionado,
      }),
    );

    final data = jsonDecode(response.body);

    if (data["success"] == true) {
      Navigator.pop(context);
      limpiarFormulario();
      await cargarInicial();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(data["error"] ?? "No se pudo registrar")),
      );
    }
  }

  Future<void> finalizarMantenimiento(int idMantenimiento) async {
    final response = await http.post(
      Uri.parse("${ApiConfig.baseUrl}/mantenimientos/finalizar_mantenimiento.php"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "idMantenimiento": idMantenimiento,
      }),
    );

    final data = jsonDecode(response.body);

    if (data["success"] == true) {
      await cargarInicial();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Mantenimiento finalizado")),
      );
    }
  }

  void modalNuevo() {
    limpiarFormulario();

    showDialog(
      context: context,
      builder: (_) {
        return StatefulBuilder(
          builder: (contextDialog, setStateDialog) {
            return AlertDialog(
              title: const Text("Nuevo Mantenimiento"),
              content: SizedBox(
                width: 500,
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      DropdownButtonFormField<int>(
                        value: idReservaSeleccionada,
                        isExpanded: true,
                        decoration: const InputDecoration(labelText: "Reserva confirmada"),
                        items: reservas.map<DropdownMenuItem<int>>((r) {
                          return DropdownMenuItem(
                            value: int.parse(r["idReserva"].toString()),
                            child: Text(
                              "${r["numeroTicket"]} - ${r["placa"]} - ${r["nombres"]} ${r["apellidoPaterno"]}",
                            ),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setStateDialog(() => idReservaSeleccionada = value);
                        },
                      ),
                      TextField(
                        controller: fechaController,
                        decoration: const InputDecoration(labelText: "Fecha inicio 2026-05-27"),
                      ),
                      DropdownButtonFormField<String>(
                        value: tipo,
                        isExpanded: true,
                        decoration: const InputDecoration(labelText: "Tipo mantenimiento"),
                        items: const [
                          DropdownMenuItem(value: "Preventivo", child: Text("Preventivo")),
                          DropdownMenuItem(value: "Correctivo", child: Text("Correctivo")),
                        ],
                        onChanged: (value) {
                          setStateDialog(() => tipo = value!);
                        },
                      ),
                      DropdownButtonFormField<int>(
                        value: idEstadoSeleccionado,
                        isExpanded: true,
                        decoration: const InputDecoration(labelText: "Estado"),
                        items: estados.map<DropdownMenuItem<int>>((e) {
                          return DropdownMenuItem(
                            value: int.parse(e["idEstado"].toString()),
                            child: Text(e["nombre"].toString()),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setStateDialog(() => idEstadoSeleccionado = value);
                        },
                      ),
                      DropdownButtonFormField<int>(
                        value: idMecanicoSeleccionado,
                        isExpanded: true,
                        decoration: const InputDecoration(labelText: "Mecánico asignado"),
                        items: mecanicos.map<DropdownMenuItem<int>>((m) {
                          return DropdownMenuItem(
                            value: int.parse(m["idMecanico"].toString()),
                            child: Text("${m["nombres"]} ${m["apellidoPaterno"]}"),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setStateDialog(() => idMecanicoSeleccionado = value);
                        },
                      ),
                      TextField(
                        controller: kilometrajeController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: "Kilometraje"),
                      ),
                      TextField(
                        controller: costoController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: "Costo total"),
                      ),
                      TextField(
                        controller: diagnosticoController,
                        decoration: const InputDecoration(labelText: "Diagnóstico"),
                      ),
                      TextField(
                        controller: trabajoController,
                        decoration: const InputDecoration(labelText: "Descripción del trabajo"),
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
                  onPressed: crearMantenimiento,
                  child: const Text("Guardar"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget chipEstado(String estado) {
    Color color = Colors.blue;

    if (estado == "Finalizado") color = Colors.green;
    if (estado == "Pendiente") color = Colors.orange;
    if (estado == "Cancelado") color = Colors.red;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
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

  Widget tabla() {
    return DataTable(
      columnSpacing: 34,
      columns: const [
        DataColumn(label: Text("Fecha")),
        DataColumn(label: Text("Cliente")),
        DataColumn(label: Text("Vehículo")),
        DataColumn(label: Text("Tipo")),
        DataColumn(label: Text("Mecánico")),
        DataColumn(label: Text("Estado")),
        DataColumn(label: Text("Acciones")),
      ],
      rows: mantenimientosFiltrados.map((m) {
        return DataRow(
          cells: [
            DataCell(Text(m["fechaInicio"].toString())),
            DataCell(Text("${m["clienteNombre"]} ${m["clienteApellido"]}")),
            DataCell(Text(m["placa"].toString())),
            DataCell(Text(m["tipoMantenimiento"].toString())),
            DataCell(Text("${m["mecanicoNombre"]} ${m["mecanicoApellido"]}")),
            DataCell(chipEstado(m["estado"].toString())),
            DataCell(
              Row(
                children: [
                  IconButton(
                    tooltip: "Ver",
                    icon: const Icon(Icons.visibility, color: Colors.blue),
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (_) => AlertDialog(
                          title: const Text("Detalle del mantenimiento"),
                          content: Text(
                            "Ticket: ${m["numeroTicket"]}\n"
                            "Placa: ${m["placa"]}\n"
                            "Diagnóstico: ${m["diagnostico"]}\n"
                            "Trabajo: ${m["descripcionTrabajo"]}\n"
                            "Costo: Bs. ${m["costoTotal"]}",
                          ),
                        ),
                      );
                    },
                  ),
                  IconButton(
                    tooltip: "Finalizar",
                    icon: const Icon(Icons.check_circle, color: Colors.green),
                    onPressed: () {
                      finalizarMantenimiento(
                        int.parse(m["idMantenimiento"].toString()),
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

  @override
  Widget build(BuildContext context) {
    final lista = mantenimientosFiltrados.where((m) {
      if (vista == 1) return m["estado"].toString() != "Finalizado";
      if (vista == 2) return m["estado"].toString() == "Finalizado";
      return true;
    }).toList();

    mantenimientosFiltrados = lista;

    return Container(
      color: const Color(0xfff1f5f9),
      child: Column(
        children: [
          Container(
            height: 80,
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 30),
            child: Row(
              children: [
                const Text(
                  "Gestión de Mantenimientos",
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                ElevatedButton.icon(
                  onPressed: modalNuevo,
                  icon: const Icon(Icons.add),
                  label: const Text("Nuevo Mantenimiento"),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(25),
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                children: [
                  ChoiceChip(
                    label: const Text("Lista"),
                    selected: vista == 0,
                    onSelected: (_) => setState(() => vista = 0),
                  ),
                  const SizedBox(width: 10),
                  ChoiceChip(
                    label: const Text("Programados"),
                    selected: vista == 1,
                    onSelected: (_) => setState(() => vista = 1),
                  ),
                  const SizedBox(width: 10),
                  ChoiceChip(
                    label: const Text("Historial"),
                    selected: vista == 2,
                    onSelected: (_) => setState(() => vista = 2),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: TextField(
                      controller: buscarController,
                      decoration: const InputDecoration(
                        labelText: "Buscar por placa o cliente",
                        prefixIcon: Icon(Icons.search),
                      ),
                    ),
                  ),
                  const SizedBox(width: 15),
                  DropdownButton<String>(
                    value: filtroEstado,
                    items: const [
                      DropdownMenuItem(value: "Todos", child: Text("Todos")),
                      DropdownMenuItem(value: "Pendiente", child: Text("Pendiente")),
                      DropdownMenuItem(value: "En Proceso", child: Text("En Proceso")),
                      DropdownMenuItem(value: "Finalizado", child: Text("Finalizado")),
                    ],
                    onChanged: (value) {
                      setState(() => filtroEstado = value!);
                      buscar();
                    },
                  ),
                  const SizedBox(width: 15),
                  ElevatedButton(
                    onPressed: buscar,
                    child: const Text("Buscar"),
                  ),
                  const SizedBox(width: 10),
                  OutlinedButton(
                    onPressed: limpiarBusqueda,
                    child: const Text("Limpiar"),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: loading
                ? const Center(child: CircularProgressIndicator())
                : SingleChildScrollView(
                    padding: const EdgeInsets.all(25),
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: lista.isEmpty
                          ? const Center(
                              child: Padding(
                                padding: EdgeInsets.all(40),
                                child: Text("No hay mantenimientos registrados"),
                              ),
                            )
                          : SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: tabla(),
                            ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}