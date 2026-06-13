// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;
// import '../../config/api_config.dart';

// class MecanicosScreen extends StatefulWidget {
//   const MecanicosScreen({super.key});

//   @override
//   State<MecanicosScreen> createState() => _MecanicosScreenState();
// }

// class _MecanicosScreenState extends State<MecanicosScreen> {
//   List mecanicos = [];
//   List mecanicosFiltrados = [];
//   List especialidades = [];

//   bool loading = true;

//   int? idMecanicoEditando;
//   int? idEspecialidad;

//   final buscarController = TextEditingController();

//   final nombresController = TextEditingController();
//   final apellidoPaternoController = TextEditingController();
//   final apellidoMaternoController = TextEditingController();
//   final documentoController = TextEditingController();
//   final telefonoController = TextEditingController();
//   final correoController = TextEditingController();
//   final ciudadController = TextEditingController();
//   final usernameController = TextEditingController();
//   final passwordController = TextEditingController();

//   @override
//   void initState() {
//     super.initState();
//     cargarTodo();
//   }

//   Future<void> cargarTodo() async {
//     setState(() => loading = true);
//     await cargarMecanicos();
//     await cargarDatosFormulario();
//     setState(() => loading = false);
//   }

//   Future<void> cargarMecanicos() async {
//     final response = await http.get(
//       Uri.parse("${ApiConfig.baseUrl}/mecanicos/listar_mecanicos.php"),
//     );

//     final data = jsonDecode(response.body);

//     if (data is List) {
//       mecanicos = data;
//       mecanicosFiltrados = data;
//     } else {
//       mecanicos = [];
//       mecanicosFiltrados = [];
//     }
//   }

//   Future<void> cargarDatosFormulario() async {
//     final response = await http.get(
//       Uri.parse("${ApiConfig.baseUrl}/mecanicos/datos_formulario.php"),
//     );

//     final data = jsonDecode(response.body);

//     if (data["success"] == true) {
//       especialidades = data["especialidades"];
//     }
//   }

//   void limpiarFormulario() {
//     idMecanicoEditando = null;
//     idEspecialidad = null;
//     nombresController.clear();
//     apellidoPaternoController.clear();
//     apellidoMaternoController.clear();
//     documentoController.clear();
//     telefonoController.clear();
//     correoController.clear();
//     ciudadController.clear();
//     usernameController.clear();
//     passwordController.clear();
//   }

//   void buscarMecanico() {
//     final texto = buscarController.text.toLowerCase();

//     setState(() {
//       mecanicosFiltrados = mecanicos.where((m) {
//         final nombre =
//             "${m["nombres"]} ${m["apellidoPaterno"]}".toLowerCase();
//         final documento =
//             m["documentoIdentidad"].toString().toLowerCase();
//         final especialidad =
//             (m["especialidades"] ?? "").toString().toLowerCase();

//         return nombre.contains(texto) ||
//             documento.contains(texto) ||
//             especialidad.contains(texto);
//       }).toList();
//     });
//   }

//   void limpiarBusqueda() {
//     buscarController.clear();
//     setState(() => mecanicosFiltrados = mecanicos);
//   }

//   Future<void> crearMecanico() async {
//     final response = await http.post(
//       Uri.parse("${ApiConfig.baseUrl}/mecanicos/crear_mecanico.php"),
//       headers: {"Content-Type": "application/json"},
//       body: jsonEncode({
//         "nombres": nombresController.text.trim(),
//         "apellidoPaterno": apellidoPaternoController.text.trim(),
//         "apellidoMaterno": apellidoMaternoController.text.trim(),
//         "documentoIdentidad": documentoController.text.trim(),
//         "telefono": telefonoController.text.trim(),
//         "correo": correoController.text.trim(),
//         "ciudad": ciudadController.text.trim(),
//         "username": usernameController.text.trim(),
//         "password": passwordController.text.trim(),
//         "idEspecialidad": idEspecialidad,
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

//   Future<void> editarMecanico() async {
//     final response = await http.post(
//       Uri.parse("${ApiConfig.baseUrl}/mecanicos/editar_mecanico.php"),
//       headers: {"Content-Type": "application/json"},
//       body: jsonEncode({
//         "idMecanico": idMecanicoEditando,
//         "nombres": nombresController.text.trim(),
//         "apellidoPaterno": apellidoPaternoController.text.trim(),
//         "apellidoMaterno": apellidoMaternoController.text.trim(),
//         "documentoIdentidad": documentoController.text.trim(),
//         "telefono": telefonoController.text.trim(),
//         "correo": correoController.text.trim(),
//         "ciudad": ciudadController.text.trim(),
//         "idEspecialidad": idEspecialidad,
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

