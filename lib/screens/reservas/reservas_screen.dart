import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../config/api_config.dart';

class ReservasScreen extends StatefulWidget {
  const ReservasScreen({super.key});

  @override
  State<ReservasScreen> createState() => _ReservasScreenState();
}

class _ReservasScreenState extends State<ReservasScreen> {
  List reservas = [];
  List reservasFiltradas = [];
  List vehiculos = [];

  bool loading = true;
  bool vistaCalendario = false;

  int? idVehiculoSeleccionado;
  String prioridad = "Media";

  final buscarController = TextEditingController();
  final fechaController = TextEditingController();
  final horaController = TextEditingController();
  final motivoController = TextEditingController();

  @override
  void initState() {
    super.initState();
    cargarTodo();
  }

  Future<void> cargarTodo() async {
    setState(() => loading = true);
    await cargarReservas();
    await cargarVehiculos();
    setState(() => loading = false);
  }

  Future<void> cargarReservas() async {
    final response = await http.get(
      Uri.parse("${ApiConfig.baseUrl}/reservas/listar_reservas.php"),
    );

    final data = jsonDecode(response.body);

    if (data is List) {
      reservas = data;
      reservasFiltradas = data;
    } else {
      reservas = [];
      reservasFiltradas = [];
    }
  }

  Future<void> cargarVehiculos() async {
    final response = await http.get(
      Uri.parse("${ApiConfig.baseUrl}/reservas/datos_formulario.php"),
    );

    final data = jsonDecode(response.body);

    if (data["success"] == true) {
      vehiculos = data["vehiculos"];
    }
  }

  void buscarReserva() {
    final texto = buscarController.text.toLowerCase();

    setState(() {
      reservasFiltradas = reservas.where((r) {
        final cliente =
            "${r["nombres"]} ${r["apellidoPaterno"]}".toLowerCase();
        final placa = r["placa"].toString().toLowerCase();
        final estado = r["estado"].toString().toLowerCase();

        return cliente.contains(texto) ||
            placa.contains(texto) ||
            estado.contains(texto);
      }).toList();
    });
  }

  void limpiarBusqueda() {
    buscarController.clear();
    setState(() {
      reservasFiltradas = reservas;
    });
  }

  Future<void> crearReserva() async {
    if (idVehiculoSeleccionado == null ||
        fechaController.text.isEmpty ||
        horaController.text.isEmpty ||
        motivoController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Complete todos los datos")),
      );
      return;
    }

    final fechaHora =
        "${fechaController.text.trim()} ${horaController.text.trim()}:00";

