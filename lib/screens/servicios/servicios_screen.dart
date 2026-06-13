// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;
// import '../../config/api_config.dart';

// class ServiciosScreen extends StatefulWidget {
//   const ServiciosScreen({super.key});

//   @override
//   State<ServiciosScreen> createState() => _ServiciosScreenState();
// }

// class _ServiciosScreenState extends State<ServiciosScreen> {
//   List servicios = [];
//   List serviciosFiltrados = [];
//   List tipos = [];

//   bool loading = true;

//   int? idServicioEditando;
//   int? idTipoServicio;

//   final buscarController = TextEditingController();
//   final nombreController = TextEditingController();
//   final precioController = TextEditingController();

//   @override
//   void initState() {
//     super.initState();
//     cargarTodo();
//   }

//   Future<void> cargarTodo() async {
//     setState(() => loading = true);
//     await cargarServicios();
//     await cargarDatosFormulario();
//     setState(() => loading = false);
//   }

//   Future<void> cargarServicios() async {
//     final response = await http.get(
//       Uri.parse("${ApiConfig.baseUrl}/servicios/listar_servicios.php"),
//     );

//     final data = jsonDecode(response.body);

//     if (data is List) {
//       servicios = data;
//       serviciosFiltrados = data;
//     } else {
//       servicios = [];
//       serviciosFiltrados = [];
//     }
//   }

//   Future<void> cargarDatosFormulario() async {
//     final response = await http.get(
//       Uri.parse("${ApiConfig.baseUrl}/servicios/datos_formulario.php"),
//     );

//     final data = jsonDecode(response.body);

//     if (data["success"] == true) {
//       tipos = data["tipos"];
//     }
//   }

//   void limpiarFormulario() {
//     idServicioEditando = null;
//     idTipoServicio = null;
//     nombreController.clear();
//     precioController.clear();
//   }

//   void buscarServicio() {
//     final texto = buscarController.text.toLowerCase();

//     setState(() {
//       serviciosFiltrados = servicios.where((s) {
//         final nombre = s["nombre"].toString().toLowerCase();
//         final tipo = s["tipoServicio"].toString().toLowerCase();

//         return nombre.contains(texto) || tipo.contains(texto);
//       }).toList();
//     });
//   }

//   void limpiarBusqueda() {
//     buscarController.clear();
//     setState(() => serviciosFiltrados = servicios);
//   }

//   Future<void> crearServicio() async {
//     if (nombreController.text.trim().isEmpty ||
//         precioController.text.trim().isEmpty ||
//         idTipoServicio == null) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text("Complete todos los datos")),
//       );
//       return;
//     }

//     final response = await http.post(
//       Uri.parse("${ApiConfig.baseUrl}/servicios/crear_servicio.php"),
//       headers: {"Content-Type": "application/json"},
//       body: jsonEncode({
//         "nombre": nombreController.text.trim(),
//         "precioBase": double.parse(precioController.text.trim()),
//         "idTipoServicio": idTipoServicio,
//       }),
//     );

//     final data = jsonDecode(response.body);

//     if (data["success"] == true) {
//       Navigator.pop(context);
//       limpiarFormulario();
//       await cargarTodo();
//     } else {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text(data["error"] ?? "No se pudo registrar")),
//       );
//     }
//   }

//   Future<void> editarServicio() async {
//     final response = await http.post(
//       Uri.parse("${ApiConfig.baseUrl}/servicios/editar_servicio.php"),
//       headers: {"Content-Type": "application/json"},
//       body: jsonEncode({
//         "idServicio": idServicioEditando,
//         "nombre": nombreController.text.trim(),
//         "precioBase": double.parse(precioController.text.trim()),
//         "idTipoServicio": idTipoServicio,
//       }),
//     );

//     final data = jsonDecode(response.body);

//     if (data["success"] == true) {
//       Navigator.pop(context);
//       limpiarFormulario();
//       await cargarTodo();
//     } else {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text(data["error"] ?? "No se pudo editar")),
//       );
//     }
//   }

