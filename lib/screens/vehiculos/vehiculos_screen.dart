// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;
// import '../../config/api_config.dart';

// class VehiculosScreen extends StatefulWidget {
//   const VehiculosScreen({super.key});

//   @override
//   State<VehiculosScreen> createState() => _VehiculosScreenState();
// }

// class _VehiculosScreenState extends State<VehiculosScreen> {
//   List vehiculos = [];
//   List vehiculosFiltrados = [];
//   List clientes = [];
//   List modelos = [];
//   List tipos = [];

//   bool loading = true;
//   bool guardando = false;

//   int? idPropietario;
//   int? idModelo;
//   int? idTipoVehiculo;
//   int? idVehiculoEditando;

//   String combustible = "Gasolina";

//   final placaController = TextEditingController();
//   final colorPlacaController = TextEditingController();
//   final anioController = TextEditingController();
//   final chasisController = TextEditingController();
//   final observacionesController = TextEditingController();
//   final buscarPlacaController = TextEditingController();

//   @override
//   void initState() {
//     super.initState();
//     cargarTodo();
//   }

//   Future<void> cargarTodo() async {
//     setState(() => loading = true);
//     await cargarVehiculos();
//     await cargarDatosFormulario();
//     setState(() => loading = false);
//   }

//   Future<void> cargarVehiculos() async {
//     try {
//       final response = await http.get(
//         Uri.parse("${ApiConfig.baseUrl}/vehiculos/listar_vehiculos.php"),
//       );

//       final data = jsonDecode(response.body);

//       if (data is List) {
//         vehiculos = data;
//         vehiculosFiltrados = data;
//       } else {
//         vehiculos = [];
//         vehiculosFiltrados = [];
//       }
//     } catch (e) {
//       vehiculos = [];
//       vehiculosFiltrados = [];
//     }
//   }

//   Future<void> cargarDatosFormulario() async {
//     try {
//       final response = await http.get(
//         Uri.parse("${ApiConfig.baseUrl}/vehiculos/datos_formulario.php"),
//       );

//       final data = jsonDecode(response.body);

//       if (data["success"] == true) {
//         clientes = data["clientes"];
//         modelos = data["modelos"];
//         tipos = data["tipos"];
//       }
//     } catch (e) {
//       clientes = [];
//       modelos = [];
//       tipos = [];
//     }
//   }

//   void limpiarFormulario() {
//     idVehiculoEditando = null;
//     idPropietario = null;
//     idModelo = null;
//     idTipoVehiculo = null;
//     combustible = "Gasolina";
//     placaController.clear();
//     colorPlacaController.clear();
//     anioController.clear();
//     chasisController.clear();
//     observacionesController.clear();
//   }

//   void buscarVehiculo() {
//     final texto = buscarPlacaController.text.toLowerCase();

//     setState(() {
//       vehiculosFiltrados = vehiculos.where((v) {
//         return v["placa"].toString().toLowerCase().contains(texto) ||
//             v["marca"].toString().toLowerCase().contains(texto) ||
//             v["modelo"].toString().toLowerCase().contains(texto);
//       }).toList();
//     });
//   }

//   void limpiarBusqueda() {
//     buscarPlacaController.clear();
//     setState(() => vehiculosFiltrados = vehiculos);
//   }

//   Future<void> crearVehiculo() async {
//     if (idPropietario == null ||
//         idModelo == null ||
//         idTipoVehiculo == null ||
//         placaController.text.trim().isEmpty ||
//         colorPlacaController.text.trim().isEmpty ||
//         anioController.text.trim().isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text("Complete los datos obligatorios")),
//       );
//       return;
//     }