//   Future<void> eliminarMecanico(int idMecanico) async {
//     final confirmar = await showDialog<bool>(
//       context: context,
//       builder: (contextDialog) {
//         return AlertDialog(
//           title: const Text("Confirmar eliminación"),
//           content: const Text("¿Está segura que desea eliminar este mecánico?"),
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
//       Uri.parse("${ApiConfig.baseUrl}/mecanicos/eliminar_mecanico.php"),
//       headers: {"Content-Type": "application/json"},
//       body: jsonEncode({"idMecanico": idMecanico}),
//     );

//     final data = jsonDecode(response.body);

//     if (data["success"] == true) {
//       await cargarTodo();
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text("Mecánico eliminado correctamente")),
//       );
//     } else {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text(data["error"] ?? "No se pudo eliminar")),
//       );
//     }
//   }

//   void modalFormulario({Map? mecanico}) {
//     limpiarFormulario();

//     if (mecanico != null) {
//       idMecanicoEditando =
//           int.parse(mecanico["idMecanico"].toString());

//       nombresController.text =
//           mecanico["nombres"]?.toString() ?? "";

//       apellidoPaternoController.text =
//           mecanico["apellidoPaterno"]?.toString() ?? "";

//       apellidoMaternoController.text =
//           mecanico["apellidoMaterno"]?.toString() ?? "";

//       documentoController.text =
//           mecanico["documentoIdentidad"]?.toString() ?? "";

//       telefonoController.text =
//           mecanico["telefono"]?.toString() ?? "";

//       correoController.text =
//           mecanico["correo"]?.toString() ?? "";

//       ciudadController.text =
//           mecanico["ciudad"]?.toString() ?? "";
//     }

