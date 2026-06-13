// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;
// import '../../config/api_config.dart';

// class EspecialidadesScreen extends StatefulWidget {
//   const EspecialidadesScreen({super.key});

//   @override
//   State<EspecialidadesScreen> createState() => _EspecialidadesScreenState();
// }

// class _EspecialidadesScreenState extends State<EspecialidadesScreen> {
//   List especialidades = [];
//   List filtradas = [];

//   bool loading = true;

//   int? idEditando;

//   final buscarController = TextEditingController();
//   final nombreController = TextEditingController();

//   @override
//   void initState() {
//     super.initState();
//     cargarEspecialidades();
//   }

//   Future<void> cargarEspecialidades() async {
//     setState(() => loading = true);

//     final response = await http.get(
//       Uri.parse("${ApiConfig.baseUrl}/especialidades/listar_especialidades.php"),
//     );

//     final data = jsonDecode(response.body);

//     if (data is List) {
//       especialidades = data;
//       filtradas = data;
//     }

//     setState(() => loading = false);
//   }

//   void buscar() {
//     final texto = buscarController.text.toLowerCase();

//     setState(() {
//       filtradas = especialidades.where((e) {
//         return e["nombre"].toString().toLowerCase().contains(texto);
//       }).toList();
//     });
//   }

//   void limpiar() {
//     buscarController.clear();
//     setState(() => filtradas = especialidades);
//   }

//   void limpiarFormulario() {
//     idEditando = null;
//     nombreController.clear();
//   }

//   Future<void> guardar() async {
//     if (nombreController.text.trim().isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text("Ingrese el nombre de la especialidad")),
//       );
//       return;
//     }

//     final url = idEditando == null
//         ? "${ApiConfig.baseUrl}/especialidades/crear_especialidad.php"
//         : "${ApiConfig.baseUrl}/especialidades/editar_especialidad.php";

//     final response = await http.post(
//       Uri.parse(url),
//       headers: {"Content-Type": "application/json"},
//       body: jsonEncode({
//         "idEspecialidad": idEditando,
//         "nombre": nombreController.text.trim(),
//       }),
//     );

//     final data = jsonDecode(response.body);

//     if (data["success"] == true) {
//       Navigator.pop(context);
//       limpiarFormulario();
//       await cargarEspecialidades();
//     } else {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text(data["error"] ?? "No se pudo guardar")),
//       );
//     }
//   }

//   Future<void> eliminar(int idEspecialidad) async {
//     final confirmar = await showDialog<bool>(
//       context: context,
//       builder: (_) => AlertDialog(
//         title: const Text("Eliminar especialidad"),
//         content: const Text("¿Está segura que desea eliminar esta especialidad?"),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context, false),
//             child: const Text("Cancelar"),
//           ),
//           ElevatedButton(
//             onPressed: () => Navigator.pop(context, true),
//             child: const Text("Eliminar"),
//           ),
//         ],
//       ),
//     );

//     if (confirmar != true) return;

//     final response = await http.post(
//       Uri.parse("${ApiConfig.baseUrl}/especialidades/eliminar_especialidad.php"),
//       headers: {"Content-Type": "application/json"},
//       body: jsonEncode({"idEspecialidad": idEspecialidad}),
//     );

//     final data = jsonDecode(response.body);

//     if (data["success"] == true) {
//       await cargarEspecialidades();
//     } else {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text(data["error"] ?? "No se pudo eliminar")),
//       );
//     }
//   }

//   void modal({Map? especialidad}) {
//     limpiarFormulario();

//     if (especialidad != null) {
//       idEditando = int.parse(especialidad["idEspecialidad"].toString());
//       nombreController.text = especialidad["nombre"].toString();
//     }

//     showDialog(
//       context: context,
//       builder: (_) => AlertDialog(
//         title: Text(especialidad == null ? "Nueva Especialidad" : "Editar Especialidad"),
//         content: SizedBox(
//           width: 400,
//           child: TextField(
//             controller: nombreController,
//             decoration: const InputDecoration(
//               labelText: "Nombre de especialidad",
//             ),
//           ),
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: const Text("Cancelar"),
//           ),
//           ElevatedButton(
//             onPressed: guardar,
//             child: const Text("Guardar"),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget tabla() {
//     return DataTable(
//       columnSpacing: 60,
//       columns: const [
//         DataColumn(label: Text("Especialidad")),
//         DataColumn(label: Text("Acciones")),
//       ],
//       rows: filtradas.map((e) {
//         return DataRow(
//           cells: [
//             DataCell(Text(e["nombre"].toString())),
//             DataCell(
//               Row(
//                 children: [
//                   IconButton(
//                     icon: const Icon(Icons.edit, color: Colors.blue),
//                     onPressed: () => modal(especialidad: e),
//                   ),
//                   IconButton(
//                     icon: const Icon(Icons.delete, color: Colors.red),
//                     onPressed: () {
//                       eliminar(int.parse(e["idEspecialidad"].toString()));
//                     },
//                   ),
//                 ],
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
//               padding: const EdgeInsets.fromLTRB(28, 0, 28, 28),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   const SizedBox(height: 10),