//     final response = await http.post(
//       Uri.parse("${ApiConfig.baseUrl}/vehiculos/crear_vehiculo.php"),
//       headers: {"Content-Type": "application/json"},
//       body: jsonEncode({
//         "placa": placaController.text.trim(),
//         "colorPlaca": colorPlacaController.text.trim(),
//         "anio": int.parse(anioController.text.trim()),
//         "combustible": combustible,
//         "chasis": chasisController.text.trim().isEmpty
//             ? null
//             : chasisController.text.trim(),
//         "idModelo": idModelo,
//         "idTipoVehiculo": idTipoVehiculo,
//         "idPropietario": idPropietario,
//         "observaciones": observacionesController.text.trim(),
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

//   Future<void> editarVehiculo() async {
//     final response = await http.post(
//       Uri.parse("${ApiConfig.baseUrl}/vehiculos/editar_vehiculo.php"),
//       headers: {"Content-Type": "application/json"},
//       body: jsonEncode({
//         "idVehiculo": idVehiculoEditando,
//         "placa": placaController.text.trim(),
//         "colorPlaca": colorPlacaController.text.trim(),
//         "anio": int.parse(anioController.text.trim()),
//         "combustible": combustible,
//         "chasis": chasisController.text.trim().isEmpty
//             ? null
//             : chasisController.text.trim(),
//         "idModelo": idModelo,
//         "idTipoVehiculo": idTipoVehiculo,
//         "idPropietario": idPropietario,
//         "observaciones": observacionesController.text.trim(),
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

// Future<void> eliminarVehiculo(int idVehiculo) async {
//   final confirmar = await showDialog<bool>(
//     context: context,
//     builder: (contextDialog) {
//       return AlertDialog(
//         title: const Text("Confirmar eliminación"),
//         content: const Text("¿Está segura que desea eliminar este vehículo?"),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(contextDialog, false),
//             child: const Text("Cancelar"),
//           ),
//           ElevatedButton(
//             onPressed: () => Navigator.pop(contextDialog, true),
//             child: const Text("Eliminar"),
//           ),
//         ],
//       );
//     },
//   );

//   if (confirmar != true) return;

//   final response = await http.post(
//     Uri.parse("${ApiConfig.baseUrl}/vehiculos/eliminar_vehiculo.php"),
//     headers: {"Content-Type": "application/json"},
//     body: jsonEncode({
//       "idVehiculo": idVehiculo,
//     }),
//   );

//   final data = jsonDecode(response.body);

//   if (data["success"] == true) {
//     setState(() {
//       vehiculos.removeWhere(
//         (v) => int.parse(v["idVehiculo"].toString()) == idVehiculo,
//       );

//       vehiculosFiltrados.removeWhere(
//         (v) => int.parse(v["idVehiculo"].toString()) == idVehiculo,
//       );
//     });

//     ScaffoldMessenger.of(context).showSnackBar(
//       const SnackBar(
//         content: Text("Vehículo eliminado correctamente"),
//       ),
//     );
//   } else {
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text(data["error"] ?? "No se pudo eliminar"),
//       ),
//     );
//   }
// }

//   void modalFormulario({Map? vehiculo}) {
//     limpiarFormulario();

//     if (vehiculo != null) {
//       idVehiculoEditando = int.parse(vehiculo["idVehiculo"].toString());
//       placaController.text = vehiculo["placa"].toString();
//       colorPlacaController.text = vehiculo["colorPlaca"].toString();
//       anioController.text = vehiculo["anio"].toString();
//       combustible = vehiculo["combustible"].toString();
//       chasisController.text = vehiculo["chasis"]?.toString() ?? "";
//       observacionesController.text =
//           vehiculo["observaciones"]?.toString() ?? "";
//       idModelo = int.parse(vehiculo["idModelo"].toString());
//       idTipoVehiculo = int.parse(vehiculo["idTipoVehiculo"].toString());
//       idPropietario = int.parse(vehiculo["idPropietario"].toString());
//     }