//     showDialog(
//       context: context,
//       builder: (_) {
//         return StatefulBuilder(
//           builder: (contextDialog, setStateDialog) {
//             return AlertDialog(
//               title: Text(
//                 mecanico == null ? "Nuevo Mecánico" : "Editar Mecánico",
//               ),
//               content: SizedBox(
//                 width: 500,
//                 child: SingleChildScrollView(
//                   child: Column(
//                     children: [
//                       TextField(
//                         controller: nombresController,
//                         decoration:
//                             const InputDecoration(labelText: "Nombres"),
//                       ),
//                       TextField(
//                         controller: apellidoPaternoController,
//                         decoration: const InputDecoration(
//                           labelText: "Apellido paterno",
//                         ),
//                       ),
//                       TextField(
//                         controller: apellidoMaternoController,
//                         decoration: const InputDecoration(
//                           labelText: "Apellido materno",
//                         ),
//                       ),
//                       TextField(
//                         controller: documentoController,
//                         decoration: const InputDecoration(
//                           labelText: "Documento identidad",
//                         ),
//                       ),
//                       TextField(
//                         controller: telefonoController,
//                         decoration:
//                             const InputDecoration(labelText: "Teléfono"),
//                       ),
//                       TextField(
//                         controller: correoController,
//                         decoration:
//                             const InputDecoration(labelText: "Correo"),
//                       ),
//                       TextField(
//                         controller: ciudadController,
//                         decoration:
//                             const InputDecoration(labelText: "Ciudad"),
//                       ),
//                       DropdownButtonFormField<int>(
//                         value: idEspecialidad,
//                         isExpanded: true,
//                         decoration: const InputDecoration(
//                           labelText: "Especialidad",
//                         ),
//                         items: especialidades.map<DropdownMenuItem<int>>((e) {
//                           return DropdownMenuItem(
//                             value: int.parse(
//                               e["idEspecialidad"].toString(),
//                             ),
//                             child: Text(e["nombre"].toString()),
//                           );
//                         }).toList(),
//                         onChanged: (value) {
//                           setStateDialog(() {
//                             idEspecialidad = value;
//                           });
//                         },
//                       ),
//                       if (mecanico == null)
//                         TextField(
//                           controller: usernameController,
//                           decoration: const InputDecoration(
//                             labelText: "Usuario",
//                           ),
//                         ),
//                       if (mecanico == null)
//                         TextField(
//                           controller: passwordController,
//                           obscureText: true,
//                           decoration: const InputDecoration(
//                             labelText: "Contraseña",
//                           ),
//                         ),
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
//                       mecanico == null ? crearMecanico : editarMecanico,
//                   child: Text(mecanico == null ? "Guardar" : "Actualizar"),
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
//                   "Gestión de Mecánicos",
//                   style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
//                 ),
//                 const Spacer(),
//                 ElevatedButton.icon(
//                   onPressed: () => modalFormulario(),
//                   icon: const Icon(Icons.add),
//                   label: const Text("Nuevo Mecánico"),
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
//                         labelText: "Buscar por nombre, documento o especialidad",
//                         prefixIcon: Icon(Icons.search),
//                       ),
//                     ),
//                   ),
//                   const SizedBox(width: 15),
//                   ElevatedButton(
//                     onPressed: buscarMecanico,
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
//                       child: mecanicosFiltrados.isEmpty
//                           ? const Center(
//                               child: Padding(
//                                 padding: EdgeInsets.all(40),
//                                 child: Text("No hay mecánicos registrados"),
//                               ),
//                             )
//                           : SingleChildScrollView(
//                               scrollDirection: Axis.horizontal,
//                               child: DataTable(
//                                 columnSpacing: 42,
//                                 columns: [
//                                   col("Nombre"),
//                                   col("Documento"),
//                                   col("Teléfono"),
//                                   col("Correo"),
//                                   col("Especialidad"),
//                                   col("Acciones"),
//                                 ],
//                                 rows: mecanicosFiltrados.map((m) {
//                                   return DataRow(
//                                     cells: [
//                                       cell(
//                                         "${m["nombres"]} ${m["apellidoPaterno"]}",
//                                       ),
//                                       cell(m["documentoIdentidad"].toString()),
//                                       cell(m["telefono"].toString()),
//                                       cell(m["correo"].toString()),
//                                       cell(
//                                         (m["especialidades"] ?? "Sin especialidad")
//                                             .toString(),
//                                       ),
//                                       DataCell(
//                                         Row(
//                                           children: [
//                                             IconButton(
//                                               icon: const Icon(
//                                                 Icons.edit,
//                                                 color: Colors.blue,
//                                               ),
//                                               onPressed: () {
//                                                 modalFormulario(mecanico: m);
//                                               },
//                                             ),
//                                             IconButton(
//                                               icon: const Icon(
//                                                 Icons.delete,
//                                                 color: Colors.red,
//                                               ),
//                                               onPressed: () {
//                                                 eliminarMecanico(
//                                                   int.parse(
//                                                     m["idMecanico"].toString(),
//                                                   ),
//                                                 );
//                                               },
//                                             ),
//                                           ],
//                                         ),
//                                       ),
//                                     ],
//                                   );
//                                 }).toList(),
//                               ),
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

class MecanicosScreen extends StatefulWidget {
  const MecanicosScreen({super.key});

  @override
  State<MecanicosScreen> createState() => _MecanicosScreenState();
}

class _MecanicosScreenState extends State<MecanicosScreen> {
  List mecanicos = [];
  List mecanicosFiltrados = [];
  List especialidades = [];

  bool loading = true;
  bool guardando = false;

  int? idMecanicoEditando;
  int? idEspecialidad;

  final buscarController = TextEditingController();

  final nombresController = TextEditingController();
  final apellidoPaternoController = TextEditingController();
  final apellidoMaternoController = TextEditingController();
  final documentoController = TextEditingController();
  final telefonoController = TextEditingController();
  final correoController = TextEditingController();
  final ciudadController = TextEditingController();
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();

  @override
  void initState() {
    super.initState();
    cargarTodo();
  }

  Future<void> cargarTodo() async {
    setState(() => loading = true);
    await cargarMecanicos();
    await cargarDatosFormulario();
    setState(() => loading = false);
  }

  Future<void> cargarMecanicos() async {
    try {
      final response = await http.get(
        Uri.parse("${ApiConfig.baseUrl}/mecanicos/listar_mecanicos.php"),
      );

      final data = jsonDecode(response.body);

      if (data is List) {
        mecanicos = data;
        mecanicosFiltrados = data;
      } else {
        mecanicos = [];
        mecanicosFiltrados = [];
      }
    } catch (_) {
      mecanicos = [];
      mecanicosFiltrados = [];
    }
  }

