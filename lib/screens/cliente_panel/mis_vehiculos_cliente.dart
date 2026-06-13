// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;
// import '../../config/api_config.dart';

// class MisVehiculosCliente extends StatefulWidget {
//   final Map usuario;

//   const MisVehiculosCliente({
//     super.key,
//     required this.usuario,
//   });

//   @override
//   State<MisVehiculosCliente> createState() => _MisVehiculosClienteState();
// }

// class _MisVehiculosClienteState extends State<MisVehiculosCliente> {
//   List vehiculos = [];
//   List filtrados = [];
//   List modelos = [];
//   List tipos = [];

//   bool loading = true;

//   int? idModelo;
//   int? idTipoVehiculo;

//   final buscarController = TextEditingController();
//   final placaController = TextEditingController();
//   final colorPlacaController = TextEditingController();
//   final anioController = TextEditingController();
//   final chasisController = TextEditingController();
//   final observacionesController = TextEditingController();

//   String combustible = "Gasolina";

//   int get idPersona {
//     return int.parse(widget.usuario["idPersona"].toString());
//   }

//   @override
//   void initState() {
//     super.initState();
//     cargarTodo();
//   }

//   Future<void> cargarTodo() async {
//     setState(() => loading = true);
//     await cargarVehiculos();
//     await cargarFormulario();
//     setState(() => loading = false);
//   }

//   Future<void> cargarVehiculos() async {
//     final response = await http.get(
//       Uri.parse(
//         "${ApiConfig.baseUrl}/cliente/listar_mis_vehiculos.php?idPersona=$idPersona",
//       ),
//     );

//     final data = jsonDecode(response.body);

//     if (data is List) {
//       vehiculos = data;
//       filtrados = data;
//     }
//   }

//   Future<void> cargarFormulario() async {
//     final response = await http.get(
//       Uri.parse("${ApiConfig.baseUrl}/cliente/datos_vehiculo_cliente.php"),
//     );

//     final data = jsonDecode(response.body);

//     if (data["success"] == true) {
//       modelos = data["modelos"];
//       tipos = data["tipos"];
//     }
//   }

//   void buscar() {
//     final texto = buscarController.text.toLowerCase();

//     setState(() {
//       filtrados = vehiculos.where((v) {
//         return v["placa"].toString().toLowerCase().contains(texto) ||
//             v["marca"].toString().toLowerCase().contains(texto) ||
//             v["modelo"].toString().toLowerCase().contains(texto);
//       }).toList();
//     });
//   }

//   void limpiar() {
//     buscarController.clear();
//     setState(() => filtrados = vehiculos);
//   }

//   void limpiarFormulario() {
//     placaController.clear();
//     colorPlacaController.clear();
//     anioController.clear();
//     chasisController.clear();
//     observacionesController.clear();
//     combustible = "Gasolina";
//     idModelo = null;
//     idTipoVehiculo = null;
//   }

//   Future<void> guardarVehiculo() async {
//     final response = await http.post(
//       Uri.parse("${ApiConfig.baseUrl}/cliente/crear_mi_vehiculo.php"),
//       headers: {"Content-Type": "application/json"},
//       body: jsonEncode({
//         "placa": placaController.text.trim(),
//         "colorPlaca": colorPlacaController.text.trim(),
//         "anio": anioController.text.trim(),
//         "combustible": combustible,
//         "chasis": chasisController.text.trim(),
//         "observaciones": observacionesController.text.trim(),
//         "idModelo": idModelo,
//         "idTipoVehiculo": idTipoVehiculo,
//         "idPersona": idPersona,
//       }),
//     );

//     final data = jsonDecode(response.body);

//     if (data["success"] == true) {
//       Navigator.pop(context);
//       limpiarFormulario();
//       await cargarVehiculos();
//     } else {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text(data["error"] ?? "No se pudo guardar")),
//       );
//     }
//   }

//   void modalVehiculo() {
//     limpiarFormulario();

