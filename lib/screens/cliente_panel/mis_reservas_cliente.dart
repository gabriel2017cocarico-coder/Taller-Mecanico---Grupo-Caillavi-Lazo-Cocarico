import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../config/api_config.dart';

class MisReservasCliente extends StatefulWidget {
  final Map usuario;

  const MisReservasCliente({
    super.key,
    required this.usuario,
  });

  @override
  State<MisReservasCliente> createState() => _MisReservasClienteState();
}

class _MisReservasClienteState extends State<MisReservasCliente> {
  List reservas = [];
  List reservasFiltradas = [];
  List vehiculos = [];

  bool loading = true;
  bool guardando = false;

  int? idVehiculo;
  String prioridad = "Media";

  final buscarController = TextEditingController();
  final fechaController = TextEditingController();
  final horaController = TextEditingController();
  final motivoController = TextEditingController();

  int get idPersona => int.parse(widget.usuario["idPersona"].toString());

  @override
  void initState() {
    super.initState();
    _fechaActual();
    horaController.text = "09:00";
    cargarTodo();
  }

  void _fechaActual() {
    final hoy = DateTime.now();
    fechaController.text =
        "${hoy.year}-${hoy.month.toString().padLeft(2, '0')}-${hoy.day.toString().padLeft(2, '0')}";
  }

  Future<void> cargarTodo() async {
    setState(() => loading = true);
    await cargarReservas();
    await cargarVehiculos();
    setState(() => loading = false);
  }

  Future<void> cargarReservas() async {
    try {
      final response = await http.get(
        Uri.parse(
          "${ApiConfig.baseUrl}/cliente/listar_mis_reservas.php?idPersona=$idPersona",
        ),
      );

      final data = jsonDecode(response.body);

      if (data is List) {
        reservas = data;
        reservasFiltradas = data;
      } else {
        reservas = [];
        reservasFiltradas = [];
      }
    } catch (e) {
      reservas = [];
      reservasFiltradas = [];
    }
  }

  Future<void> cargarVehiculos() async {
    try {
      final response = await http.get(
        Uri.parse(
          "${ApiConfig.baseUrl}/cliente/listar_mis_vehiculos.php?idPersona=$idPersona",
        ),
      );

      final data = jsonDecode(response.body);

      if (data is List) {
        vehiculos = data;
      } else {
        vehiculos = [];
      }
    } catch (e) {
      vehiculos = [];
    }
  }

  void buscar() {
    final texto = buscarController.text.toLowerCase();

    setState(() {
      reservasFiltradas = reservas.where((r) {
        return r["numeroTicket"].toString().toLowerCase().contains(texto) ||
            r["placa"].toString().toLowerCase().contains(texto) ||
            r["estado"].toString().toLowerCase().contains(texto) ||
            r["prioridad"].toString().toLowerCase().contains(texto) ||
            r["motivoConsulta"].toString().toLowerCase().contains(texto);
      }).toList();
    });
  }

  void limpiar() {
    buscarController.clear();
    setState(() => reservasFiltradas = reservas);
  }

  void limpiarFormulario() {
    idVehiculo = null;
    prioridad = "Media";
    motivoController.clear();
    _fechaActual();
    horaController.text = "09:00";
  }

  Future<void> guardarReserva() async {
    if (guardando) return;

    if (idVehiculo == null || motivoController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Seleccione vehículo e indique el motivo"),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final fechaHora =
        "${fechaController.text.trim()} ${horaController.text.trim()}:00";

    setState(() => guardando = true);

    try {
      final response = await http.post(
        Uri.parse("${ApiConfig.baseUrl}/cliente/crear_mi_reserva.php"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "idVehiculo": idVehiculo,
          "fechaReserva": fechaHora,
          "motivoConsulta": motivoController.text.trim(),
          "prioridad": prioridad,
        }),
      );

      final data = jsonDecode(response.body);

      setState(() => guardando = false);

      if (data["success"] == true) {
        Navigator.pop(context);
        limpiarFormulario();
        await cargarTodo();

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              "Reserva solicitada correctamente. Ticket: ${data["numeroTicket"]}",
            ),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(data["error"] ?? "No se pudo registrar la reserva"),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      setState(() => guardando = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error de conexión: $e"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> seleccionarFecha() async {
    final hoy = DateTime.now();

    final fecha = await showDatePicker(
      context: context,
      initialDate: hoy,
      firstDate: hoy,
      lastDate: DateTime(hoy.year + 2),
    );

    if (fecha != null) {
      fechaController.text =
          "${fecha.year}-${fecha.month.toString().padLeft(2, '0')}-${fecha.day.toString().padLeft(2, '0')}";
    }
  }

  Future<void> seleccionarHora() async {
    final hora = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 9, minute: 0),
    );

    if (hora != null) {
      horaController.text =
          "${hora.hour.toString().padLeft(2, '0')}:${hora.minute.toString().padLeft(2, '0')}";
    }
  }