    final response = await http.post(
      Uri.parse("${ApiConfig.baseUrl}/reservas/crear_reserva.php"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "idVehiculo": idVehiculoSeleccionado,
        "fechaReserva": fechaHora,
        "motivoConsulta": motivoController.text.trim(),
        "prioridad": prioridad,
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

  Future<void> cambiarEstado(int idReserva, String estado) async {
    final response = await http.post(
      Uri.parse("${ApiConfig.baseUrl}/reservas/actualizar_estado.php"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "idReserva": idReserva,
        "estado": estado,
      }),
    );

    final data = jsonDecode(response.body);

    if (data["success"] == true) {
      await cargarTodo();
    }
  }
  Future<void> confirmarReserva(int idReserva) async {
  final response = await http.post(
    Uri.parse("${ApiConfig.baseUrl}/reservas/confirmar_reserva.php"),
    headers: {"Content-Type": "application/json"},
    body: jsonEncode({
      "idReserva": idReserva,
    }),
  );

  final data = jsonDecode(response.body);

  if (data["success"] == true) {
    await cargarReservas();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Reserva confirmada y cliente notificado"),
        backgroundColor: Colors.green,
      ),
    );
  } else {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(data["error"] ?? "No se pudo confirmar"),
        backgroundColor: Colors.red,
      ),
    );
  }
}

  void modalNuevaReserva() {
    idVehiculoSeleccionado = null;
    prioridad = "Media";
    fechaController.clear();
    horaController.clear();
    motivoController.clear();

    showDialog(
      context: context,
      builder: (_) {
        return StatefulBuilder(
          builder: (contextDialog, setStateDialog) {
            return AlertDialog(
              title: const Text("Nueva Reserva"),
              content: SizedBox(
                width: 460,
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      DropdownButtonFormField<int>(
                        value: idVehiculoSeleccionado,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: "Vehículo",
                        ),
                        items: vehiculos.map<DropdownMenuItem<int>>((v) {
                          return DropdownMenuItem(
                            value: int.parse(v["idVehiculo"].toString()),
                            child: Text(
                              "${v["placa"]} - ${v["nombres"]} ${v["apellidoPaterno"]}",
                            ),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setStateDialog(() {
                            idVehiculoSeleccionado = value;
                          });
                        },
                      ),
                      TextField(
                        controller: fechaController,
                        decoration: const InputDecoration(
                          labelText: "Fecha 2026-05-27",
                        ),
                      ),
                      TextField(
                        controller: horaController,
                        decoration: const InputDecoration(
                          labelText: "Hora 09:00",
                        ),
                      ),
                      TextField(
                        controller: motivoController,
                        decoration: const InputDecoration(
                          labelText: "Motivo de consulta",
                        ),
                      ),
                      DropdownButtonFormField<String>(
                        value: prioridad,
                        decoration: const InputDecoration(
                          labelText: "Prioridad",
                        ),
                        items: const [
                          DropdownMenuItem(value: "Baja", child: Text("Baja")),
                          DropdownMenuItem(value: "Media", child: Text("Media")),
                          DropdownMenuItem(value: "Alta", child: Text("Alta")),
                          DropdownMenuItem(value: "Urgente", child: Text("Urgente")),
                        ],
                        onChanged: (value) {
                          setStateDialog(() {
                            prioridad = value!;
                          });
                        },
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
                  onPressed: crearReserva,
                  child: const Text("Guardar"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget tablaReservas() {
    return DataTable(
      columnSpacing: 28,
      headingRowHeight: 50,
      dataRowMinHeight: 55,
      dataRowMaxHeight: 62,
      columns: const [
        DataColumn(label: Text("Fecha")),
        DataColumn(label: Text("Hora")),
        DataColumn(label: Text("Cliente")),
        DataColumn(label: Text("Vehículo")),
        DataColumn(label: Text("Estado")),
        DataColumn(label: Text("Acciones")),
      ],
      rows: reservasFiltradas.map((r) {
        final fechaCompleta = r["fechaReserva"].toString();
        final fecha = fechaCompleta.substring(0, 10);
        final hora = fechaCompleta.substring(11, 16);

        return DataRow(
          cells: [
            DataCell(Text(fecha)),
            DataCell(Text(hora)),
            DataCell(Text("${r["nombres"]} ${r["apellidoPaterno"]}")),
            DataCell(Text(r["placa"].toString())),
            DataCell(Text(r["estado"].toString())),
            DataCell(
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: "Confirmar",
                    icon: const Icon(Icons.check_circle, color: Colors.green),
                    onPressed: () {
                      cambiarEstado(
                        int.parse(r["idReserva"].toString()),
                        "Confirmada",
                      );
                    },
                  ),
                  IconButton(
                    tooltip: "Cancelar",
                    icon: const Icon(Icons.cancel, color: Colors.red),
                    onPressed: () {
                      cambiarEstado(
                        int.parse(r["idReserva"].toString()),
                        "Cancelada",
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

  Widget calendarioReservas() {
    final horas = [
      "08:00",
      "09:00",
      "10:00",
      "11:00",
      "14:00",
      "15:00",
      "16:00",
      "17:00",
    ];

    final fechas = reservas
        .map((r) => r["fechaReserva"].toString().substring(0, 10))
        .toSet()
        .toList();

    return Wrap(
      spacing: 20,
      runSpacing: 20,
      children: fechas.map((fecha) {
        return Container(
          width: 300,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                fecha,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              ...horas.map((hora) {
                final reservaHora = reservas.firstWhere(
                  (r) {
                    final fr = r["fechaReserva"].toString();
                    return fr.startsWith(fecha) && fr.contains(hora);
                  },
                  orElse: () => null,
                );

                final ocupado = reservaHora != null;

                return ListTile(
                  dense: true,
                  leading: Icon(
                    ocupado ? Icons.lock : Icons.check_circle,
                    color: ocupado ? Colors.red : Colors.green,
                  ),
                  title: Text(hora),
                  trailing: ocupado
                    ? Text(
                        "${reservaHora["nombres"]} ${reservaHora["apellidoPaterno"]}",
                        style: const TextStyle(
                          color: Colors.red,
                          fontWeight: FontWeight.bold,
                        ),
                      )
                    : const Text(
                        "Disponible",
                        style: TextStyle(
                          color: Colors.green,
                        ),
                      ),
                );
              }),
            ],
          ),
        );
      }).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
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
                  "Gestión de Reservas",
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                ElevatedButton.icon(
                  onPressed: modalNuevaReserva,
                  icon: const Icon(Icons.add),
                  label: const Text("Nueva Reserva"),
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
                    selected: !vistaCalendario,
                    onSelected: (_) {
                      setState(() => vistaCalendario = false);
                    },
                  ),
                  const SizedBox(width: 10),
                  ChoiceChip(
                    label: const Text("Calendario"),
                    selected: vistaCalendario,
                    onSelected: (_) {
                      setState(() => vistaCalendario = true);
                    },
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: TextField(
                      controller: buscarController,
                      decoration: const InputDecoration(
                        labelText: "Buscar reserva por cliente, placa o estado",
                        prefixIcon: Icon(Icons.search),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton(
                    onPressed: buscarReserva,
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
                    child: vistaCalendario
                        ? calendarioReservas()
                        : Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: reservasFiltradas.isEmpty
                                ? const Center(
                                    child: Padding(
                                      padding: EdgeInsets.all(40),
                                      child: Text("No hay reservas registradas"),
                                    ),
                                  )
                                : SingleChildScrollView(
                                    scrollDirection: Axis.horizontal,
                                    child: tablaReservas(),
                                  ),
                          ),
                  ),
          ),
        ],
      ),
    );
  }
}