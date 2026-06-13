import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../config/api_config.dart';

class RepuestosScreen extends StatefulWidget {
  const RepuestosScreen({super.key});

  @override
  State<RepuestosScreen> createState() => _RepuestosScreenState();
}

class _RepuestosScreenState extends State<RepuestosScreen> {
  List repuestos = [];
  List repuestosFiltrados = [];
  List solicitudes = [];
  List solicitudesFiltradas = [];
  List mantenimientos = [];
  List mecanicos = [];

  bool loading = true;
  int vista = 0;

  int? idRepuestoEditando;
  int? idMantenimiento;
  int? idRepuestoSolicitud;
  int? idMecanico;

  final buscarController = TextEditingController();
  final nombreController = TextEditingController();
  final precioController = TextEditingController();
  final cantidadController = TextEditingController();
  final motivoController = TextEditingController();

  @override
  void initState() {
    super.initState();
    cargarTodo();
  }

  Future<void> cargarTodo() async {
    setState(() => loading = true);
    await cargarRepuestos();
    await cargarSolicitudes();
    await cargarDatosSolicitud();
    setState(() => loading = false);
  }

  Future<void> cargarRepuestos() async {
    final response = await http.get(
      Uri.parse("${ApiConfig.baseUrl}/repuestos/listar_repuestos.php"),
    );

    final data = jsonDecode(response.body);

    if (data is List) {
      repuestos = data;
      repuestosFiltrados = data;
    } else {
      repuestos = [];
      repuestosFiltrados = [];
    }
  }

  Future<void> cargarSolicitudes() async {
    final response = await http.get(
      Uri.parse("${ApiConfig.baseUrl}/repuestos/listar_solicitudes.php"),
    );

    final data = jsonDecode(response.body);

    if (data is List) {
      solicitudes = data;
      solicitudesFiltradas = data;
    } else {
      solicitudes = [];
      solicitudesFiltradas = [];
    }
  }

  Future<void> cargarDatosSolicitud() async {
    final response = await http.get(
      Uri.parse("${ApiConfig.baseUrl}/repuestos/datos_solicitud.php"),
    );

    final data = jsonDecode(response.body);

    if (data["success"] == true) {
      mantenimientos = data["mantenimientos"];
      mecanicos = data["mecanicos"];
    }
  }

  void buscar() {
    final texto = buscarController.text.toLowerCase();

    setState(() {
      repuestosFiltrados = repuestos.where((r) {
        return r["nombre"].toString().toLowerCase().contains(texto) ||
            r["precio"].toString().toLowerCase().contains(texto);
      }).toList();

      solicitudesFiltradas = solicitudes.where((s) {
        return s["repuesto"].toString().toLowerCase().contains(texto) ||
            s["placa"].toString().toLowerCase().contains(texto) ||
            s["estado"].toString().toLowerCase().contains(texto) ||
            "${s["mecanicoNombre"]} ${s["mecanicoApellido"]}"
                .toLowerCase()
                .contains(texto);
      }).toList();
    });
  }

  void limpiarBusqueda() {
    buscarController.clear();
    setState(() {
      repuestosFiltrados = repuestos;
      solicitudesFiltradas = solicitudes;
    });
  }

  void limpiarRepuesto() {
    idRepuestoEditando = null;
    nombreController.clear();
    precioController.clear();
  }

  void limpiarSolicitud() {
    idMantenimiento = null;
    idRepuestoSolicitud = null;
    idMecanico = null;
    cantidadController.text = "1";
    motivoController.clear();
  }