  void modalReserva() {
    limpiarFormulario();

    if (vehiculos.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Primero registre un vehículo"),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (contextDialog, setStateDialog) {
          return AlertDialog(
            title: const Row(
              children: [
                Icon(Icons.calendar_month, color: Colors.orange),
                SizedBox(width: 10),
                Text("Solicitar Reserva"),
              ],
            ),
            content: SizedBox(
              width: 540,
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    DropdownButtonFormField<int>(
                      value: idVehiculo,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: "Vehículo",
                      ),
                      items: vehiculos.map<DropdownMenuItem<int>>((v) {
                        return DropdownMenuItem(
                          value: int.parse(v["idVehiculo"].toString()),
                          child: Text(
                            "${v["placa"]} - ${v["marca"]} ${v["modelo"]}",
                          ),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setStateDialog(() => idVehiculo = value);
                      },
                    ),
                    TextField(
                      controller: fechaController,
                      readOnly: true,
                      decoration: const InputDecoration(
                        labelText: "Fecha",
                        suffixIcon: Icon(Icons.calendar_month),
                      ),
                      onTap: () async {
                        await seleccionarFecha();
                        setStateDialog(() {});
                      },
                    ),
                    TextField(
                      controller: horaController,
                      readOnly: true,
                      decoration: const InputDecoration(
                        labelText: "Hora",
                        suffixIcon: Icon(Icons.access_time),
                      ),
                      onTap: () async {
                        await seleccionarHora();
                        setStateDialog(() {});
                      },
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
                        DropdownMenuItem(
                          value: "Urgente",
                          child: Text("Urgente"),
                        ),
                      ],
                      onChanged: (value) {
                        setStateDialog(() => prioridad = value!);
                      },
                    ),
                    TextField(
                      controller: motivoController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: "Motivo de consulta",
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xfffffbeb),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xfffde68a)),
                      ),
                      child: const Text(
                        "La reserva será registrada como Pendiente hasta que el taller la confirme.",
                        style: TextStyle(
                          color: Color(0xff92400e),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: guardando ? null : () => Navigator.pop(contextDialog),
                child: const Text("Cancelar"),
              ),
              ElevatedButton.icon(
                onPressed: guardando ? null : guardarReserva,
                icon: guardando
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.check),
                label: Text(guardando ? "Guardando..." : "Confirmar Reserva"),
              ),
            ],
          );
        },
      ),
    );
  }

  void modalDetalle(Map r) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text("Reserva ${r["numeroTicket"]}"),
        content: SizedBox(
          width: 480,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircleAvatar(
                radius: 34,
                backgroundColor: Color(0xffdbeafe),
                child: Icon(
                  Icons.calendar_month,
                  color: Colors.blue,
                  size: 36,
                ),
              ),
              const SizedBox(height: 16),
              detalle("Ticket", r["numeroTicket"].toString()),
              detalle("Fecha", r["fechaReserva"].toString()),
              detalle(
                "Vehículo",
                "${r["placa"]} - ${r["marca"]} ${r["modelo"]}",
              ),
              detalle("Prioridad", r["prioridad"].toString()),
              detalle("Estado", r["estado"].toString()),
              detalle("Motivo", r["motivoConsulta"].toString()),
            ],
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
            width: 110,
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

  Widget estadoChip(String estado) {
    Color color = Colors.blue;

    if (estado == "Pendiente") color = Colors.orange;
    if (estado == "Confirmada") color = Colors.green;
    if (estado == "Cancelada") color = Colors.red;
    if (estado == "Inasistencia") color = Colors.grey;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: color.withOpacity(0.14),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        estado,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget prioridadChip(String prioridad) {
    Color color = Colors.blueGrey;

    if (prioridad == "Baja") color = Colors.green;
    if (prioridad == "Media") color = Colors.blue;
    if (prioridad == "Alta") color = Colors.orange;
    if (prioridad == "Urgente") color = Colors.red;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: color.withOpacity(0.14),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        prioridad,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.bold,
        ),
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

  Widget tabla() {
    return DataTable(
      columnSpacing: 30,
      columns: const [
        DataColumn(label: Text("Ticket")),
        DataColumn(label: Text("Fecha")),
        DataColumn(label: Text("Vehículo")),
        DataColumn(label: Text("Prioridad")),
        DataColumn(label: Text("Estado")),
        DataColumn(label: Text("Acciones")),
      ],
      rows: reservasFiltradas.map((r) {
        return DataRow(
          cells: [
            DataCell(
              Text(
                r["numeroTicket"].toString(),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.blue,
                ),
              ),
            ),
            DataCell(Text(r["fechaReserva"].toString())),
            DataCell(Text(r["placa"].toString())),
            DataCell(prioridadChip(r["prioridad"].toString())),
            DataCell(estadoChip(r["estado"].toString())),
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

  int contarEstado(String estado) {
    return reservas.where((r) => r["estado"].toString() == estado).length;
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
                  Row(
                    children: [
                      const Text(
                        "Mis Reservas",
                        style: TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Spacer(),
                      ElevatedButton.icon(
                        onPressed: modalReserva,
                        icon: const Icon(Icons.add),
                        label: const Text("Solicitar Reserva"),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      tarjeta(
                        "Total reservas",
                        reservas.length.toString(),
                        Icons.calendar_month,
                        Colors.blue,
                      ),
                      const SizedBox(width: 14),
                      tarjeta(
                        "Pendientes",
                        contarEstado("Pendiente").toString(),
                        Icons.hourglass_bottom,
                        Colors.orange,
                      ),
                      const SizedBox(width: 14),
                      tarjeta(
                        "Confirmadas",
                        contarEstado("Confirmada").toString(),
                        Icons.check_circle,
                        Colors.green,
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
                                  "Buscar por ticket, placa, estado o prioridad",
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
                    child: reservasFiltradas.isEmpty
                        ? const Padding(
                            padding: EdgeInsets.all(40),
                            child: Center(
                              child: Text("No tienes reservas registradas"),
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