//     showDialog(
//       context: context,
//       builder: (_) {
//         return StatefulBuilder(
//           builder: (contextDialog, setStateDialog) {
//             return AlertDialog(
//               title: Text(
//                 vehiculo == null ? "Nuevo Vehículo" : "Editar Vehículo",
//               ),
//               content: SizedBox(
//                 width: 480,
//                 child: SingleChildScrollView(
//                   child: Column(
//                     children: [
//                       DropdownButtonFormField<int>(
//                         value: idPropietario,
//                         isExpanded: true,
//                         decoration: const InputDecoration(
//                           labelText: "Cliente propietario",
//                         ),
//                         items: clientes.map<DropdownMenuItem<int>>((c) {
//                           return DropdownMenuItem(
//                             value: int.parse(c["idPersona"].toString()),
//                             child: Text(
//                               "${c["nombres"]} ${c["apellidoPaterno"]}",
//                             ),
//                           );
//                         }).toList(),
//                         onChanged: (value) {
//                           setStateDialog(() => idPropietario = value);
//                         },
//                       ),
//                       DropdownButtonFormField<int>(
//                         value: idModelo,
//                         isExpanded: true,
//                         decoration: const InputDecoration(
//                           labelText: "Marca / Modelo",
//                         ),
//                         items: modelos.map<DropdownMenuItem<int>>((m) {
//                           return DropdownMenuItem(
//                             value: int.parse(m["idModelo"].toString()),
//                             child: Text("${m["marca"]} - ${m["modelo"]}"),
//                           );
//                         }).toList(),
//                         onChanged: (value) {
//                           setStateDialog(() => idModelo = value);
//                         },
//                       ),
//                       DropdownButtonFormField<int>(
//                         value: idTipoVehiculo,
//                         isExpanded: true,
//                         decoration: const InputDecoration(
//                           labelText: "Tipo de vehículo",
//                         ),
//                         items: tipos.map<DropdownMenuItem<int>>((t) {
//                           return DropdownMenuItem(
//                             value: int.parse(t["idTipoVehiculo"].toString()),
//                             child: Text(t["nombre"]),
//                           );
//                         }).toList(),
//                         onChanged: (value) {
//                           setStateDialog(() => idTipoVehiculo = value);
//                         },
//                       ),
//                       TextField(
//                         controller: placaController,
//                         decoration: const InputDecoration(labelText: "Placa"),
//                       ),
//                       TextField(
//                         controller: colorPlacaController,
//                         decoration:
//                             const InputDecoration(labelText: "Color placa"),
//                       ),
//                       TextField(
//                         controller: anioController,
//                         keyboardType: TextInputType.number,
//                         decoration: const InputDecoration(labelText: "Año"),
//                       ),
//                       DropdownButtonFormField<String>(
//                         value: combustible,
//                         isExpanded: true,
//                         decoration:
//                             const InputDecoration(labelText: "Combustible"),
//                         items: const [
//                           DropdownMenuItem(
//                               value: "Gasolina", child: Text("Gasolina")),
//                           DropdownMenuItem(
//                               value: "Diesel", child: Text("Diesel")),
//                           DropdownMenuItem(value: "Gas", child: Text("Gas")),
//                           DropdownMenuItem(
//                               value: "Hibrido", child: Text("Híbrido")),
//                           DropdownMenuItem(
//                               value: "Electrico", child: Text("Eléctrico")),
//                         ],
//                         onChanged: (value) {
//                           setStateDialog(() => combustible = value!);
//                         },
//                       ),
//                       TextField(
//                         controller: chasisController,
//                         decoration: const InputDecoration(labelText: "Chasis"),
//                       ),
//                       TextField(
//                         controller: observacionesController,
//                         decoration:
//                             const InputDecoration(labelText: "Observaciones"),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//               actions: [
//                 TextButton(
//                   onPressed: () => Navigator.pop(contextDialog),
//                   child: const Text("Cancelar"),
//                 ),
//                 ElevatedButton(
//                   onPressed:
//                       vehiculo == null ? crearVehiculo : editarVehiculo,
//                   child: Text(vehiculo == null ? "Guardar" : "Actualizar"),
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

