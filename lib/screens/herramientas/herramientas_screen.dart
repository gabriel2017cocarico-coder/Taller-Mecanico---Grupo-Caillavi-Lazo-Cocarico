import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../config/api_config.dart';

class HerramientasScreen extends StatefulWidget {
  const HerramientasScreen({super.key});

  @override
  State<HerramientasScreen> createState() => _HerramientasScreenState();
}

class _HerramientasScreenState extends State<HerramientasScreen> {
  List herramientas = [];
  List herramientasFiltradas = [];
  List prestamos = [];
  List prestamosFiltrados = [];
  List mecanicos = [];

  bool loading = true;
  int vista = 0;

  int? idHerramientaEditando;
  int? idHerramientaPrestamo;
  int? idMecanicoPrestamo;

  final buscarController = TextEditingController();
  final nombreController = TextEditingController();
  final descripcionController = TextEditingController();
  final cantidadController = TextEditingController();
  final observacionController = TextEditingController();

  @override
  void initState() {
    super.initState();
    cargarTodo();
  }

  Future<void> cargarTodo() async {
    setState(() => loading = true);

    await cargarHerramientas();
    await cargarPrestamos();
    await cargarDatosFormulario();

    setState(() => loading = false);
  }

  Future<void> cargarHerramientas() async {
    final response = await http.get(
      Uri.parse("${ApiConfig.baseUrl}/herramientas/listar_herramientas.php"),
    );

    final data = jsonDecode(response.body);

    if (data is List) {
      herramientas = data;
      herramientasFiltradas = data;
    }
  }

  Future<void> cargarPrestamos() async {
    final response = await http.get(
      Uri.parse("${ApiConfig.baseUrl}/herramientas/listar_prestamos.php"),
    );

    final data = jsonDecode(response.body);

    if (data is List) {
      prestamos = data;
      prestamosFiltrados = data;
    } else {
      prestamos = [];
      prestamosFiltrados = [];
    }
  }

  Future<void> cargarDatosFormulario() async {
    final response = await http.get(
      Uri.parse("${ApiConfig.baseUrl}/herramientas/datos_formulario.php"),
    );

    final data = jsonDecode(response.body);

    if (data["success"] == true) {
      mecanicos = data["mecanicos"];
    }
  }

  void limpiarFormulario() {
    idHerramientaEditando = null;
    nombreController.clear();
    descripcionController.clear();
    cantidadController.clear();
  }

  void limpiarPrestamo() {
    idHerramientaPrestamo = null;
    idMecanicoPrestamo = null;
    observacionController.clear();
  }

  void buscar() {
    final texto = buscarController.text.toLowerCase();

    setState(() {
      herramientasFiltradas = herramientas.where((h) {
        final estado = int.parse(h["disponibles"].toString()) > 0
            ? "disponible"
            : "ocupada";

        return h["nombre"].toString().toLowerCase().contains(texto) ||
            h["descripcion"].toString().toLowerCase().contains(texto) ||
            estado.contains(texto);
      }).toList();

      prestamosFiltrados = prestamos.where((p) {
        return p["herramienta"].toString().toLowerCase().contains(texto) ||
            "${p["nombres"]} ${p["apellidoPaterno"]}"
                .toLowerCase()
                .contains(texto) ||
            p["estadoPrestamo"].toString().toLowerCase().contains(texto);
      }).toList();
    });
  }

  void limpiarBusqueda() {
    buscarController.clear();

    setState(() {
      herramientasFiltradas = herramientas;
      prestamosFiltrados = prestamos;
    });
  }

  Future<void> guardarHerramienta() async {
    if (nombreController.text.trim().isEmpty ||
        cantidadController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Complete nombre y cantidad")),
      );
      return;
    }

    final url = idHerramientaEditando == null
        ? "${ApiConfig.baseUrl}/herramientas/crear_herramienta.php"
        : "${ApiConfig.baseUrl}/herramientas/editar_herramienta.php";