//     showDialog(
//       context: context,
//       builder: (_) => StatefulBuilder(
//         builder: (contextDialog, setStateDialog) {
//           return AlertDialog(
//             title: const Text("Registrar Vehículo"),
//             content: SizedBox(
//               width: 520,
//               child: SingleChildScrollView(
//                 child: Column(
//                   children: [
//                     TextField(
//                       controller: placaController,
//                       decoration: const InputDecoration(labelText: "Placa"),
//                     ),
//                     TextField(
//                       controller: colorPlacaController,
//                       decoration:
//                           const InputDecoration(labelText: "Color de placa"),
//                     ),
//                     TextField(
//                       controller: anioController,
//                       keyboardType: TextInputType.number,
//                       decoration: const InputDecoration(labelText: "Año"),
//                     ),
//                     DropdownButtonFormField<String>(
//                       value: combustible,
//                       decoration:
//                           const InputDecoration(labelText: "Combustible"),
//                       items: const [
//                         DropdownMenuItem(
//                             value: "Gasolina", child: Text("Gasolina")),
//                         DropdownMenuItem(value: "Diesel", child: Text("Diesel")),
//                         DropdownMenuItem(value: "Gas", child: Text("Gas")),
//                         DropdownMenuItem(
//                             value: "Hibrido", child: Text("Híbrido")),
//                         DropdownMenuItem(
//                             value: "Electrico", child: Text("Eléctrico")),
//                       ],
//                       onChanged: (value) {
//                         setStateDialog(() => combustible = value!);
//                       },
//                     ),
//                     DropdownButtonFormField<int>(
//                       value: idModelo,
//                       isExpanded: true,
//                       decoration: const InputDecoration(labelText: "Marca / Modelo"),
//                       items: modelos.map<DropdownMenuItem<int>>((m) {
//                         return DropdownMenuItem(
//                           value: int.parse(m["idModelo"].toString()),
//                           child: Text("${m["marca"]} - ${m["modelo"]}"),
//                         );
//                       }).toList(),
//                       onChanged: (value) {
//                         setStateDialog(() => idModelo = value);
//                       },
//                     ),
//                     DropdownButtonFormField<int>(
//                       value: idTipoVehiculo,
//                       isExpanded: true,
//                       decoration:
//                           const InputDecoration(labelText: "Tipo de vehículo"),
//                       items: tipos.map<DropdownMenuItem<int>>((t) {
//                         return DropdownMenuItem(
//                           value: int.parse(t["idTipoVehiculo"].toString()),
//                           child: Text(t["nombre"].toString()),
//                         );
//                       }).toList(),
//                       onChanged: (value) {
//                         setStateDialog(() => idTipoVehiculo = value);
//                       },
//                     ),
//                     TextField(
//                       controller: chasisController,
//                       decoration: const InputDecoration(labelText: "Chasis"),
//                     ),
//                     TextField(
//                       controller: observacionesController,
//                       decoration:
//                           const InputDecoration(labelText: "Observaciones"),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//             actions: [
//               TextButton(
//                 onPressed: () => Navigator.pop(contextDialog),
//                 child: const Text("Cancelar"),
//               ),
//               ElevatedButton(
//                 onPressed: guardarVehiculo,
//                 child: const Text("Guardar"),
//               ),
//             ],
//           );
//         },
//       ),
//     );
//   }

//   void modalDetalle(Map v) {
//     showDialog(
//       context: context,
//       builder: (_) => AlertDialog(
//         title: Text("Vehículo ${v["placa"]}"),
//         content: SizedBox(
//           width: 430,
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               detalle("Marca", v["marca"].toString()),
//               detalle("Modelo", v["modelo"].toString()),
//               detalle("Tipo", v["tipoVehiculo"].toString()),
//               detalle("Año", v["anio"].toString()),
//               detalle("Combustible", v["combustible"].toString()),
//               detalle("Color placa", v["colorPlaca"]?.toString() ?? ""),
//               detalle("Chasis", v["chasis"]?.toString() ?? ""),
//               detalle("Observación", v["observaciones"]?.toString() ?? ""),
//             ],
//           ),
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: const Text("Cerrar"),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget detalle(String titulo, String valor) {
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 10),
//       child: Row(
//         children: [
//           SizedBox(
//             width: 120,
//             child: Text(
//               "$titulo:",
//               style: const TextStyle(fontWeight: FontWeight.bold),
//             ),
//           ),
//           Expanded(child: Text(valor)),
//         ],
//       ),
//     );
//   }