//  // @override
//   // Widget build(BuildContext context) {
//   //   return Container(
//   //     color: const Color(0xfff1f5f9),
//   //     child: Column(
//   //       children: [
//   //         Container(
//   //           height: 80,
//   //           color: Colors.white,
//   //           padding: const EdgeInsets.symmetric(horizontal: 30),
//   //           child: Row(
//   //             children: [
//   //               const Text(
//   //                 "Gestión de Vehículos",
//   //                 style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
//   //               ),
//   //               const Spacer(),
//   //               ElevatedButton.icon(
//   //                 onPressed: () => modalFormulario(),
//   //                 icon: const Icon(Icons.add),
//   //                 label: const Text("Nuevo Vehículo"),
//   //               ),
//   //             ],
//   //           ),
//   //         ),

//   //         Padding(
//   //           padding: const EdgeInsets.all(25),
//   //           child: Container(
//   //             padding: const EdgeInsets.all(20),
//   //             decoration: BoxDecoration(
//   //               color: Colors.white,
//   //               borderRadius: BorderRadius.circular(20),
//   //             ),
//   //             child: Row(
//   //               children: [
//   //                 Expanded(
//   //                   child: TextField(
//   //                     controller: buscarPlacaController,
//   //                     decoration: const InputDecoration(
//   //                       labelText: "Buscar por placa, marca o modelo",
//   //                       prefixIcon: Icon(Icons.search),
//   //                     ),
//   //                   ),
//   //                 ),
//   //                 const SizedBox(width: 15),
//   //                 ElevatedButton(
//   //                   onPressed: buscarVehiculo,
//   //                   child: const Text("Buscar"),
//   //                 ),
//   //                 const SizedBox(width: 10),
//   //                 OutlinedButton(
//   //                   onPressed: limpiarBusqueda,
//   //                   child: const Text("Limpiar"),
//   //                 ),
//   //               ],
//   //             ),
//   //           ),
//   //         ),

//   //         Expanded(
//   //           child: loading
//   //               ? const Center(child: CircularProgressIndicator())
//   //               : SingleChildScrollView(
//   //                   padding: const EdgeInsets.all(25),
//   //                   child: Container(
//   //                     padding: const EdgeInsets.all(20),
//   //                     decoration: BoxDecoration(
//   //                       color: Colors.white,
//   //                       borderRadius: BorderRadius.circular(20),
//   //                     ),
//   //                     child: vehiculosFiltrados.isEmpty
//   //                         ? const Center(
//   //                             child: Padding(
//   //                               padding: EdgeInsets.all(40),
//   //                               child: Text("No hay vehículos registrados"),
//   //                             ),
//   //                           )
//   //                         : SingleChildScrollView(
//   //                             scrollDirection: Axis.horizontal,
//   //                             child: DataTable(
//   //                             columnSpacing: 42,
//   //                             headingRowHeight: 55,
//   //                             dataRowMinHeight: 58,
//   //                             dataRowMaxHeight: 64,
//   //                             columns: [
//   //                               col("Placa"),
//   //                               col("Marca"),
//   //                               col("Modelo"),
//   //                               col("Tipo"),
//   //                               col("Color"),
//   //                               col("Combustible"),
//   //                               col("Propietario"),
//   //                               col("Acciones"),
//   //                             ],
//   //                             rows: vehiculosFiltrados.map((v) {
//   //                               return DataRow(
//   //                                 cells: [
//   //                                   cell(v["placa"].toString()),
//   //                                   cell(v["marca"].toString()),
//   //                                   cell(v["modelo"].toString()),
//   //                                   cell(v["tipoVehiculo"].toString()),
//   //                                   cell(v["colorPlaca"].toString()),
//   //                                   cell(v["combustible"].toString()),
//   //                                   cell("${v["nombres"]} ${v["apellidoPaterno"]}"),
//   //                                   DataCell(
//   //                                     SizedBox(
//   //                                       width: 110,
//   //                                       child: Row(
//   //                                         children: [
//   //                                           IconButton(
//   //                                             tooltip: "Editar",
//   //                                             icon: const Icon(Icons.edit, color: Colors.blue),
//   //                                             onPressed: () {
//   //                                               modalFormulario(vehiculo: v);
//   //                                             },
//   //                                           ),
//   //                                           IconButton(
//   //                                             tooltip: "Eliminar",
//   //                                             icon: const Icon(Icons.delete, color: Colors.red),
//   //                                             onPressed: () {
//   //                                               eliminarVehiculo(
//   //                                                 int.parse(v["idVehiculo"].toString()),
//   //                                               );
//   //                                             },
//   //                                           ),
//   //                                         ],
//   //                                       ),
//   //                                     ),
//   //                                   ),
//   //                                 ],
//   //                               );
//   //                             }).toList(),
//   //                           ),
//   //                           ),
//   //                   ),
//   //                 ),
//   //         ),
//   //       ],
//   //     ),
//   //   );
 