    final response = await http.post(
      Uri.parse(url),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "idHerramienta": idHerramientaEditando,
        "nombre": nombreController.text.trim(),
        "descripcion": descripcionController.text.trim(),
        "cantidadTotal": int.parse(cantidadController.text.trim()),
      }),
    );

    final data = jsonDecode(response.body);

    if (data["success"] == true) {
      Navigator.pop(context);
      limpiarFormulario();
      await cargarTodo();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(data["error"] ?? "No se pudo guardar")),
      );
    }
  }

  Future<void> eliminarHerramienta(int idHerramienta) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Eliminar herramienta"),
        content: const Text("¿Está segura que desea eliminar esta herramienta?"),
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
      Uri.parse("${ApiConfig.baseUrl}/herramientas/eliminar_herramienta.php"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"idHerramienta": idHerramienta}),
    );

    final data = jsonDecode(response.body);

    if (data["success"] == true) {
      await cargarTodo();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(data["error"] ?? "No se pudo eliminar")),
      );
    }
  }

  Future<void> prestarHerramienta() async {
    if (idHerramientaPrestamo == null || idMecanicoPrestamo == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Seleccione herramienta y mecánico")),
      );
      return;
    }

    final response = await http.post(
      Uri.parse("${ApiConfig.baseUrl}/herramientas/prestar_herramienta.php"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "idHerramienta": idHerramientaPrestamo,
        "idMecanico": idMecanicoPrestamo,
        "observaciones": observacionController.text.trim(),
      }),
    );

    final data = jsonDecode(response.body);

    if (data["success"] == true) {
      Navigator.pop(context);
      limpiarPrestamo();
      await cargarTodo();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(data["error"] ?? "No se pudo prestar")),
      );
    }
  }

  Future<void> devolverHerramienta(
    int idPrestamo,
    String estadoPrestamo,
  ) async {
    final obsController = TextEditingController();

    final confirmar = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Devolver herramienta"),
        content: TextField(
          controller: obsController,
          decoration: const InputDecoration(
            labelText: "Observación de devolución",
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancelar"),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Guardar"),
          ),
        ],
      ),
    );

    if (confirmar != true) return;

    final response = await http.post(
      Uri.parse("${ApiConfig.baseUrl}/herramientas/devolver_herramienta.php"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "idPrestamoHerramienta": idPrestamo,
        "estadoPrestamo": estadoPrestamo,
        "observaciones": obsController.text.trim(),
      }),
    );

    final data = jsonDecode(response.body);

    if (data["success"] == true) {
      await cargarTodo();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(data["error"] ?? "No se pudo devolver")),
      );
    }
  }

  void modalHerramienta({Map? herramienta}) {
    limpiarFormulario();

    if (herramienta != null) {
      idHerramientaEditando =
          int.parse(herramienta["idHerramienta"].toString());
      nombreController.text = herramienta["nombre"].toString();
      descripcionController.text = herramienta["descripcion"].toString();
      cantidadController.text = herramienta["cantidadTotal"].toString();
    }

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(
          herramienta == null ? "Nueva Herramienta" : "Editar Herramienta",
        ),
        content: SizedBox(
          width: 430,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nombreController,
                decoration: const InputDecoration(labelText: "Nombre"),
              ),
              TextField(
                controller: descripcionController,
                decoration: const InputDecoration(labelText: "Descripción"),
              ),
              TextField(
                controller: cantidadController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: "Cantidad total"),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancelar"),
          ),
          ElevatedButton(
            onPressed: guardarHerramienta,
            child: Text(herramienta == null ? "Guardar" : "Actualizar"),
          ),
        ],
      ),
    );
  }

  void modalPrestamo() {
    limpiarPrestamo();

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (contextDialog, setStateDialog) {
          return AlertDialog(
            title: const Text("Prestar Herramienta"),
            content: SizedBox(
              width: 480,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<int>(
                    value: idHerramientaPrestamo,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: "Herramienta"),
                    items: herramientas
                        .where(
                          (h) => int.parse(h["disponibles"].toString()) > 0,
                        )
                        .map<DropdownMenuItem<int>>((h) {
                      return DropdownMenuItem(
                        value: int.parse(h["idHerramienta"].toString()),
                        child: Text(
                          "${h["nombre"]} - disponibles: ${h["disponibles"]}",
                        ),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setStateDialog(() => idHerramientaPrestamo = value);
                    },
                  ),
                  DropdownButtonFormField<int>(
                    value: idMecanicoPrestamo,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: "Mecánico"),
                    items: mecanicos.map<DropdownMenuItem<int>>((m) {
                      return DropdownMenuItem(
                        value: int.parse(m["idMecanico"].toString()),
                        child: Text("${m["nombres"]} ${m["apellidoPaterno"]}"),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setStateDialog(() => idMecanicoPrestamo = value);
                    },
                  ),
                  TextField(
                    controller: observacionController,
                    decoration: const InputDecoration(labelText: "Observación"),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(contextDialog),
                child: const Text("Cancelar"),
              ),
              ElevatedButton(
                onPressed: prestarHerramienta,
                child: const Text("Prestar"),
              ),
            ],
          );
        },
      ),
    );
  }
  void modalDetallePrestamo(Map p) {
  showDialog(
    context: context,
    builder: (_) => AlertDialog(
      title: const Text("Detalle del préstamo"),
      content: SizedBox(
        width: 430,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            detalleItem("Herramienta", p["herramienta"].toString()),
            detalleItem(
              "Mecánico",
              "${p["nombres"]} ${p["apellidoPaterno"]}",
            ),
            detalleItem("Fecha préstamo", p["fechaPrestamo"].toString()),
            detalleItem(
              "Fecha devolución",
              p["fechaDevolucion"]?.toString() ?? "No devuelta",
            ),
            detalleItem("Estado", p["estadoPrestamo"].toString()),
            detalleItem(
              "Observación",
              p["observaciones"]?.toString().isEmpty == true
                  ? "Sin observación"
                  : p["observaciones"]?.toString() ?? "Sin observación",
            ),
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
    padding: const EdgeInsets.only(bottom: 12),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 130,
          child: Text(
            "$titulo:",
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        Expanded(
          child: Text(valor),
        ),
      ],
    ),
  );
}
  Widget chip(String texto, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        texto,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget tablaInventario() {
    return DataTable(
      columnSpacing: 42,
      columns: const [
        DataColumn(label: Text("Herramienta")),
        DataColumn(label: Text("Descripción")),
        DataColumn(label: Text("Total")),
        DataColumn(label: Text("Prestadas")),
        DataColumn(label: Text("Disponibles")),
        DataColumn(label: Text("Estado")),
        DataColumn(label: Text("Acciones")),
      ],
      rows: herramientasFiltradas.map((h) {
        final disponibles = int.parse(h["disponibles"].toString());

        return DataRow(
          cells: [
            DataCell(Text(h["nombre"].toString())),
            DataCell(
              SizedBox(
                width: 180,
                child: Text(
                  h["descripcion"].toString(),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            DataCell(Text(h["cantidadTotal"].toString())),
            DataCell(Text(h["prestadas"].toString())),
            DataCell(Text(h["disponibles"].toString())),
            DataCell(
              disponibles > 0
                  ? chip("Disponible", Colors.green)
                  : chip("Ocupada", Colors.red),
            ),
            DataCell(
              Row(
                children: [
                  IconButton(
                    tooltip: "Editar",
                    icon: const Icon(Icons.edit, color: Colors.blue),
                    onPressed: () => modalHerramienta(herramienta: h),
                  ),
                  IconButton(
                    tooltip: "Eliminar",
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () {
                      eliminarHerramienta(
                        int.parse(h["idHerramienta"].toString()),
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

Widget tablaPrestamos() {
  return DataTable(
    columnSpacing: 28,
    columns: const [
      DataColumn(label: Text("Herramienta")),
      DataColumn(label: Text("Mecánico")),
      DataColumn(label: Text("Fecha préstamo")),
      DataColumn(label: Text("Estado")),
      DataColumn(label: Text("Acciones")),
    ],
    rows: prestamosFiltrados.map((p) {
      final estado = p["estadoPrestamo"].toString();
      final prestado = estado == "Prestado";

      return DataRow(
        cells: [
          DataCell(
            SizedBox(
              width: 140,
              child: Text(
                p["herramienta"].toString(),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
          DataCell(
            SizedBox(
              width: 140,
              child: Text(
                "${p["nombres"]} ${p["apellidoPaterno"]}",
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
          DataCell(
            SizedBox(
              width: 150,
              child: Text(
                p["fechaPrestamo"].toString(),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
          DataCell(
            prestado
                ? chip("Prestado", Colors.orange)
                : estado == "Devuelto"
                    ? chip("Devuelto", Colors.green)
                    : chip(estado, Colors.red),
          ),
          DataCell(
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: "Ver detalles",
                  icon: const Icon(Icons.visibility, color: Colors.blue),
                  onPressed: () => modalDetallePrestamo(p),
                ),
                if (prestado)
                  IconButton(
                    tooltip: "Devolver bueno",
                    icon: const Icon(Icons.check_circle, color: Colors.green),
                    onPressed: () {
                      devolverHerramienta(
                        int.parse(p["idPrestamo"].toString()),
                        "Devuelto",
                      );
                    },
                  ),
                if (prestado)
                  IconButton(
                    tooltip: "Devolver dañado",
                    icon: const Icon(Icons.warning, color: Colors.red),
                    onPressed: () {
                      devolverHerramienta(
                        int.parse(p["idPrestamo"].toString()),
                        "Perdido",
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
  Widget resumen() {
    int total = 0;
    int prestadas = 0;
    int disponibles = 0;

    for (final h in herramientas) {
      total += int.tryParse(h["cantidadTotal"].toString()) ?? 0;
      prestadas += int.tryParse(h["prestadas"].toString()) ?? 0;
      disponibles += int.tryParse(h["disponibles"].toString()) ?? 0;
    }

    return Row(
      children: [
        tarjetaResumen("Total", total.toString(), Icons.handyman, Colors.blue),
        const SizedBox(width: 14),
        tarjetaResumen(
          "Prestadas",
          prestadas.toString(),
          Icons.assignment_ind,
          Colors.orange,
        ),
        const SizedBox(width: 14),
        tarjetaResumen(
          "Disponibles",
          disponibles.toString(),
          Icons.check_circle,
          Colors.green,
        ),
      ],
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
                  height: 1.4,
                ),
              ),
            ),
          ],
        ),
      ),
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
                        "Gestión de Herramientas",
                        style: TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Spacer(),
                      ElevatedButton.icon(
                        onPressed: () => modalHerramienta(),
                        icon: const Icon(Icons.add),
                        label: const Text("Nueva Herramienta"),
                      ),
                      const SizedBox(width: 12),
                      ElevatedButton.icon(
                        onPressed: modalPrestamo,
                        icon: const Icon(Icons.handyman),
                        label: const Text("Prestar"),
                      ),
                    ],
                  ),

                  const SizedBox(height: 18),
                  resumen(),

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
                          label: const Text("Inventario"),
                          selected: vista == 0,
                          onSelected: (_) => setState(() => vista = 0),
                        ),
                        const SizedBox(width: 10),
                        ChoiceChip(
                          label: const Text("Préstamos / Devoluciones"),
                          selected: vista == 1,
                          onSelected: (_) => setState(() => vista = 1),
                        ),
                        const SizedBox(width: 20),
                        Expanded(
                          child: TextField(
                            controller: buscarController,
                            decoration: const InputDecoration(
                              labelText:
                                  "Buscar herramienta, mecánico o estado",
                              prefixIcon: Icon(Icons.search),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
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

                  const SizedBox(height: 18),

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: vista == 0
                        ? herramientasFiltradas.isEmpty
                            ? const Padding(
                                padding: EdgeInsets.all(40),
                                child: Center(
                                  child: Text(
                                    "No hay herramientas registradas",
                                  ),
                                ),
                              )
                            : SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: tablaInventario(),
                              )
                        : prestamosFiltrados.isEmpty
                            ? const Padding(
                                padding: EdgeInsets.all(40),
                                child: Center(
                                  child: Text(
                                    "No hay préstamos registrados",
                                  ),
                                ),
                              )
                            : SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: tablaPrestamos(),
                              ),
                  ),
                ],
              ),
            ),
    );
  }
}