//   Widget tarjeta(String titulo, String valor, IconData icono, Color color) {
//     return Expanded(
//       child: Container(
//         height: 105,
//         padding: const EdgeInsets.all(16),
//         decoration: BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.circular(18),
//           border: Border.all(color: const Color(0xffdbe3ef)),
//         ),
//         child: Row(
//           children: [
//             CircleAvatar(
//               backgroundColor: color.withOpacity(0.15),
//               child: Icon(icono, color: color),
//             ),
//             const SizedBox(width: 12),
//             Text(
//               "$titulo\n$valor",
//               style: const TextStyle(
//                 fontWeight: FontWeight.bold,
//                 height: 1.4,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget tabla() {
//     return DataTable(
//       columnSpacing: 34,
//       columns: const [
//         DataColumn(label: Text("Placa")),
//         DataColumn(label: Text("Marca")),
//         DataColumn(label: Text("Modelo")),
//         DataColumn(label: Text("Tipo")),
//         DataColumn(label: Text("Acciones")),
//       ],
//       rows: filtrados.map((v) {
//         return DataRow(
//           cells: [
//             DataCell(Text(v["placa"].toString())),
//             DataCell(Text(v["marca"].toString())),
//             DataCell(Text(v["modelo"].toString())),
//             DataCell(Text(v["tipoVehiculo"].toString())),
//             DataCell(
//               IconButton(
//                 icon: const Icon(Icons.visibility, color: Colors.blue),
//                 onPressed: () => modalDetalle(v),
//               ),
//             ),
//           ],
//         );
//       }).toList(),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       color: const Color(0xfff1f5f9),
//       child: loading
//           ? const Center(child: CircularProgressIndicator())
//           : SingleChildScrollView(
//               padding: const EdgeInsets.fromLTRB(28, 18, 28, 28),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Row(
//                     children: [
//                       const Text(
//                         "Mis Vehículos",
//                         style: TextStyle(
//                           fontSize: 30,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//                       const Spacer(),
//                       ElevatedButton.icon(
//                         onPressed: modalVehiculo,
//                         icon: const Icon(Icons.add),
//                         label: const Text("Registrar Vehículo"),
//                       ),
//                     ],
//                   ),
//                   const SizedBox(height: 18),
//                   Row(
//                     children: [
//                       tarjeta("Vehículos", vehiculos.length.toString(),
//                           Icons.directions_car, Colors.orange),
//                     ],
//                   ),
//                   const SizedBox(height: 18),
//                   Container(
//                     padding: const EdgeInsets.all(18),
//                     decoration: BoxDecoration(
//                       color: Colors.white,
//                       borderRadius: BorderRadius.circular(18),
//                     ),
//                     child: Row(
//                       children: [
//                         Expanded(
//                           child: TextField(
//                             controller: buscarController,
//                             decoration: const InputDecoration(
//                               labelText: "Buscar por placa, marca o modelo",
//                               prefixIcon: Icon(Icons.search),
//                             ),
//                           ),
//                         ),
//                         const SizedBox(width: 12),
//                         ElevatedButton(
//                           onPressed: buscar,
//                           child: const Text("Buscar"),
//                         ),
//                         const SizedBox(width: 8),
//                         OutlinedButton(
//                           onPressed: limpiar,
//                           child: const Text("Limpiar"),
//                         ),
//                       ],
//                     ),
//                   ),
//                   const SizedBox(height: 18),
//                   Container(
//                     width: double.infinity,
//                     padding: const EdgeInsets.all(18),
//                     decoration: BoxDecoration(
//                       color: Colors.white,
//                       borderRadius: BorderRadius.circular(18),
//                     ),
//                     child: filtrados.isEmpty
//                         ? const Padding(
//                             padding: EdgeInsets.all(40),
//                             child: Center(
//                               child: Text("No tienes vehículos registrados"),
//                             ),
//                           )
//                         : SingleChildScrollView(
//                             scrollDirection: Axis.horizontal,
//                             child: tabla(),
//                           ),
//                   ),
//                 ],
//               ),
//             ),
//     );
//   }
// }
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../config/api_config.dart';

class MisVehiculosCliente extends StatefulWidget {
  final Map usuario;

  const MisVehiculosCliente({
    super.key,
    required this.usuario,
  });

  @override
  State<MisVehiculosCliente> createState() => _MisVehiculosClienteState();
}

class _MisVehiculosClienteState extends State<MisVehiculosCliente> {
  List vehiculos = [];
  List filtrados = [];
  List modelos = [];
  List tipos = [];