//  // }
 
// }
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../config/api_config.dart';

class VehiculosScreen extends StatefulWidget {
  const VehiculosScreen({super.key});

  @override
  State<VehiculosScreen> createState() => _VehiculosScreenState();
}

class _VehiculosScreenState extends State<VehiculosScreen> {
  List vehiculos = [];
  List vehiculosFiltrados = [];
  List clientes = [];
  List modelos = [];
  List tipos = [];

  bool loading = true;

  int? idPropietario;
  int? idModelo;
  int? idTipoVehiculo;
  int? idVehiculoEditando;

  String combustible = "Gasolina";

  final placaController = TextEditingController();
  final colorPlacaController = TextEditingController();
  final anioController = TextEditingController();
  final chasisController = TextEditingController();
  final observacionesController = TextEditingController();
  final buscarPlacaController = TextEditingController();

  @override
  void initState() {
    super.initState();
    cargarTodo();
  }

  Future<void> cargarTodo() async {
    setState(() => loading = true);
    await cargarVehiculos();
    await cargarDatosFormulario();
    setState(() => loading = false);
  }

  Future<void> cargarVehiculos() async {
    try {
      final response = await http.get(
        Uri.parse("${ApiConfig.baseUrl}/vehiculos/listar_vehiculos.php"),
      );
      final data = jsonDecode(response.body);

      if (data is List) {
        vehiculos = data;
        vehiculosFiltrados = data;
      } else {
        vehiculos = [];
        vehiculosFiltrados = [];
      }
    } catch (e) {
      vehiculos = [];
      vehiculosFiltrados = [];
    }
  }

  Future<void> cargarDatosFormulario() async {
    try {
      final response = await http.get(
        Uri.parse("${ApiConfig.baseUrl}/vehiculos/datos_formulario.php"),
      );
      final data = jsonDecode(response.body);

      if (data["success"] == true) {
        clientes = data["clientes"];
        modelos = data["modelos"];
        tipos = data["tipos"];
      }
    } catch (e) {
      clientes = [];
      modelos = [];
      tipos = [];
    }
  }

  void limpiarFormulario() {
    idVehiculoEditando = null;
    idPropietario = null;
    idModelo = null;
    idTipoVehiculo = null;
    combustible = "Gasolina";
    placaController.clear();
    colorPlacaController.clear();
    anioController.clear();
    chasisController.clear();
    observacionesController.clear();
  }

  void buscarVehiculo() {
    final texto = buscarPlacaController.text.toLowerCase();

    setState(() {
      vehiculosFiltrados = vehiculos.where((v) {
        return v["placa"].toString().toLowerCase().contains(texto) ||
            v["marca"].toString().toLowerCase().contains(texto) ||
            v["modelo"].toString().toLowerCase().contains(texto);
      }).toList();
    });
  }