//   Future<void> eliminarServicio(int idServicio) async {
//     final confirmar = await showDialog<bool>(
//       context: context,
//       builder: (contextDialog) {
//         return AlertDialog(
//           title: const Text("Confirmar eliminación"),
//           content: const Text("¿Está segura que desea eliminar este servicio?"),
//           actions: [
//             TextButton(
//               onPressed: () => Navigator.pop(contextDialog, false),
//               child: const Text("Cancelar"),
//             ),
//             ElevatedButton(
//               onPressed: () => Navigator.pop(contextDialog, true),
//               child: const Text("Eliminar"),
//             ),
//           ],
//         );
//       },
//     );

//     if (confirmar != true) return;

//     final response = await http.post(
//       Uri.parse("${ApiConfig.baseUrl}/servicios/eliminar_servicio.php"),
//       headers: {"Content-Type": "application/json"},
//       body: jsonEncode({
//         "idServicio": idServicio,
//       }),
//     );

//     final data = jsonDecode(response.body);

//     if (data["success"] == true) {
//       await cargarTodo();

//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text("Servicio eliminado correctamente")),
//       );
//     } else {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text(data["error"] ?? "No se pudo eliminar")),
//       );
//     }
//   }

//   void modalFormulario({Map? servicio}) {
//     limpiarFormulario();

//     if (servicio != null) {
//       idServicioEditando = int.parse(servicio["idServicio"].toString());
//       nombreController.text = servicio["nombre"].toString();
//       precioController.text = servicio["precioBase"].toString();
//       idTipoServicio = int.parse(servicio["idTipoServicio"].toString());
//     }