  Future<void> guardarRepuesto() async {
    if (nombreController.text.trim().isEmpty ||
        precioController.text.trim().isEmpty) {
      mensaje("Complete los datos del repuesto", Colors.orange);
      return;
    }

    final url = idRepuestoEditando == null
        ? "${ApiConfig.baseUrl}/repuestos/crear_repuesto.php"
        : "${ApiConfig.baseUrl}/repuestos/editar_repuesto.php";

    final response = await http.post(
      Uri.parse(url),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "idRepuesto": idRepuestoEditando,
        "nombre": nombreController.text.trim(),
        "precio": double.parse(precioController.text.trim()),
      }),
    );

    final data = jsonDecode(response.body);

    if (data["success"] == true) {
      Navigator.pop(context);
      limpiarRepuesto();
      await cargarTodo();
      mensaje("Repuesto guardado correctamente", Colors.green);
    } else {
      mensaje(data["error"] ?? "No se pudo guardar", Colors.red);
    }
  }

  Future<void> eliminarRepuesto(int idRepuesto) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.warning, color: Colors.red),
            SizedBox(width: 10),
            Text("Eliminar repuesto"),
          ],
        ),
        content: const Text("¿Está segura que desea eliminar este repuesto?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancelar"),
          ),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
            icon: const Icon(Icons.delete),
            label: const Text("Eliminar"),
          ),
        ],
      ),
    );

    if (confirmar != true) return;

    final response = await http.post(
      Uri.parse("${ApiConfig.baseUrl}/repuestos/eliminar_repuesto.php"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"idRepuesto": idRepuesto}),
    );

    final data = jsonDecode(response.body);

    if (data["success"] == true) {
      await cargarTodo();
      mensaje("Repuesto eliminado correctamente", Colors.green);
    }
  }

  Future<void> guardarSolicitud() async {
    if (idMantenimiento == null ||
        idRepuestoSolicitud == null ||
        idMecanico == null ||
        cantidadController.text.trim().isEmpty) {
      mensaje("Complete los datos de la solicitud", Colors.orange);
      return;
    }

    final response = await http.post(
      Uri.parse("${ApiConfig.baseUrl}/repuestos/crear_solicitud.php"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "idMantenimiento": idMantenimiento,
        "idRepuesto": idRepuestoSolicitud,
        "idMecanico": idMecanico,
        "cantidad": int.parse(cantidadController.text.trim()),
        "motivo": motivoController.text.trim(),
      }),
    );

    final data = jsonDecode(response.body);

    if (data["success"] == true) {
      Navigator.pop(context);
      limpiarSolicitud();
      await cargarTodo();
      mensaje("Solicitud registrada correctamente", Colors.green);
    } else {
      mensaje(data["error"] ?? "No se pudo solicitar", Colors.red);
    }
  }

  Future<void> cambiarEstadoSolicitud(int idSolicitud, String estado) async {
    final response = await http.post(
      Uri.parse("${ApiConfig.baseUrl}/repuestos/actualizar_estado_solicitud.php"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "idSolicitudRepuesto": idSolicitud,
        "estado": estado,
      }),
    );

    final data = jsonDecode(response.body);

    if (data["success"] == true) {
      await cargarTodo();
      mensaje("Estado actualizado: $estado", Colors.green);
    }
  }

  void mensaje(String texto, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(texto), backgroundColor: color),
    );
  }

  void modalRepuesto({Map? repuesto}) {
    limpiarRepuesto();

    if (repuesto != null) {
      idRepuestoEditando = int.parse(repuesto["idRepuesto"].toString());
      nombreController.text = repuesto["nombre"].toString();
      precioController.text = repuesto["precio"].toString();
    }

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Row(
          children: [
            Icon(
              repuesto == null ? Icons.add_circle : Icons.edit,
              color: Colors.orange,
            ),
            const SizedBox(width: 10),
            Text(repuesto == null ? "Nuevo Repuesto" : "Editar Repuesto"),
          ],
        ),
        content: SizedBox(
          width: 460,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nombreController,
                decoration: const InputDecoration(
                  labelText: "Nombre del repuesto",
                  prefixIcon: Icon(Icons.build_circle),
                ),
              ),
              TextField(
                controller: precioController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: "Precio referencial",
                  prefixIcon: Icon(Icons.payments),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancelar"),
          ),
          ElevatedButton.icon(
            onPressed: guardarRepuesto,
            icon: const Icon(Icons.save),
            label: Text(repuesto == null ? "Guardar" : "Actualizar"),
          ),
        ],
      ),
    );
  }

  void modalSolicitud() {
    limpiarSolicitud();

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (contextDialog, setStateDialog) {
          return AlertDialog(
            title: const Row(
              children: [
                Icon(Icons.assignment, color: Colors.orange),
                SizedBox(width: 10),
                Text("Nueva Solicitud de Repuesto"),
              ],
            ),
            content: SizedBox(
              width: 580,
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    DropdownButtonFormField<int>(
                      value: idMantenimiento,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: "Mantenimiento",
                        prefixIcon: Icon(Icons.car_repair),
                      ),
                      items: mantenimientos.map<DropdownMenuItem<int>>((m) {
                        return DropdownMenuItem(
                          value: int.parse(m["idMantenimiento"].toString()),
                          child: Text(
                            "${m["numeroTicket"]} - ${m["placa"]} - ${m["cliente"]}",
                            overflow: TextOverflow.ellipsis,
                          ),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setStateDialog(() => idMantenimiento = value);
                      },
                    ),
                    DropdownButtonFormField<int>(
                      value: idMecanico,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: "Mecánico solicitante",
                        prefixIcon: Icon(Icons.engineering),
                      ),
                      items: mecanicos.map<DropdownMenuItem<int>>((m) {
                        return DropdownMenuItem(
                          value: int.parse(m["idMecanico"].toString()),
                          child: Text("${m["nombres"]} ${m["apellidoPaterno"]}"),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setStateDialog(() => idMecanico = value);
                      },
                    ),
                    DropdownButtonFormField<int>(
                      value: idRepuestoSolicitud,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: "Repuesto requerido",
                        prefixIcon: Icon(Icons.build),
                      ),
                      items: repuestos.map<DropdownMenuItem<int>>((r) {
                        return DropdownMenuItem(
                          value: int.parse(r["idRepuesto"].toString()),
                          child: Text("${r["nombre"]} - Bs. ${r["precio"]}"),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setStateDialog(() => idRepuestoSolicitud = value);
                      },
                    ),
                    TextField(
                      controller: cantidadController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: "Cantidad",
                        prefixIcon: Icon(Icons.numbers),
                      ),
                    ),
                    TextField(
                      controller: motivoController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: "Motivo de solicitud",
                        prefixIcon: Icon(Icons.note_alt),
                        alignLabelWithHint: true,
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
              ElevatedButton.icon(
                onPressed: guardarSolicitud,
                icon: const Icon(Icons.save),
                label: const Text("Guardar solicitud"),
              ),
            ],
          );
        },
      ),
    );
  }

  void modalDetalleRepuesto(Map r) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.visibility, color: Colors.blue),
            SizedBox(width: 10),
            Text("Detalle del Repuesto"),
          ],
        ),
        content: SizedBox(
          width: 460,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircleAvatar(
                radius: 42,
                backgroundColor: Color(0xffffedd5),
                child: Icon(Icons.build, color: Colors.orange, size: 42),
              ),
              const SizedBox(height: 16),
              detalleItem("Repuesto", r["nombre"].toString()),
              detalleItem("Precio referencial", "Bs. ${r["precio"]}"),
              detalleItem("ID Repuesto", r["idRepuesto"].toString()),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cerrar"),
          ),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.pop(context);
              modalRepuesto(repuesto: r);
            },
            icon: const Icon(Icons.edit),
            label: const Text("Editar"),
          ),
        ],
      ),
    );
  }

  void modalDetalleSolicitud(Map s) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.visibility, color: Colors.blue),
            SizedBox(width: 10),
            Text("Detalle de Solicitud"),
          ],
        ),
        content: SizedBox(
          width: 560,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircleAvatar(
                radius: 42,
                backgroundColor: Color(0xffdbeafe),
                child: Icon(Icons.assignment, color: Colors.blue, size: 42),
              ),
              const SizedBox(height: 16),
              detalleItem("Ticket", s["numeroTicket"].toString()),
              detalleItem("Placa", s["placa"].toString()),
              detalleItem(
                "Mecánico",
                "${s["mecanicoNombre"]} ${s["mecanicoApellido"]}",
              ),
              detalleItem("Repuesto", s["repuesto"].toString()),
              detalleItem("Cantidad", s["cantidad"].toString()),
              detalleItem("Estado", s["estado"].toString()),
              detalleItem("Motivo", s["motivo"]?.toString() ?? "Sin motivo"),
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

  Widget detalleItem(String titulo, String valor) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 11),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 125,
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

  Widget chipEstado(String estado) {
    Color color = Colors.orange;

    if (estado == "Notificado Cliente") color = Colors.blue;
    if (estado == "Aprobado Taller Compra") color = Colors.green;
    if (estado == "Cliente Compra") color = Colors.purple;
    if (estado == "Rechazado") color = Colors.red;
    if (estado == "Usado") color = Colors.teal;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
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

  Widget tarjetaResumen(String titulo, String valor, IconData icono, Color color) {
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

  double totalCatalogo() {
    double total = 0;
    for (final r in repuestos) {
      total += double.tryParse(r["precio"].toString()) ?? 0;
    }
    return total;
  }

  Widget tablaCatalogo() {
    return DataTable(
      columnSpacing: 45,
      columns: const [
        DataColumn(label: Text("Repuesto")),
        DataColumn(label: Text("Precio")),
        DataColumn(label: Text("Acciones")),
      ],
      rows: repuestosFiltrados.map((r) {
        return DataRow(
          cells: [
            DataCell(
              SizedBox(
                width: 240,
                child: Text(
                  r["nombre"].toString(),
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
            DataCell(
              Text(
                "Bs. ${r["precio"]}",
                style: const TextStyle(
                  color: Colors.green,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            DataCell(
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: "Ver detalle",
                    icon: const Icon(Icons.visibility, color: Colors.blue),
                    onPressed: () => modalDetalleRepuesto(r),
                  ),
                  IconButton(
                    tooltip: "Editar",
                    icon: const Icon(Icons.edit, color: Colors.orange),
                    onPressed: () => modalRepuesto(repuesto: r),
                  ),
                  IconButton(
                    tooltip: "Eliminar",
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () {
                      eliminarRepuesto(int.parse(r["idRepuesto"].toString()));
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

  Widget tablaSolicitudes() {
    return DataTable(
      columnSpacing: 28,
      columns: const [
        DataColumn(label: Text("Ticket")),
        DataColumn(label: Text("Placa")),
        DataColumn(label: Text("Mecánico")),
        DataColumn(label: Text("Repuesto")),
        DataColumn(label: Text("Cant.")),
        DataColumn(label: Text("Estado")),
        DataColumn(label: Text("Acciones")),
      ],
      rows: solicitudesFiltradas.map((s) {
        final id = int.parse(s["idSolicitudRepuesto"].toString());

        return DataRow(
          cells: [
            DataCell(Text(s["numeroTicket"].toString())),
            DataCell(
              Text(
                s["placa"].toString(),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            DataCell(Text("${s["mecanicoNombre"]} ${s["mecanicoApellido"]}")),
            DataCell(Text(s["repuesto"].toString())),
            DataCell(Text(s["cantidad"].toString())),
            DataCell(chipEstado(s["estado"].toString())),
            DataCell(
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: "Detalle",
                    icon: const Icon(Icons.visibility, color: Colors.blue),
                    onPressed: () => modalDetalleSolicitud(s),
                  ),
                  IconButton(
                    tooltip: "Notificar cliente",
                    icon: const Icon(Icons.notifications, color: Colors.indigo),
                    onPressed: () => cambiarEstadoSolicitud(id, "Notificado Cliente"),
                  ),
                  IconButton(
                    tooltip: "Taller compra",
                    icon: const Icon(Icons.store, color: Colors.green),
                    onPressed: () => cambiarEstadoSolicitud(id, "Aprobado Taller Compra"),
                  ),
                  IconButton(
                    tooltip: "Cliente compra",
                    icon: const Icon(Icons.person, color: Colors.purple),
                    onPressed: () => cambiarEstadoSolicitud(id, "Cliente Compra"),
                  ),
                  IconButton(
                    tooltip: "Usado",
                    icon: const Icon(Icons.check_circle, color: Colors.teal),
                    onPressed: () => cambiarEstadoSolicitud(id, "Usado"),
                  ),
                ],
              ),
            ),
          ],
        );
      }).toList(),
    );
  }

  Widget tablaActual() {
    if (vista == 0) {
      return repuestosFiltrados.isEmpty
          ? const Padding(
              padding: EdgeInsets.all(40),
              child: Center(child: Text("No hay repuestos registrados")),
            )
          : SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: tablaCatalogo(),
            );
    }

    return solicitudesFiltradas.isEmpty
        ? const Padding(
            padding: EdgeInsets.all(40),
            child: Center(child: Text("No hay solicitudes registradas")),
          )
        : SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: tablaSolicitudes(),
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
                        "Gestión de Repuestos",
                        style: TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Spacer(),
                      ElevatedButton.icon(
                        onPressed: () => modalRepuesto(),
                        icon: const Icon(Icons.add),
                        label: const Text("Nuevo Repuesto"),
                      ),
                      const SizedBox(width: 12),
                      ElevatedButton.icon(
                        onPressed: modalSolicitud,
                        icon: const Icon(Icons.assignment),
                        label: const Text("Nueva Solicitud"),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      tarjetaResumen(
                        "Repuestos",
                        repuestos.length.toString(),
                        Icons.build,
                        Colors.blue,
                      ),
                      const SizedBox(width: 14),
                      tarjetaResumen(
                        "Solicitudes",
                        solicitudes.length.toString(),
                        Icons.assignment,
                        Colors.orange,
                      ),
                      const SizedBox(width: 14),
                      tarjetaResumen(
                        "Valor catálogo",
                        "Bs. ${totalCatalogo().toStringAsFixed(2)}",
                        Icons.payments,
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
                        ChoiceChip(
                          label: const Text("Catálogo"),
                          selected: vista == 0,
                          onSelected: (_) => setState(() => vista = 0),
                        ),
                        const SizedBox(width: 10),
                        ChoiceChip(
                          label: const Text("Solicitudes"),
                          selected: vista == 1,
                          onSelected: (_) => setState(() => vista = 1),
                        ),
                        const SizedBox(width: 20),
                        Expanded(
                          child: TextField(
                            controller: buscarController,
                            decoration: const InputDecoration(
                              labelText: "Buscar repuesto, placa, mecánico o estado",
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
                    child: tablaActual(),
                  ),
                ],
              ),
            ),
    );
  }
}