  void limpiarBusqueda() {
    buscarPlacaController.clear();
    setState(() => vehiculosFiltrados = vehiculos);
  }

  Future<void> crearVehiculo() async {
    if (idPropietario == null ||
        idModelo == null ||
        idTipoVehiculo == null ||
        placaController.text.trim().isEmpty ||
        colorPlacaController.text.trim().isEmpty ||
        anioController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Complete los datos obligatorios")),
      );
      return;
    }

    final response = await http.post(
      Uri.parse("${ApiConfig.baseUrl}/vehiculos/crear_vehiculo.php"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "placa": placaController.text.trim(),
        "colorPlaca": colorPlacaController.text.trim(),
        "anio": int.parse(anioController.text.trim()),
        "combustible": combustible,
        "chasis":
            chasisController.text.trim().isEmpty ? null : chasisController.text.trim(),
        "idModelo": idModelo,
        "idTipoVehiculo": idTipoVehiculo,
        "idPropietario": idPropietario,
        "observaciones": observacionesController.text.trim(),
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

  Future<void> editarVehiculo() async {
    final response = await http.post(
      Uri.parse("${ApiConfig.baseUrl}/vehiculos/editar_vehiculo.php"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "idVehiculo": idVehiculoEditando,
        "placa": placaController.text.trim(),
        "colorPlaca": colorPlacaController.text.trim(),
        "anio": int.parse(anioController.text.trim()),
        "combustible": combustible,
        "chasis":
            chasisController.text.trim().isEmpty ? null : chasisController.text.trim(),
        "idModelo": idModelo,
        "idTipoVehiculo": idTipoVehiculo,
        "idPropietario": idPropietario,
        "observaciones": observacionesController.text.trim(),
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

  Future<void> eliminarVehiculo(int idVehiculo) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (contextDialog) {
        return AlertDialog(
          title: const Text("Confirmar eliminación"),
          content: const Text("¿Está segura que desea eliminar este vehículo?"),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(contextDialog, false),
              child: const Text("Cancelar"),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(contextDialog, true),
              child: const Text("Eliminar"),
            ),
          ],
        );
      },
    );

    if (confirmar != true) return;

    final response = await http.post(
      Uri.parse("${ApiConfig.baseUrl}/vehiculos/eliminar_vehiculo.php"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"idVehiculo": idVehiculo}),
    );

    final data = jsonDecode(response.body);

    if (data["success"] == true) {
      setState(() {
        vehiculos.removeWhere(
          (v) => int.parse(v["idVehiculo"].toString()) == idVehiculo,
        );
        vehiculosFiltrados.removeWhere(
          (v) => int.parse(v["idVehiculo"].toString()) == idVehiculo,
        );
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Vehículo eliminado correctamente")),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(data["error"] ?? "No se pudo eliminar")),
      );
    }
  }

  void modalFormulario({Map? vehiculo}) {
    limpiarFormulario();

    if (vehiculo != null) {
      idVehiculoEditando = int.parse(vehiculo["idVehiculo"].toString());
      placaController.text = vehiculo["placa"].toString();
      colorPlacaController.text = vehiculo["colorPlaca"].toString();
      anioController.text = vehiculo["anio"].toString();
      combustible = vehiculo["combustible"].toString();
      chasisController.text = vehiculo["chasis"]?.toString() ?? "";
      observacionesController.text = vehiculo["observaciones"]?.toString() ?? "";
      idModelo = int.parse(vehiculo["idModelo"].toString());
      idTipoVehiculo = int.parse(vehiculo["idTipoVehiculo"].toString());
      idPropietario = int.parse(vehiculo["idPropietario"].toString());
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
                    vehiculo == null ? Icons.add_circle : Icons.edit,
                    color: Colors.blue,
                  ),
                  const SizedBox(width: 10),
                  Text(vehiculo == null ? "Nuevo Vehículo" : "Editar Vehículo"),
                ],
              ),
              content: SizedBox(
                width: 540,
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      DropdownButtonFormField<int>(
                        value: idPropietario,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: "Cliente propietario",
                          prefixIcon: Icon(Icons.person),
                        ),
                        items: clientes.map<DropdownMenuItem<int>>((c) {
                          return DropdownMenuItem(
                            value: int.parse(c["idPersona"].toString()),
                            child: Text("${c["nombres"]} ${c["apellidoPaterno"]}"),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setStateDialog(() => idPropietario = value);
                        },
                      ),
                      DropdownButtonFormField<int>(
                        value: idModelo,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: "Marca / Modelo",
                          prefixIcon: Icon(Icons.directions_car),
                        ),
                        items: modelos.map<DropdownMenuItem<int>>((m) {
                          return DropdownMenuItem(
                            value: int.parse(m["idModelo"].toString()),
                            child: Text("${m["marca"]} - ${m["modelo"]}"),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setStateDialog(() => idModelo = value);
                        },
                      ),
                      DropdownButtonFormField<int>(
                        value: idTipoVehiculo,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: "Tipo de vehículo",
                          prefixIcon: Icon(Icons.category),
                        ),
                        items: tipos.map<DropdownMenuItem<int>>((t) {
                          return DropdownMenuItem(
                            value: int.parse(t["idTipoVehiculo"].toString()),
                            child: Text(t["nombre"]),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setStateDialog(() => idTipoVehiculo = value);
                        },
                      ),
                      campo(placaController, "Placa", Icons.pin),
                      campo(colorPlacaController, "Color placa", Icons.palette),
                      campo(anioController, "Año", Icons.calendar_month, numero: true),
                      DropdownButtonFormField<String>(
                        value: combustible,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: "Combustible",
                          prefixIcon: Icon(Icons.local_gas_station),
                        ),
                        items: const [
                          DropdownMenuItem(value: "Gasolina", child: Text("Gasolina")),
                          DropdownMenuItem(value: "Diesel", child: Text("Diesel")),
                          DropdownMenuItem(value: "Gas", child: Text("Gas")),
                          DropdownMenuItem(value: "Hibrido", child: Text("Híbrido")),
                          DropdownMenuItem(value: "Electrico", child: Text("Eléctrico")),
                        ],
                        onChanged: (value) {
                          setStateDialog(() => combustible = value!);
                        },
                      ),
                      campo(chasisController, "Chasis", Icons.numbers),
                      campo(observacionesController, "Observaciones", Icons.note_alt),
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
                  onPressed: vehiculo == null ? crearVehiculo : editarVehiculo,
                  icon: const Icon(Icons.save),
                  label: Text(vehiculo == null ? "Guardar" : "Actualizar"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget campo(
    TextEditingController controller,
    String label,
    IconData icon, {
    bool numero = false,
  }) {
    return TextField(
      controller: controller,
      keyboardType: numero ? TextInputType.number : TextInputType.text,
      decoration: InputDecoration(labelText: label, prefixIcon: Icon(icon)),
    );
  }

  void modalDetalle(Map v) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.visibility, color: Colors.blue),
            SizedBox(width: 10),
            Text("Detalle del Vehículo"),
          ],
        ),
        content: SizedBox(
          width: 520,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircleAvatar(
                radius: 42,
                backgroundColor: Color(0xffdbeafe),
                child: Icon(Icons.directions_car, size: 45, color: Colors.blue),
              ),
              const SizedBox(height: 16),
              detalle("Placa", v["placa"].toString()),
              detalle("Marca", v["marca"].toString()),
              detalle("Modelo", v["modelo"].toString()),
              detalle("Tipo", v["tipoVehiculo"].toString()),
              detalle("Color placa", v["colorPlaca"].toString()),
              detalle("Año", v["anio"].toString()),
              detalle("Combustible", v["combustible"].toString()),
              detalle("Chasis", v["chasis"]?.toString() ?? "No registrado"),
              detalle("Propietario", "${v["nombres"]} ${v["apellidoPaterno"]}"),
              detalle("Observaciones", v["observaciones"]?.toString() ?? "Sin observaciones"),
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
              modalFormulario(vehiculo: v);
            },
            icon: const Icon(Icons.edit),
            label: const Text("Editar"),
          ),
        ],
      ),
    );
  }

  Widget detalle(String titulo, String valor) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 11),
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
          Expanded(child: Text(valor)),
        ],
      ),
    );
  }

  Widget resumen(String titulo, String valor, IconData icono, Color color) {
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
              backgroundColor: color.withOpacity(0.14),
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

  Widget chipCombustible(String valor) {
    Color color = Colors.blue;

    if (valor == "Diesel") color = Colors.orange;
    if (valor == "Gas") color = Colors.green;
    if (valor == "Electrico") color = Colors.purple;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: color.withOpacity(0.14),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        valor,
        style: TextStyle(color: color, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget tablaVehiculos() {
    return DataTable(
      columnSpacing: 28,
      columns: const [
        DataColumn(label: Text("Placa")),
        DataColumn(label: Text("Marca")),
        DataColumn(label: Text("Modelo")),
        DataColumn(label: Text("Tipo")),
        DataColumn(label: Text("Color")),
        DataColumn(label: Text("Combustible")),
        DataColumn(label: Text("Propietario")),
        DataColumn(label: Text("Acciones")),
      ],
      rows: vehiculosFiltrados.map((v) {
        return DataRow(
          cells: [
            DataCell(
              Text(
                v["placa"].toString(),
                style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue),
              ),
            ),
            DataCell(Text(v["marca"].toString())),
            DataCell(Text(v["modelo"].toString())),
            DataCell(Text(v["tipoVehiculo"].toString())),
            DataCell(Text(v["colorPlaca"].toString())),
            DataCell(chipCombustible(v["combustible"].toString())),
            DataCell(
              SizedBox(
                width: 180,
                child: Text(
                  "${v["nombres"]} ${v["apellidoPaterno"]}",
                  overflow: TextOverflow.ellipsis,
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
                    onPressed: () => modalDetalle(v),
                  ),
                  IconButton(
                    tooltip: "Editar",
                    icon: const Icon(Icons.edit, color: Colors.orange),
                    onPressed: () => modalFormulario(vehiculo: v),
                  ),
                  IconButton(
                    tooltip: "Eliminar",
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () {
                      eliminarVehiculo(
                        int.parse(v["idVehiculo"].toString()),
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
                        "Gestión de Vehículos",
                        style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
                      ),
                      const Spacer(),
                      ElevatedButton.icon(
                        onPressed: () => modalFormulario(),
                        icon: const Icon(Icons.add),
                        label: const Text("Nuevo Vehículo"),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      resumen(
                        "Vehículos registrados",
                        vehiculos.length.toString(),
                        Icons.directions_car,
                        Colors.blue,
                      ),
                      const SizedBox(width: 14),
                      resumen(
                        "Clientes",
                        clientes.length.toString(),
                        Icons.people,
                        Colors.green,
                      ),
                      const SizedBox(width: 14),
                      resumen(
                        "Resultado búsqueda",
                        vehiculosFiltrados.length.toString(),
                        Icons.search,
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
                            controller: buscarPlacaController,
                            decoration: const InputDecoration(
                              labelText: "Buscar por placa, marca o modelo",
                              prefixIcon: Icon(Icons.search),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        ElevatedButton(
                          onPressed: buscarVehiculo,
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
                    child: vehiculosFiltrados.isEmpty
                        ? const Padding(
                            padding: EdgeInsets.all(40),
                            child: Center(child: Text("No hay vehículos registrados")),
                          )
                        : SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: tablaVehiculos(),
                          ),
                  ),
                ],
              ),
            ),
    );
  }
}