//                   Row(
//                     children: [
//                       const Text(
//                         "Gestión de Especialidades",
//                         style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
//                       ),
//                       const Spacer(),
//                       ElevatedButton.icon(
//                         onPressed: () => modal(),
//                         icon: const Icon(Icons.add),
//                         label: const Text("Nueva Especialidad"),
//                       ),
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
//                               labelText: "Buscar especialidad",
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
//                     child: filtradas.isEmpty
//                         ? const Padding(
//                             padding: EdgeInsets.all(40),
//                             child: Center(child: Text("No hay especialidades registradas")),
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

class EspecialidadesScreen extends StatefulWidget {
  const EspecialidadesScreen({super.key});

  @override
  State<EspecialidadesScreen> createState() =>
      _EspecialidadesScreenState();
}

class _EspecialidadesScreenState
    extends State<EspecialidadesScreen> {
  List especialidades = [];
  List filtradas = [];

  bool loading = true;

  int? idEditando;

  final buscarController =
      TextEditingController();

  final nombreController =
      TextEditingController();

  @override
  void initState() {
    super.initState();
    cargarEspecialidades();
  }

  Future<void> cargarEspecialidades() async {
    setState(() => loading = true);

    try {
      final response = await http.get(
        Uri.parse(
          "${ApiConfig.baseUrl}/especialidades/listar_especialidades.php",
        ),
      );

      final data =
          jsonDecode(response.body);

      if (data is List) {
        especialidades = data;
        filtradas = data;
      }
    } catch (_) {}

    setState(() => loading = false);
  }

  void buscar() {
    final texto =
        buscarController.text
            .toLowerCase();

    setState(() {
      filtradas =
          especialidades.where((e) {
        return e["nombre"]
            .toString()
            .toLowerCase()
            .contains(texto);
      }).toList();
    });
  }

  void limpiar() {
    buscarController.clear();

    setState(() {
      filtradas =
          especialidades;
    });
  }

  void limpiarFormulario() {
    idEditando = null;
    nombreController.clear();
  }

  Future<void> guardar() async {
    if (nombreController.text
        .trim()
        .isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(
        const SnackBar(
          content: Text(
            "Ingrese el nombre",
          ),
        ),
      );

      return;
    }

    final url =
        idEditando == null
            ? "${ApiConfig.baseUrl}/especialidades/crear_especialidad.php"
            : "${ApiConfig.baseUrl}/especialidades/editar_especialidad.php";

    final response =
        await http.post(
      Uri.parse(url),

      headers: {
        "Content-Type":
            "application/json",
      },

      body: jsonEncode({
        "idEspecialidad":
            idEditando,

        "nombre":
            nombreController.text
                .trim(),
      }),
    );

    final data =
        jsonDecode(response.body);

    if (data["success"] ==
        true) {
      Navigator.pop(
        context,
      );

      limpiarFormulario();

      await cargarEspecialidades();

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(
        const SnackBar(
          backgroundColor:
              Colors.green,

          content: Text(
            "Guardado correctamente",
          ),
        ),
      );
    }
  }

  Future<void> eliminar(
    int id,
  ) async {
    final confirmar =
        await showDialog<bool>(
      context: context,

      builder:
          (_) =>
              AlertDialog(
        title:
            const Row(
          children: [
            Icon(
              Icons.warning,
              color:
                  Colors.red,
            ),

            SizedBox(
              width:
                  10,
            ),

            Text(
              "Eliminar",
            ),
          ],
        ),

        content:
            const Text(
          "¿Eliminar especialidad?",
        ),

        actions: [
          TextButton(
            onPressed:
                () {
              Navigator.pop(
                context,
                false,
              );
            },

            child:
                const Text(
              "Cancelar",
            ),
          ),

          ElevatedButton.icon(
            style:
                ElevatedButton.styleFrom(
              backgroundColor:
                  Colors.red,
            ),

            onPressed:
                () {
              Navigator.pop(
                context,
                true,
              );
            },

            icon:
                const Icon(
              Icons
                  .delete,
            ),

            label:
                const Text(
              "Eliminar",
            ),
          ),
        ],
      ),
    );

    if (confirmar !=
        true) return;

    final response =
        await http.post(
      Uri.parse(
        "${ApiConfig.baseUrl}/especialidades/eliminar_especialidad.php",
      ),

      headers: {
        "Content-Type":
            "application/json",
      },

      body: jsonEncode({
        "idEspecialidad":
            id,
      }),
    );

    final data =
        jsonDecode(response.body);

    if (data["success"] ==
        true) {
      await cargarEspecialidades();
    }
  }

  void modal({
    Map? especialidad,
  }) {
    limpiarFormulario();

    if (especialidad !=
        null) {
      idEditando =
          int.parse(
        especialidad[
                "idEspecialidad"]
            .toString(),
      );

      nombreController
              .text =
          especialidad[
                  "nombre"]
              .toString();
    }

    showDialog(
      context: context,

      builder:
          (_) =>
              AlertDialog(
        title:
            Row(
          children: [
            Icon(
              especialidad ==
                      null
                  ? Icons
                      .add_circle
                  : Icons
                      .edit,

              color:
                  Colors
                      .orange,
            ),

            const SizedBox(
              width:
                  10,
            ),

            Text(
              especialidad ==
                      null
                  ? "Nueva Especialidad"
                  : "Editar Especialidad",
            ),
          ],
        ),

        content:
            SizedBox(
          width:
              450,

          child:
              TextField(
            controller:
                nombreController,

            decoration:
                const InputDecoration(
              labelText:
                  "Nombre",

              prefixIcon:
                  Icon(
                Icons
                    .engineering,
              ),
            ),
          ),
        ),

        actions: [
          TextButton(
            onPressed:
                () {
              Navigator.pop(
                context,
              );
            },

            child:
                const Text(
              "Cancelar",
            ),
          ),

          ElevatedButton.icon(
            onPressed:
                guardar,

            icon:
                const Icon(
              Icons
                  .save,
            ),

            label:
                const Text(
              "Guardar",
            ),
          ),
        ],
      ),
    );
  }

  void detalle(
    Map e,
  ) {
    showDialog(
      context: context,

      builder:
          (_) =>
              AlertDialog(
        title:
            const Text(
          "Detalle",
        ),

        content:
            SizedBox(
          width:
              450,

          child:
              Column(
            mainAxisSize:
                MainAxisSize
                    .min,

            children: [
              const CircleAvatar(
                radius:
                    42,

                backgroundColor:
                    Color(
                  0xffffedd5,
                ),

                child:
                    Icon(
                  Icons
                      .engineering,

                  size:
                      42,

                  color:
                      Colors
                          .orange,
                ),
              ),

              const SizedBox(
                height:
                    20,
              ),

              Text(
                e["nombre"]
                    .toString(),

                style:
                    const TextStyle(
                  fontSize:
                      24,

                  fontWeight:
                      FontWeight
                          .bold,
                ),
              ),

              const SizedBox(
                height:
                    12,
              ),

              Text(
                "ID: ${e["idEspecialidad"]}",
              ),
            ],
          ),
        ),

        actions: [
          TextButton(
            onPressed:
                () {
              Navigator.pop(
                context,
              );
            },

            child:
                const Text(
              "Cerrar",
            ),
          ),
        ],
      ),
    );
  }

  Widget resumen(
    String t,
    String v,
    IconData i,
    Color c,
  ) {
    return Expanded(
      child:
          Container(
        height:
            105,

        padding:
            const EdgeInsets.all(
          18,
        ),

        decoration:
            BoxDecoration(
          color:
              Colors.white,

          borderRadius:
              BorderRadius.circular(
            18,
          ),
        ),

        child:
            Row(
          children: [
            CircleAvatar(
              backgroundColor:
                  c.withOpacity(
                .15,
              ),

              child:
                  Icon(
                i,
                color:
                    c,
              ),
            ),

            const SizedBox(
              width:
                  12,
            ),

            Expanded(
              child:
                  Text(
                "$t\n$v",

                style:
                    const TextStyle(
                  fontWeight:
                      FontWeight
                          .bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget tabla() {
    return DataTable(
      columnSpacing:
          80,

      columns:
          const [
        DataColumn(
          label:
              Text(
            "Especialidad",
          ),
        ),

        DataColumn(
          label:
              Text(
            "Acciones",
          ),
        ),
      ],

      rows:
          filtradas.map((e) {
        return DataRow(
          cells: [
            DataCell(
              Text(
                e["nombre"]
                    .toString(),

                style:
                    const TextStyle(
                  fontWeight:
                      FontWeight
                          .bold,
                ),
              ),
            ),

            DataCell(
              Row(
                children: [

                  IconButton(
                    icon:
                        const Icon(
                      Icons
                          .visibility,

                      color:
                          Colors
                              .blue,
                    ),

                    onPressed:
                        () {
                      detalle(
                        e,
                      );
                    },
                  ),

                  IconButton(
                    icon:
                        const Icon(
                      Icons
                          .edit,

                      color:
                          Colors
                              .orange,
                    ),

                    onPressed:
                        () {
                      modal(
                        especialidad:
                            e,
                      );
                    },
                  ),

                  IconButton(
                    icon:
                        const Icon(
                      Icons
                          .delete,

                      color:
                          Colors
                              .red,
                    ),

                    onPressed:
                        () {
                      eliminar(
                        int.parse(
                          e["idEspecialidad"]
                              .toString(),
                        ),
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
  Widget build(
    BuildContext context,
  ) {
    return Container(
      color:
          const Color(
        0xfff1f5f9,
      ),

      child:
          loading
              ? const Center(
                  child:
                      CircularProgressIndicator(),
                )
              : SingleChildScrollView(
                  padding:
                      const EdgeInsets.all(
                    28,
                  ),

                  child:
                      Column(
                    children: [

                      Row(
                        children: [

                          const Text(
                            "Gestión de Especialidades",

                            style:
                                TextStyle(
                              fontSize:
                                  30,

                              fontWeight:
                                  FontWeight.bold,
                            ),
                          ),

                          const Spacer(),

                          ElevatedButton.icon(
                            onPressed:
                                () {
                              modal();
                            },

                            icon:
                                const Icon(
                              Icons.add,
                            ),

                            label:
                                const Text(
                              "Nueva",
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(
                        height:
                            18,
                      ),

                      Row(
                        children: [

                          resumen(
                            "Especialidades",
                            especialidades
                                .length
                                .toString(),
                            Icons
                                .engineering,
                            Colors
                                .blue,
                          ),

                          const SizedBox(
                            width:
                                14,
                          ),

                          resumen(
                            "Resultados",
                            filtradas
                                .length
                                .toString(),
                            Icons
                                .search,
                            Colors
                                .orange,
                          ),
                        ],
                      ),

                      const SizedBox(
                        height:
                            18,
                      ),

                      Container(
                        padding:
                            const EdgeInsets.all(
                          18,
                        ),

                        decoration:
                            BoxDecoration(
                          color:
                              Colors
                                  .white,

                          borderRadius:
                              BorderRadius.circular(
                            18,
                          ),
                        ),

                        child:
                            Row(
                          children: [

                            Expanded(
                              child:
                                  TextField(
                                controller:
                                    buscarController,

                                decoration:
                                    const InputDecoration(
                                  labelText:
                                      "Buscar",

                                  prefixIcon:
                                      Icon(
                                    Icons
                                        .search,
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(
                              width:
                                  12,
                            ),

                            ElevatedButton(
                              onPressed:
                                  buscar,

                              child:
                                  const Text(
                                "Buscar",
                              ),
                            ),

                            const SizedBox(
                              width:
                                  8,
                            ),

                            OutlinedButton(
                              onPressed:
                                  limpiar,

                              child:
                                  const Text(
                                "Limpiar",
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(
                        height:
                            18,
                      ),

                      Container(
                        width:
                            double.infinity,

                        padding:
                            const EdgeInsets.all(
                          18,
                        ),

                        decoration:
                            BoxDecoration(
                          color:
                              Colors
                                  .white,

                          borderRadius:
                              BorderRadius.circular(
                            18,
                          ),
                        ),

                        child:
                            filtradas
                                    .isEmpty
                                ? const Padding(
                                    padding:
                                        EdgeInsets.all(
                                      40,
                                    ),

                                    child:
                                        Center(
                                      child:
                                          Text(
                                        "No hay especialidades",
                                      ),
                                    ),
                                  )
                                : SingleChildScrollView(
                                    scrollDirection:
                                        Axis.horizontal,

                                    child:
                                        tabla(),
                                  ),
                      ),
                    ],
                  ),
                ),
    );
  }
}