  Future<void> cargarDatosFormulario() async {
    try {
      final response = await http.get(
        Uri.parse("${ApiConfig.baseUrl}/mecanicos/datos_formulario.php"),
      );

      final data = jsonDecode(response.body);

      if (data["success"] == true) {
        especialidades = data["especialidades"];
      }
    } catch (_) {
      especialidades = [];
    }
  }

  void limpiarFormulario() {
    idMecanicoEditando = null;
    idEspecialidad = null;
    nombresController.clear();
    apellidoPaternoController.clear();
    apellidoMaternoController.clear();
    documentoController.clear();
    telefonoController.clear();
    correoController.clear();
    ciudadController.clear();
    usernameController.clear();
    passwordController.clear();
  }

  void buscarMecanico() {
    final texto = buscarController.text.toLowerCase();

    setState(() {
      mecanicosFiltrados = mecanicos.where((m) {
        final nombre =
            "${m["nombres"] ?? ""} ${m["apellidoPaterno"] ?? ""}".toLowerCase();
        final documento = m["documentoIdentidad"].toString().toLowerCase();
        final telefono = m["telefono"].toString().toLowerCase();
        final correo = m["correo"].toString().toLowerCase();
        final especialidad =
            (m["especialidades"] ?? "").toString().toLowerCase();

        return nombre.contains(texto) ||
            documento.contains(texto) ||
            telefono.contains(texto) ||
            correo.contains(texto) ||
            especialidad.contains(texto);
      }).toList();
    });
  }

  void limpiarBusqueda() {
    buscarController.clear();
    setState(() => mecanicosFiltrados = mecanicos);
  }