//     showDialog(
//       context: context,
//       builder: (_) {
//         return StatefulBuilder(
//           builder: (contextDialog, setStateDialog) {
//             return AlertDialog(
//               title: Text(
//                 servicio == null ? "Nuevo Servicio" : "Editar Servicio",
//               ),
//               content: SizedBox(
//                 width: 450,
//                 child: Column(
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     TextField(
//                       controller: nombreController,
//                       decoration: const InputDecoration(
//                         labelText: "Nombre del servicio",
//                       ),
//                     ),
//                     TextField(
//                       controller: precioController,
//                       keyboardType: TextInputType.number,
//                       decoration: const InputDecoration(
//                         labelText: "Precio base",
//                       ),
//                     ),
//                     DropdownButtonFormField<int>(
//                       value: idTipoServicio,
//                       isExpanded: true,
//                       decoration: const InputDecoration(
//                         labelText: "Tipo de servicio",
//                       ),
//                       items: tipos.map<DropdownMenuItem<int>>((t) {
//                         return DropdownMenuItem(
//                           value: int.parse(t["idTipoServicio"].toString()),
//                           child: Text(t["nombre"].toString()),
//                         );
//                       }).toList(),
//                       onChanged: (value) {
//                         setStateDialog(() {
//                           idTipoServicio = value;
//                         });
//                       },
//                     ),
//                   ],
//                 ),
//               ),
//               actions: [
//                 TextButton(
//                   onPressed: () => Navigator.pop(contextDialog),
//                   child: const Text("Cancelar"),
//                 ),
//                 ElevatedButton(
//                   onPressed: servicio == null ? crearServicio : editarServicio,
//                   child: Text(servicio == null ? "Guardar" : "Actualizar"),
//                 ),
//               ],
//             );
//           },
//         );
//       },
//     );
//   }

//   DataColumn col(String t) => DataColumn(label: Text(t));
//   DataCell cell(String t) => DataCell(Text(t));

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       color: const Color(0xfff1f5f9),
//       child: Column(
//         children: [
//           Container(
//             height: 80,
//             color: Colors.white,
//             padding: const EdgeInsets.symmetric(horizontal: 30),
//             child: Row(
//               children: [
//                 const Text(
//                   "Gestión de Servicios",
//                   style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
//                 ),
//                 const Spacer(),
//                 ElevatedButton.icon(
//                   onPressed: () => modalFormulario(),
//                   icon: const Icon(Icons.add),
//                   label: const Text("Nuevo Servicio"),
//                 ),
//               ],
//             ),
//           ),
//           Padding(
//             padding: const EdgeInsets.all(25),
//             child: Container(
//               padding: const EdgeInsets.all(20),
//               decoration: BoxDecoration(
//                 color: Colors.white,
//                 borderRadius: BorderRadius.circular(20),
//               ),
//               child: Row(
//                 children: [
//                   Expanded(
//                     child: TextField(
//                       controller: buscarController,
//                       decoration: const InputDecoration(
//                         labelText: "Buscar por servicio o tipo",
//                         prefixIcon: Icon(Icons.search),
//                       ),
//                     ),
//                   ),
//                   const SizedBox(width: 15),
//                   ElevatedButton(
//                     onPressed: buscarServicio,
//                     child: const Text("Buscar"),
//                   ),
//                   const SizedBox(width: 10),
//                   OutlinedButton(
//                     onPressed: limpiarBusqueda,
//                     child: const Text("Limpiar"),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//           Expanded(
//             child: loading
//                 ? const Center(child: CircularProgressIndicator())
//                 : SingleChildScrollView(
//                     padding: const EdgeInsets.all(25),
//                     child: Container(
//                       padding: const EdgeInsets.all(20),
//                       decoration: BoxDecoration(
//                         color: Colors.white,
//                         borderRadius: BorderRadius.circular(20),
//                       ),
//                       child: serviciosFiltrados.isEmpty
//                           ? const Center(
//                               child: Padding(
//                                 padding: EdgeInsets.all(40),
//                                 child: Text("No hay servicios registrados"),
//                               ),
//                             )
//                           : DataTable(
//                               columnSpacing: 55,
//                               columns: [
//                                 col("Servicio"),
//                                 col("Tipo"),
//                                 col("Precio Base"),
//                                 col("Acciones"),
//                               ],
//                               rows: serviciosFiltrados.map((s) {
//                                 return DataRow(
//                                   cells: [
//                                     cell(s["nombre"].toString()),
//                                     cell(s["tipoServicio"].toString()),
//                                     cell("Bs. ${s["precioBase"]}"),
//                                     DataCell(
//                                       Row(
//                                         children: [
//                                           IconButton(
//                                             icon: const Icon(
//                                               Icons.edit,
//                                               color: Colors.blue,
//                                             ),
//                                             onPressed: () {
//                                               modalFormulario(servicio: s);
//                                             },
//                                           ),
//                                           IconButton(
//                                             icon: const Icon(
//                                               Icons.delete,
//                                               color: Colors.red,
//                                             ),
//                                             onPressed: () {
//                                               eliminarServicio(
//                                                 int.parse(
//                                                   s["idServicio"].toString(),
//                                                 ),
//                                               );
//                                             },
//                                           ),
//                                         ],
//                                       ),
//                                     ),
//                                   ],
//                                 );
//                               }).toList(),
//                             ),
//                     ),
//                   ),
//           ),
//         ],
//       ),
//     );
//   }
// }
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../config/api_config.dart';

class ServiciosScreen extends StatefulWidget {
  const ServiciosScreen({super.key});

  @override
  State<ServiciosScreen> createState() => _ServiciosScreenState();
}

class _ServiciosScreenState extends State<ServiciosScreen> {
  List servicios = [];
  List serviciosFiltrados = [];
  List tipos = [];

  bool loading = true;

  int? idServicioEditando;
  int? idTipoServicio;

  final buscarController = TextEditingController();
  final nombreController = TextEditingController();
  final precioController = TextEditingController();

  @override
  void initState() {
    super.initState();
    cargarTodo();
  }

  Future<void> cargarTodo() async {
    setState(() => loading = true);
    await cargarServicios();
    await cargarDatosFormulario();
    setState(() => loading = false);
  }

  Future<void> cargarServicios() async {
    final response = await http.get(
      Uri.parse("${ApiConfig.baseUrl}/servicios/listar_servicios.php"),
    );

    final data = jsonDecode(response.body);

    if (data is List) {
      servicios = data;
      serviciosFiltrados = data;
    } else {
      servicios = [];
      serviciosFiltrados = [];
    }
  }

  Future<void> cargarDatosFormulario() async {
    final response = await http.get(
      Uri.parse("${ApiConfig.baseUrl}/servicios/datos_formulario.php"),
    );

    final data = jsonDecode(response.body);

    if (data["success"] == true) {
      tipos = data["tipos"];
    }
  }

  void limpiarFormulario() {
    idServicioEditando = null;
    idTipoServicio = null;
    nombreController.clear();
    precioController.clear();
  }

  void buscarServicio() {
    final texto = buscarController.text.toLowerCase();

    setState(() {
      serviciosFiltrados = servicios.where((s) {
        final nombre = s["nombre"].toString().toLowerCase();
        final tipo = s["tipoServicio"].toString().toLowerCase();
        return nombre.contains(texto) || tipo.contains(texto);
      }).toList();
    });
  }

  void limpiarBusqueda() {
    buscarController.clear();
    setState(() => serviciosFiltrados = servicios);
  }

  Future<void> crearServicio() async {
    if (nombreController.text.trim().isEmpty ||
        precioController.text.trim().isEmpty ||
        idTipoServicio == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Complete todos los datos")),
      );
      return;
    }

    final response = await http.post(
      Uri.parse("${ApiConfig.baseUrl}/servicios/crear_servicio.php"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "nombre": nombreController.text.trim(),
        "precioBase": double.parse(precioController.text.trim()),
        "idTipoServicio": idTipoServicio,
      }),
    );

    final data = jsonDecode(response.body);

    if (data["success"] == true) {
      Navigator.pop(context);
      limpiarFormulario();
      await cargarTodo();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(data["error"] ?? "No se pudo registrar")),
      );
    }
  }

  Future<void> editarServicio() async {
    final response = await http.post(
      Uri.parse("${ApiConfig.baseUrl}/servicios/editar_servicio.php"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "idServicio": idServicioEditando,
        "nombre": nombreController.text.trim(),
        "precioBase": double.parse(precioController.text.trim()),
        "idTipoServicio": idTipoServicio,
      }),
    );

    final data = jsonDecode(response.body);

    if (data["success"] == true) {
      Navigator.pop(context);
      limpiarFormulario();
      await cargarTodo();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(data["error"] ?? "No se pudo editar")),
      );
    }
  }

  Future<void> eliminarServicio(int idServicio) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (contextDialog) {
        return AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.warning, color: Colors.red),
              SizedBox(width: 10),
              Text("Confirmar eliminación"),
            ],
          ),
          content: const Text("¿Está segura que desea eliminar este servicio?"),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(contextDialog, false),
              child: const Text("Cancelar"),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () => Navigator.pop(contextDialog, true),
              icon: const Icon(Icons.delete),
              label: const Text("Eliminar"),
            ),
          ],
        );
      },
    );

    if (confirmar != true) return;

    final response = await http.post(
      Uri.parse("${ApiConfig.baseUrl}/servicios/eliminar_servicio.php"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "idServicio": idServicio,
      }),
    );

    final data = jsonDecode(response.body);

    if (data["success"] == true) {
      await cargarTodo();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Servicio eliminado correctamente")),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(data["error"] ?? "No se pudo eliminar")),
      );
    }
  }

  void modalFormulario({Map? servicio}) {
    limpiarFormulario();

    if (servicio != null) {
      idServicioEditando = int.parse(servicio["idServicio"].toString());
      nombreController.text = servicio["nombre"].toString();
      precioController.text = servicio["precioBase"].toString();
      idTipoServicio = int.parse(servicio["idTipoServicio"].toString());
    }

    showDialog(
      context: context,
      builder: (_) {
        return StatefulBuilder(
          builder: (contextDialog, setStateDialog) {
            return AlertDialog(
              title: Row(
                children: [
                  Icon(
                    servicio == null ? Icons.add_circle : Icons.edit,
                    color: Colors.orange,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    servicio == null ? "Nuevo Servicio" : "Editar Servicio",
                  ),
                ],
              ),
              content: SizedBox(
                width: 500,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nombreController,
                      decoration: const InputDecoration(
                        labelText: "Nombre del servicio",
                        prefixIcon: Icon(Icons.build_circle),
                      ),
                    ),
                    TextField(
                      controller: precioController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: "Precio base",
                        prefixIcon: Icon(Icons.payments),
                      ),
                    ),
                    DropdownButtonFormField<int>(
                      value: idTipoServicio,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: "Tipo de servicio",
                        prefixIcon: Icon(Icons.category),
                      ),
                      items: tipos.map<DropdownMenuItem<int>>((t) {
                        return DropdownMenuItem(
                          value: int.parse(t["idTipoServicio"].toString()),
                          child: Text(t["nombre"].toString()),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setStateDialog(() {
                          idTipoServicio = value;
                        });
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(contextDialog),
                  child: const Text("Cancelar"),
                ),
                ElevatedButton.icon(
                  onPressed: servicio == null ? crearServicio : editarServicio,
                  icon: const Icon(Icons.save),
                  label: Text(servicio == null ? "Guardar" : "Actualizar"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void modalDetalle(Map s) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.visibility, color: Colors.blue),
            SizedBox(width: 10),
            Text("Detalle del Servicio"),
          ],
        ),
        content: SizedBox(
          width: 480,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircleAvatar(
                radius: 42,
                backgroundColor: Color(0xffffedd5),
                child: Icon(
                  Icons.miscellaneous_services,
                  size: 44,
                  color: Colors.orange,
                ),
              ),
              const SizedBox(height: 16),
              detalleItem("Servicio", s["nombre"].toString()),
              detalleItem("Tipo", s["tipoServicio"].toString()),
              detalleItem("Precio base", "Bs. ${s["precioBase"]}"),
              detalleItem("ID Servicio", s["idServicio"].toString()),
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
              modalFormulario(servicio: s);
            },
            icon: const Icon(Icons.edit),
            label: const Text("Editar"),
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
            width: 120,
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

  Widget chipTipo(String tipo) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.blue.withOpacity(0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        tipo,
        style: const TextStyle(
          color: Colors.blue,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget tablaServicios() {
    return DataTable(
      columnSpacing: 40,
      columns: const [
        DataColumn(label: Text("Servicio")),
        DataColumn(label: Text("Tipo")),
        DataColumn(label: Text("Precio Base")),
        DataColumn(label: Text("Acciones")),
      ],
      rows: serviciosFiltrados.map((s) {
        return DataRow(
          cells: [
            DataCell(
              SizedBox(
                width: 230,
                child: Text(
                  s["nombre"].toString(),
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
            DataCell(chipTipo(s["tipoServicio"].toString())),
            DataCell(
              Text(
                "Bs. ${s["precioBase"]}",
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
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
                    onPressed: () => modalDetalle(s),
                  ),
                  IconButton(
                    tooltip: "Editar",
                    icon: const Icon(Icons.edit, color: Colors.orange),
                    onPressed: () => modalFormulario(servicio: s),
                  ),
                  IconButton(
                    tooltip: "Eliminar",
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () {
                      eliminarServicio(
                        int.parse(s["idServicio"].toString()),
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

  double totalPrecios() {
    double total = 0;
    for (final s in servicios) {
      total += double.tryParse(s["precioBase"].toString()) ?? 0;
    }
    return total;
  }

  DataColumn col(String t) => DataColumn(label: Text(t));
  DataCell cell(String t) => DataCell(Text(t));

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
                        "Gestión de Servicios",
                        style: TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Spacer(),
                      ElevatedButton.icon(
                        onPressed: () => modalFormulario(),
                        icon: const Icon(Icons.add),
                        label: const Text("Nuevo Servicio"),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      tarjetaResumen(
                        "Servicios registrados",
                        servicios.length.toString(),
                        Icons.miscellaneous_services,
                        Colors.blue,
                      ),
                      const SizedBox(width: 14),
                      tarjetaResumen(
                        "Resultado búsqueda",
                        serviciosFiltrados.length.toString(),
                        Icons.search,
                        Colors.orange,
                      ),
                      const SizedBox(width: 14),
                      tarjetaResumen(
                        "Valor referencial",
                        "Bs. ${totalPrecios().toStringAsFixed(2)}",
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
                        Expanded(
                          child: TextField(
                            controller: buscarController,
                            decoration: const InputDecoration(
                              labelText: "Buscar por servicio o tipo",
                              prefixIcon: Icon(Icons.search),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        ElevatedButton(
                          onPressed: buscarServicio,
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
                    child: serviciosFiltrados.isEmpty
                        ? const Padding(
                            padding: EdgeInsets.all(40),
                            child: Center(
                              child: Text("No hay servicios registrados"),
                            ),
                          )
                        : SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: tablaServicios(),
                          ),
                  ),
                ],
              ),
            ),
    );
  }
}