  bool loading = true;

  int? idModelo;
  int? idTipoVehiculo;

  final buscarController = TextEditingController();
  final placaController = TextEditingController();
  final colorPlacaController = TextEditingController();
  final anioController = TextEditingController();
  final chasisController = TextEditingController();
  final observacionesController = TextEditingController();

  String combustible = "Gasolina";

  int get idPersona {
    return int.parse(widget.usuario["idPersona"].toString());
  }

  @override
  void initState() {
    super.initState();
    cargarTodo();
  }

  Future<void> cargarTodo() async {
    setState(() => loading = true);
    await cargarVehiculos();
    await cargarFormulario();
    setState(() => loading = false);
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
        setState(() {
          vehiculos = data;
          filtrados = data;
        });
      } else {
        setState(() {
          vehiculos = [];
          filtrados = [];
        });
      }
    } catch (e) {
      setState(() {
        vehiculos = [];
        filtrados = [];
      });
    }
  }

  Future<void> cargarFormulario() async {
    try {
      final response = await http.get(
        Uri.parse("${ApiConfig.baseUrl}/cliente/datos_vehiculo_cliente.php"),
      );

      final data = jsonDecode(response.body);

      if (data["success"] == true) {
        setState(() {
          modelos = data["modelos"];
          tipos = data["tipos"];
        });
      }
    } catch (e) {
      setState(() {
        modelos = [];
        tipos = [];
      });
    }
  }

  void buscar() {
    final texto = buscarController.text.toLowerCase();

    setState(() {
      filtrados = vehiculos.where((v) {
        return v["placa"].toString().toLowerCase().contains(texto) ||
            v["marca"].toString().toLowerCase().contains(texto) ||
            v["modelo"].toString().toLowerCase().contains(texto) ||
            v["tipoVehiculo"].toString().toLowerCase().contains(texto);
      }).toList();
    });
  }

  void limpiar() {
    buscarController.clear();
    setState(() => filtrados = vehiculos);
  }

  void limpiarFormulario() {
    placaController.clear();
    colorPlacaController.clear();
    anioController.clear();
    chasisController.clear();
    observacionesController.clear();
    combustible = "Gasolina";
    idModelo = null;
    idTipoVehiculo = null;
  }

  Future<void> guardarVehiculo() async {
    if (placaController.text.trim().isEmpty ||
        anioController.text.trim().isEmpty ||
        idModelo == null ||
        idTipoVehiculo == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Complete placa, año, modelo y tipo de vehículo"),
        ),
      );
      return;
    }

    try {
      final response = await http.post(
        Uri.parse("${ApiConfig.baseUrl}/cliente/crear_mi_vehiculo.php"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "placa": placaController.text.trim(),
          "colorPlaca": colorPlacaController.text.trim(),
          "anio": anioController.text.trim(),
          "combustible": combustible,
          "chasis": chasisController.text.trim(),
          "observaciones": observacionesController.text.trim(),
          "idModelo": idModelo,
          "idTipoVehiculo": idTipoVehiculo,
          "idPersona": idPersona,
        }),
      );

      final data = jsonDecode(response.body);

      if (data["success"] == true) {
        Navigator.pop(context);
        limpiarFormulario();
        await cargarTodo();

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Vehículo registrado correctamente"),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(data["error"] ?? "No se pudo guardar")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error de conexión: $e")),
      );
    }
  }

  void modalVehiculo() {
    limpiarFormulario();

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (contextDialog, setStateDialog) {
          return AlertDialog(
            title: const Text("Registrar Vehículo"),
            content: SizedBox(
              width: 520,
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    TextField(
                      controller: placaController,
                      decoration: const InputDecoration(
                        labelText: "Placa",
                      ),
                    ),
                    TextField(
                      controller: colorPlacaController,
                      decoration: const InputDecoration(
                        labelText: "Color de placa",
                      ),
                    ),
                    TextField(
                      controller: anioController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: "Año",
                      ),
                    ),
                    DropdownButtonFormField<String>(
                      value: combustible,
                      decoration: const InputDecoration(
                        labelText: "Combustible",
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: "Gasolina",
                          child: Text("Gasolina"),
                        ),
                        DropdownMenuItem(
                          value: "Diesel",
                          child: Text("Diesel"),
                        ),
                        DropdownMenuItem(
                          value: "Gas",
                          child: Text("Gas"),
                        ),
                        DropdownMenuItem(
                          value: "Hibrido",
                          child: Text("Híbrido"),
                        ),
                        DropdownMenuItem(
                          value: "Electrico",
                          child: Text("Eléctrico"),
                        ),
                      ],
                      onChanged: (value) {
                        setStateDialog(() => combustible = value!);
                      },
                    ),
                    DropdownButtonFormField<int>(
                      value: idModelo,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: "Marca / Modelo",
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
                      ),
                      items: tipos.map<DropdownMenuItem<int>>((t) {
                        return DropdownMenuItem(
                          value: int.parse(t["idTipoVehiculo"].toString()),
                          child: Text(t["nombre"].toString()),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setStateDialog(() => idTipoVehiculo = value);
                      },
                    ),
                    TextField(
                      controller: chasisController,
                      decoration: const InputDecoration(
                        labelText: "Chasis",
                      ),
                    ),
                    TextField(
                      controller: observacionesController,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: "Observaciones",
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
                onPressed: guardarVehiculo,
                child: const Text("Guardar"),
              ),
            ],
          );
        },
      ),
    );
  }

  void modalDetalle(Map v) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text("Vehículo ${v["placa"]}"),
        content: SizedBox(
          width: 430,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircleAvatar(
                radius: 34,
                backgroundColor: Color(0xffffedd5),
                child: Icon(
                  Icons.directions_car,
                  color: Colors.orange,
                  size: 38,
                ),
              ),
              const SizedBox(height: 16),
              detalle("Placa", v["placa"].toString()),
              detalle("Marca", v["marca"].toString()),
              detalle("Modelo", v["modelo"].toString()),
              detalle("Tipo", v["tipoVehiculo"].toString()),
              detalle("Año", v["anio"].toString()),
              detalle("Combustible", v["combustible"].toString()),
              detalle("Color placa", v["colorPlaca"]?.toString() ?? ""),
              detalle("Chasis", v["chasis"]?.toString() ?? ""),
              detalle("Observación", v["observaciones"]?.toString() ?? ""),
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
            width: 120,
            child: Text(
              "$titulo:",
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(child: Text(valor.isEmpty ? "No registrado" : valor)),
        ],
      ),
    );
  }

  Widget tarjeta(String titulo, String valor, IconData icono, Color color) {
    return Container(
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
    );
  }

  Widget tabla() {
    return DataTable(
      columnSpacing: 32,
      columns: const [
        DataColumn(label: Text("Placa")),
        DataColumn(label: Text("Marca")),
        DataColumn(label: Text("Modelo")),
        DataColumn(label: Text("Tipo")),
        DataColumn(label: Text("Año")),
        DataColumn(label: Text("Acciones")),
      ],
      rows: filtrados.map((v) {
        return DataRow(
          cells: [
            DataCell(
              Text(
                v["placa"].toString(),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.blue,
                ),
              ),
            ),
            DataCell(Text(v["marca"].toString())),
            DataCell(Text(v["modelo"].toString())),
            DataCell(Text(v["tipoVehiculo"].toString())),
            DataCell(Text(v["anio"].toString())),
            DataCell(
              IconButton(
                tooltip: "Ver detalle",
                icon: const Icon(Icons.visibility, color: Colors.blue),
                onPressed: () => modalDetalle(v),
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
              padding: const EdgeInsets.fromLTRB(28, 18, 28, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Text(
                        "Mis Vehículos",
                        style: TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Spacer(),
                      ElevatedButton.icon(
                        onPressed: modalVehiculo,
                        icon: const Icon(Icons.add),
                        label: const Text("Registrar Vehículo"),
                      ),
                    ],
                  ),

                  const SizedBox(height: 18),

                  SizedBox(
                    width: 360,
                    child: tarjeta(
                      "Vehículos registrados",
                      vehiculos.length.toString(),
                      Icons.directions_car,
                      Colors.orange,
                    ),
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
                              labelText: "Buscar por placa, marca, modelo o tipo",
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
                    child: filtrados.isEmpty
                        ? const Padding(
                            padding: EdgeInsets.all(40),
                            child: Center(
                              child: Text("No tienes vehículos registrados"),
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