  void mensaje(String texto, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(texto), backgroundColor: color),
    );
  }

  bool validarFormulario({required bool esNuevo}) {
    if (nombresController.text.trim().isEmpty ||
        apellidoPaternoController.text.trim().isEmpty ||
        documentoController.text.trim().isEmpty ||
        telefonoController.text.trim().isEmpty ||
        correoController.text.trim().isEmpty ||
        ciudadController.text.trim().isEmpty ||
        idEspecialidad == null) {
      mensaje("Complete todos los datos obligatorios", Colors.orange);
      return false;
    }

    if (esNuevo &&
        (usernameController.text.trim().isEmpty ||
            passwordController.text.trim().isEmpty)) {
      mensaje("Ingrese usuario y contraseña", Colors.orange);
      return false;
    }

    return true;
  }

  Future<void> crearMecanico() async {
    if (!validarFormulario(esNuevo: true)) return;

    setState(() => guardando = true);

    try {
      final response = await http.post(
        Uri.parse("${ApiConfig.baseUrl}/mecanicos/crear_mecanico.php"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "nombres": nombresController.text.trim(),
          "apellidoPaterno": apellidoPaternoController.text.trim(),
          "apellidoMaterno": apellidoMaternoController.text.trim(),
          "documentoIdentidad": documentoController.text.trim(),
          "telefono": telefonoController.text.trim(),
          "correo": correoController.text.trim(),
          "ciudad": ciudadController.text.trim(),
          "username": usernameController.text.trim(),
          "password": passwordController.text.trim(),
          "idEspecialidad": idEspecialidad,
        }),
      );

      final data = jsonDecode(response.body);

      setState(() => guardando = false);

      if (data["success"] == true) {
        Navigator.pop(context);
        limpiarFormulario();
        await cargarTodo();
        mensaje("Mecánico registrado correctamente", Colors.green);
      } else {
        mensaje(data["error"] ?? "No se pudo registrar", Colors.red);
      }
    } catch (e) {
      setState(() => guardando = false);
      mensaje("Error de conexión: $e", Colors.red);
    }
  }

  Future<void> editarMecanico() async {
    if (!validarFormulario(esNuevo: false)) return;

    setState(() => guardando = true);

    try {
      final response = await http.post(
        Uri.parse("${ApiConfig.baseUrl}/mecanicos/editar_mecanico.php"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "idMecanico": idMecanicoEditando,
          "nombres": nombresController.text.trim(),
          "apellidoPaterno": apellidoPaternoController.text.trim(),
          "apellidoMaterno": apellidoMaternoController.text.trim(),
          "documentoIdentidad": documentoController.text.trim(),
          "telefono": telefonoController.text.trim(),
          "correo": correoController.text.trim(),
          "ciudad": ciudadController.text.trim(),
          "idEspecialidad": idEspecialidad,
        }),
      );

      final data = jsonDecode(response.body);

      setState(() => guardando = false);

      if (data["success"] == true) {
        Navigator.pop(context);
        limpiarFormulario();
        await cargarTodo();
        mensaje("Mecánico actualizado correctamente", Colors.green);
      } else {
        mensaje(data["error"] ?? "No se pudo editar", Colors.red);
      }
    } catch (e) {
      setState(() => guardando = false);
      mensaje("Error de conexión: $e", Colors.red);
    }
  }

  Future<void> eliminarMecanico(int idMecanico) async {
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
          content: const Text("¿Está segura que desea eliminar este mecánico?"),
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

    try {
      final response = await http.post(
        Uri.parse("${ApiConfig.baseUrl}/mecanicos/eliminar_mecanico.php"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"idMecanico": idMecanico}),
      );

      final data = jsonDecode(response.body);

      if (data["success"] == true) {
        await cargarTodo();
        mensaje("Mecánico eliminado correctamente", Colors.green);
      } else {
        mensaje(data["error"] ?? "No se pudo eliminar", Colors.red);
      }
    } catch (e) {
      mensaje("Error de conexión: $e", Colors.red);
    }
  }

  void modalFormulario({Map? mecanico}) {
    limpiarFormulario();

    if (mecanico != null) {
      idMecanicoEditando = int.parse(mecanico["idMecanico"].toString());
      nombresController.text = mecanico["nombres"]?.toString() ?? "";
      apellidoPaternoController.text =
          mecanico["apellidoPaterno"]?.toString() ?? "";
      apellidoMaternoController.text =
          mecanico["apellidoMaterno"]?.toString() ?? "";
      documentoController.text =
          mecanico["documentoIdentidad"]?.toString() ?? "";
      telefonoController.text = mecanico["telefono"]?.toString() ?? "";
      correoController.text = mecanico["correo"]?.toString() ?? "";
      ciudadController.text = mecanico["ciudad"]?.toString() ?? "";

      if (mecanico["idEspecialidad"] != null) {
        idEspecialidad = int.tryParse(mecanico["idEspecialidad"].toString());
      }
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
                    mecanico == null ? Icons.person_add : Icons.edit,
                    color: Colors.orange,
                  ),
                  const SizedBox(width: 10),
                  Text(mecanico == null ? "Nuevo Mecánico" : "Editar Mecánico"),
                ],
              ),
              content: SizedBox(
                width: 560,
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          "Datos personales",
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(height: 8),
                      campo(nombresController, "Nombres", Icons.person),
                      campo(apellidoPaternoController, "Apellido paterno",
                          Icons.badge),
                      campo(apellidoMaternoController, "Apellido materno",
                          Icons.badge_outlined),
                      campo(documentoController, "Documento identidad",
                          Icons.credit_card),
                      campo(telefonoController, "Teléfono", Icons.phone),
                      campo(correoController, "Correo", Icons.email),
                      campo(ciudadController, "Ciudad", Icons.location_city),
                      DropdownButtonFormField<int>(
                        value: idEspecialidad,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: "Especialidad",
                          prefixIcon: Icon(Icons.engineering),
                        ),
                        items: especialidades.map<DropdownMenuItem<int>>((e) {
                          return DropdownMenuItem(
                            value: int.parse(e["idEspecialidad"].toString()),
                            child: Text(e["nombre"].toString()),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setStateDialog(() => idEspecialidad = value);
                        },
                      ),
                      if (mecanico == null) ...[
                        const SizedBox(height: 18),
                        const Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            "Datos de acceso",
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                        const SizedBox(height: 8),
                        campo(usernameController, "Usuario",
                            Icons.account_circle),
                        TextField(
                          controller: passwordController,
                          obscureText: true,
                          decoration: const InputDecoration(
                            labelText: "Contraseña",
                            prefixIcon: Icon(Icons.lock),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed:
                      guardando ? null : () => Navigator.pop(contextDialog),
                  child: const Text("Cancelar"),
                ),
                ElevatedButton.icon(
                  onPressed: guardando
                      ? null
                      : mecanico == null
                          ? crearMecanico
                          : editarMecanico,
                  icon: guardando
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.save),
                  label: Text(
                    guardando
                        ? "Guardando..."
                        : mecanico == null
                            ? "Guardar"
                            : "Actualizar",
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget campo(TextEditingController controller, String label, IconData icono) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icono),
      ),
    );
  }

  void modalDetalle(Map m) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.visibility, color: Colors.blue),
            SizedBox(width: 10),
            Text("Detalle del Mecánico"),
          ],
        ),
        content: SizedBox(
          width: 540,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircleAvatar(
                radius: 42,
                backgroundColor: Color(0xffffedd5),
                child: Icon(Icons.engineering, size: 45, color: Colors.orange),
              ),
              const SizedBox(height: 16),
              detalle(
                "Nombre completo",
                "${m["nombres"] ?? ""} ${m["apellidoPaterno"] ?? ""} ${m["apellidoMaterno"] ?? ""}",
              ),
              detalle("Documento", m["documentoIdentidad"]?.toString() ?? ""),
              detalle("Teléfono", m["telefono"]?.toString() ?? ""),
              detalle("Correo", m["correo"]?.toString() ?? "No registrado"),
              detalle("Ciudad", m["ciudad"]?.toString() ?? "No registrada"),
              detalle(
                "Especialidad",
                (m["especialidades"] ?? "Sin especialidad").toString(),
              ),
              detalle("ID Mecánico", m["idMecanico"].toString()),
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
              modalFormulario(mecanico: m);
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

  Widget chipEspecialidad(String texto) {
    final valor = texto.trim().isEmpty ? "Sin especialidad" : texto;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.orange.withOpacity(0.14),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        valor,
        style: const TextStyle(
          color: Colors.orange,
          fontWeight: FontWeight.bold,
        ),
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

  Widget tablaMecanicos() {
    return DataTable(
      columnSpacing: 28,
      columns: const [
        DataColumn(label: Text("Mecánico")),
        DataColumn(label: Text("Documento")),
        DataColumn(label: Text("Teléfono")),
        DataColumn(label: Text("Correo")),
        DataColumn(label: Text("Especialidad")),
        DataColumn(label: Text("Acciones")),
      ],
      rows: mecanicosFiltrados.map((m) {
        return DataRow(
          cells: [
            DataCell(
              SizedBox(
                width: 190,
                child: Text(
                  "${m["nombres"] ?? ""} ${m["apellidoPaterno"] ?? ""}",
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
            DataCell(Text(m["documentoIdentidad"]?.toString() ?? "")),
            DataCell(Text(m["telefono"]?.toString() ?? "")),
            DataCell(
              SizedBox(
                width: 210,
                child: Text(
                  m["correo"]?.toString() ?? "Sin correo",
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            DataCell(
              chipEspecialidad((m["especialidades"] ?? "").toString()),
            ),
            DataCell(
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: "Ver detalle",
                    icon: const Icon(Icons.visibility, color: Colors.blue),
                    onPressed: () => modalDetalle(m),
                  ),
                  IconButton(
                    tooltip: "Editar",
                    icon: const Icon(Icons.edit, color: Colors.orange),
                    onPressed: () => modalFormulario(mecanico: m),
                  ),
                  IconButton(
                    tooltip: "Eliminar",
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () {
                      eliminarMecanico(
                        int.parse(m["idMecanico"].toString()),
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

  int conCorreo() {
    return mecanicos.where((m) {
      return m["correo"] != null && m["correo"].toString().trim().isNotEmpty;
    }).length;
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
                        "Gestión de Mecánicos",
                        style: TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Spacer(),
                      ElevatedButton.icon(
                        onPressed: () => modalFormulario(),
                        icon: const Icon(Icons.add),
                        label: const Text("Nuevo Mecánico"),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      tarjetaResumen(
                        "Mecánicos registrados",
                        mecanicos.length.toString(),
                        Icons.engineering,
                        Colors.blue,
                      ),
                      const SizedBox(width: 14),
                      tarjetaResumen(
                        "Con correo",
                        conCorreo().toString(),
                        Icons.email,
                        Colors.green,
                      ),
                      const SizedBox(width: 14),
                      tarjetaResumen(
                        "Resultado búsqueda",
                        mecanicosFiltrados.length.toString(),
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
                            controller: buscarController,
                            decoration: const InputDecoration(
                              labelText:
                                  "Buscar por nombre, documento, teléfono, correo o especialidad",
                              prefixIcon: Icon(Icons.search),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        ElevatedButton(
                          onPressed: buscarMecanico,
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
                    child: mecanicosFiltrados.isEmpty
                        ? const Padding(
                            padding: EdgeInsets.all(40),
                            child: Center(
                              child: Text("No hay mecánicos registrados"),
                            ),
                          )
                        : SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: tablaMecanicos(),
                          ),
                  ),
                ],
              ),
            ),
    );
  }
}