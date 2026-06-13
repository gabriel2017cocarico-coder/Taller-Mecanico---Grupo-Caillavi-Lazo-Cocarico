// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;
// import '../../config/api_config.dart';

// class ClientesScreen extends StatefulWidget {
//   const ClientesScreen({super.key});

//   @override
//   State<ClientesScreen> createState() => _ClientesScreenState();
// }

// class _ClientesScreenState extends State<ClientesScreen> {
//   List clientes = [];
//   List clientesFiltrados = [];

//   bool loading = true;

//   int? idClienteEditando;

//   final buscarController = TextEditingController();
//   final nombresController = TextEditingController();
//   final apellidoPaternoController = TextEditingController();
//   final apellidoMaternoController = TextEditingController();
//   final ciController = TextEditingController();
//   final telefonoController = TextEditingController();
//   final usernameController = TextEditingController();
//   final passwordController = TextEditingController();

//   @override
//   void initState() {
//     super.initState();
//     cargarClientes();
//   }

//   Future<void> cargarClientes() async {
//     setState(() => loading = true);

//     final response = await http.get(
//       Uri.parse("${ApiConfig.baseUrl}/clientes/listar_clientes.php"),
//     );

//     final data = jsonDecode(response.body);

//     if (data is List) {
//       clientes = data;
//       clientesFiltrados = data;
//     } else {
//       clientes = [];
//       clientesFiltrados = [];
//     }

//     setState(() => loading = false);
//   }

//   void limpiarFormulario() {
//     idClienteEditando = null;
//     nombresController.clear();
//     apellidoPaternoController.clear();
//     apellidoMaternoController.clear();
//     ciController.clear();
//     telefonoController.clear();
//     usernameController.clear();
//     passwordController.clear();
//   }

//   void buscarCliente() {
//     final texto = buscarController.text.toLowerCase();

//     setState(() {
//       clientesFiltrados = clientes.where((c) {
//         return c["nombres"].toString().toLowerCase().contains(texto) ||
//             c["apellidoPaterno"].toString().toLowerCase().contains(texto) ||
//             c["apellidoMaterno"].toString().toLowerCase().contains(texto) ||
//             c["documentoIdentidad"].toString().toLowerCase().contains(texto) ||
//             c["telefono"].toString().toLowerCase().contains(texto) ||
//             c["username"].toString().toLowerCase().contains(texto);
//       }).toList();
//     });
//   }

//   void limpiarBusqueda() {
//     buscarController.clear();
//     setState(() => clientesFiltrados = clientes);
//   }

//   Future<void> guardarCliente() async {
//     if (nombresController.text.trim().isEmpty ||
//         apellidoPaternoController.text.trim().isEmpty ||
//         ciController.text.trim().isEmpty ||
//         telefonoController.text.trim().isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text("Complete los datos obligatorios")),
//       );
//       return;
//     }

//     final esNuevo = idClienteEditando == null;

//     final url = esNuevo
//         ? "${ApiConfig.baseUrl}/clientes/crear_cliente.php"
//         : "${ApiConfig.baseUrl}/clientes/editar_cliente.php";

//     final Map<String, dynamic> body = {
//       "idPersona": idClienteEditando,
//       "nombres": nombresController.text.trim(),
//       "apellidoPaterno": apellidoPaternoController.text.trim(),
//       "apellidoMaterno": apellidoMaternoController.text.trim(),
//       "documentoIdentidad": ciController.text.trim(),
//       "telefono": telefonoController.text.trim(),
//     };

//     if (esNuevo) {
//       body["username"] = usernameController.text.trim();
//       body["password"] = passwordController.text.trim();
//     }

//     final response = await http.post(
//       Uri.parse(url),
//       headers: {"Content-Type": "application/json"},
//       body: jsonEncode(body),
//     );

//     final data = jsonDecode(response.body);

//     if (data["success"] == true) {
//       if (esNuevo) {
//         await http.post(
//           Uri.parse("${ApiConfig.baseUrl}/historial/guardar_historial.php"),
//           headers: {"Content-Type": "application/json"},
//           body: jsonEncode({
//             "accion": "Nuevo Cliente",
//             "descripcion": "Se registró el cliente ${nombresController.text}",
//           }),
//         );
//       }

//       Navigator.pop(context);
//       limpiarFormulario();
//       await cargarClientes();
//     } else {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text(data["error"] ?? "No se pudo guardar")),
//       );
//     }
//   }

//   Future<void> eliminarCliente(int idPersona) async {
//     final confirmar = await showDialog<bool>(
//       context: context,
//       builder: (_) => AlertDialog(
//         title: const Text("Eliminar cliente"),
//         content: const Text("¿Está segura que desea eliminar este cliente?"),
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
//       Uri.parse("${ApiConfig.baseUrl}/clientes/eliminar_cliente.php"),
//       headers: {"Content-Type": "application/json"},
//       body: jsonEncode({"idPersona": idPersona}),
//     );

//     final data = jsonDecode(response.body);

//     if (data["success"] == true) {
//       await cargarClientes();
//     } else {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text(data["error"] ?? "No se pudo eliminar")),
//       );
//     }
//   }

//   void modalCliente({Map? cliente}) {
//     limpiarFormulario();

//     if (cliente != null) {
//       idClienteEditando = int.parse(cliente["idPersona"].toString());
//       nombresController.text = cliente["nombres"]?.toString() ?? "";
//       apellidoPaternoController.text =
//           cliente["apellidoPaterno"]?.toString() ?? "";
//       apellidoMaternoController.text =
//           cliente["apellidoMaterno"]?.toString() ?? "";
//       ciController.text = cliente["documentoIdentidad"]?.toString() ?? "";
//       telefonoController.text = cliente["telefono"]?.toString() ?? "";
//     }

//     showDialog(
//       context: context,
//       builder: (_) => AlertDialog(
//         title: Text(cliente == null ? "Nuevo Cliente" : "Editar Cliente"),
//         content: SizedBox(
//           width: 460,
//           child: SingleChildScrollView(
//             child: Column(
//               children: [
//                 TextField(
//                   controller: nombresController,
//                   decoration: const InputDecoration(labelText: "Nombres"),
//                 ),
//                 TextField(
//                   controller: apellidoPaternoController,
//                   decoration:
//                       const InputDecoration(labelText: "Apellido paterno"),
//                 ),
//                 TextField(
//                   controller: apellidoMaternoController,
//                   decoration:
//                       const InputDecoration(labelText: "Apellido materno"),
//                 ),
//                 TextField(
//                   controller: ciController,
//                   decoration: const InputDecoration(labelText: "CI"),
//                 ),
//                 TextField(
//                   controller: telefonoController,
//                   decoration: const InputDecoration(labelText: "Teléfono"),
//                 ),
//                 if (cliente == null)
//                   TextField(
//                     controller: usernameController,
//                     decoration: const InputDecoration(labelText: "Usuario"),
//                   ),
//                 if (cliente == null)
//                   TextField(
//                     controller: passwordController,
//                     obscureText: true,
//                     decoration: const InputDecoration(labelText: "Contraseña"),
//                   ),
//               ],
//             ),
//           ),
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: const Text("Cancelar"),
//           ),
//           ElevatedButton(
//             onPressed: guardarCliente,
//             child: Text(cliente == null ? "Guardar" : "Actualizar"),
//           ),
//         ],
//       ),
//     );
//   }

//   void modalDetalle(Map cliente) {
//     showDialog(
//       context: context,
//       builder: (_) => AlertDialog(
//         title: const Text("Detalle del Cliente"),
//         content: SizedBox(
//           width: 480,
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               const CircleAvatar(
//                 radius: 38,
//                 backgroundColor: Color(0xffdbeafe),
//                 child: Icon(Icons.person, size: 42, color: Colors.blue),
//               ),
//               const SizedBox(height: 16),
//               detalleItem(
//                 "Nombre completo",
//                 "${cliente["nombres"]} ${cliente["apellidoPaterno"]} ${cliente["apellidoMaterno"] ?? ""}",
//               ),
//               detalleItem(
//                 "CI",
//                 cliente["documentoIdentidad"]?.toString() ?? "No registrado",
//               ),
//               detalleItem(
//                 "Teléfono",
//                 cliente["telefono"]?.toString() ?? "No registrado",
//               ),
//               detalleItem(
//                 "Usuario",
//                 cliente["username"]?.toString() ?? "Sin usuario",
//               ),
//               detalleItem(
//                 "ID Cliente",
//                 cliente["idPersona"].toString(),
//               ),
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

//   Widget detalleItem(String titulo, String valor) {
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 11),
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           SizedBox(
//             width: 130,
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

//   Widget chipUsuario(String username) {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
//       decoration: BoxDecoration(
//         color: Colors.blue.withOpacity(0.12),
//         borderRadius: BorderRadius.circular(8),
//       ),
//       child: Text(
//         username.isEmpty ? "Sin usuario" : username,
//         style: const TextStyle(
//           color: Colors.blue,
//           fontWeight: FontWeight.bold,
//         ),
//       ),
//     );
//   }

//   Widget tarjetaResumen(
//     String titulo,
//     String valor,
//     IconData icono,
//     Color color,
//   ) {
//     return Expanded(
//       child: Container(
//         height: 105,
//         padding: const EdgeInsets.all(16),
//         decoration: BoxDecoration(
//           color: Colors.white,
//           border: Border.all(color: const Color(0xffdbe3ef)),
//           borderRadius: BorderRadius.circular(18),
//         ),
//         child: Row(
//           children: [
//             CircleAvatar(
//               backgroundColor: color.withOpacity(0.15),
//               child: Icon(icono, color: color),
//             ),
//             const SizedBox(width: 12),
//             Expanded(
//               child: Text(
//                 "$titulo\n$valor",
//                 style: const TextStyle(
//                   fontWeight: FontWeight.bold,
//                   height: 1.4,
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget tablaClientes() {
//     return DataTable(
//       columnSpacing: 30,
//       columns: const [
//         DataColumn(label: Text("Cliente")),
//         DataColumn(label: Text("CI")),
//         DataColumn(label: Text("Teléfono")),
//         DataColumn(label: Text("Usuario")),
//         DataColumn(label: Text("Acciones")),
//       ],
//       rows: clientesFiltrados.map((cliente) {
//         return DataRow(
//           cells: [
//             DataCell(
//               SizedBox(
//                 width: 210,
//                 child: Text(
//                   "${cliente["nombres"]} ${cliente["apellidoPaterno"]}",
//                   overflow: TextOverflow.ellipsis,
//                   style: const TextStyle(fontWeight: FontWeight.bold),
//                 ),
//               ),
//             ),
//             DataCell(Text(cliente["documentoIdentidad"]?.toString() ?? "")),
//             DataCell(Text(cliente["telefono"]?.toString() ?? "")),
//             DataCell(chipUsuario(cliente["username"]?.toString() ?? "")),
//             DataCell(
//               Row(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   IconButton(
//                     tooltip: "Ver detalle",
//                     icon: const Icon(Icons.visibility, color: Colors.blue),
//                     onPressed: () => modalDetalle(cliente),
//                   ),
//                   IconButton(
//                     tooltip: "Editar",
//                     icon: const Icon(Icons.edit, color: Colors.orange),
//                     onPressed: () => modalCliente(cliente: cliente),
//                   ),
//                   IconButton(
//                     tooltip: "Eliminar",
//                     icon: const Icon(Icons.delete, color: Colors.red),
//                     onPressed: () {
//                       eliminarCliente(
//                         int.parse(cliente["idPersona"].toString()),
//                       );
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
//               padding: const EdgeInsets.fromLTRB(28, 8, 28, 28),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Row(
//                     children: [
//                       const Text(
//                         "Gestión de Clientes",
//                         style: TextStyle(
//                           fontSize: 30,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//                       const Spacer(),
//                       ElevatedButton.icon(
//                         onPressed: () => modalCliente(),
//                         icon: const Icon(Icons.add),
//                         label: const Text("Nuevo Cliente"),
//                       ),
//                     ],
//                   ),

//                   const SizedBox(height: 18),

//                   Row(
//                     children: [
//                       tarjetaResumen(
//                         "Clientes registrados",
//                         clientes.length.toString(),
//                         Icons.people,
//                         Colors.blue,
//                       ),
//                       const SizedBox(width: 14),
//                       tarjetaResumen(
//                         "Resultado búsqueda",
//                         clientesFiltrados.length.toString(),
//                         Icons.search,
//                         Colors.green,
//                       ),
//                       const SizedBox(width: 14),
//                       tarjetaResumen(
//                         "Gestión",
//                         "Activa",
//                         Icons.check_circle,
//                         Colors.orange,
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
//                               labelText:
//                                   "Buscar por nombre, apellido, CI, teléfono o usuario",
//                               prefixIcon: Icon(Icons.search),
//                             ),
//                           ),
//                         ),
//                         const SizedBox(width: 12),
//                         ElevatedButton(
//                           onPressed: buscarCliente,
//                           child: const Text("Buscar"),
//                         ),
//                         const SizedBox(width: 8),
//                         OutlinedButton(
//                           onPressed: limpiarBusqueda,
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
//                     child: clientesFiltrados.isEmpty
//                         ? const Padding(
//                             padding: EdgeInsets.all(40),
//                             child: Center(
//                               child: Text("No hay clientes registrados"),
//                             ),
//                           )
//                         : SingleChildScrollView(
//                             scrollDirection: Axis.horizontal,
//                             child: tablaClientes(),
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

class ClientesScreen extends StatefulWidget {
  const ClientesScreen({super.key});

  @override
  State<ClientesScreen> createState() => _ClientesScreenState();
}

class _ClientesScreenState extends State<ClientesScreen> {
  List clientes = [];
  List clientesFiltrados = [];

  bool loading = true;
  bool guardando = false;

  int? idClienteEditando;

  final buscarController = TextEditingController();
  final nombresController = TextEditingController();
  final apellidoPaternoController = TextEditingController();
  final apellidoMaternoController = TextEditingController();
  final ciController = TextEditingController();
  final telefonoController = TextEditingController();
  final correoController = TextEditingController();
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();

  @override
  void initState() {
    super.initState();
    cargarClientes();
  }

  Future<void> cargarClientes() async {
    setState(() => loading = true);

    try {
      final response = await http.get(
        Uri.parse("${ApiConfig.baseUrl}/clientes/listar_clientes.php"),
      );

      final data = jsonDecode(response.body);

      if (data is List) {
        clientes = data;
        clientesFiltrados = data;
      } else {
        clientes = [];
        clientesFiltrados = [];
      }
    } catch (e) {
      clientes = [];
      clientesFiltrados = [];
    }

    setState(() => loading = false);
  }

  void limpiarFormulario() {
    idClienteEditando = null;
    nombresController.clear();
    apellidoPaternoController.clear();
    apellidoMaternoController.clear();
    ciController.clear();
    telefonoController.clear();
    correoController.clear();
    usernameController.clear();
    passwordController.clear();
  }

  void buscarCliente() {
    final texto = buscarController.text.toLowerCase();

    setState(() {
      clientesFiltrados = clientes.where((c) {
        return c["nombres"].toString().toLowerCase().contains(texto) ||
            c["apellidoPaterno"].toString().toLowerCase().contains(texto) ||
            c["apellidoMaterno"].toString().toLowerCase().contains(texto) ||
            c["documentoIdentidad"].toString().toLowerCase().contains(texto) ||
            c["telefono"].toString().toLowerCase().contains(texto) ||
            c["correo"].toString().toLowerCase().contains(texto) ||
            c["username"].toString().toLowerCase().contains(texto);
      }).toList();
    });
  }

  void limpiarBusqueda() {
    buscarController.clear();
    setState(() => clientesFiltrados = clientes);
  }

  bool correoValido(String correo) {
    return RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(correo);
  }

  Future<void> guardarCliente() async {
    if (guardando) return;

    if (nombresController.text.trim().isEmpty ||
        apellidoPaternoController.text.trim().isEmpty ||
        ciController.text.trim().isEmpty ||
        telefonoController.text.trim().isEmpty ||
        correoController.text.trim().isEmpty) {
      mostrarMensaje("Complete los datos obligatorios", Colors.orange);
      return;
    }

    if (!correoValido(correoController.text.trim())) {
      mostrarMensaje("Ingrese un correo válido", Colors.orange);
      return;
    }

    final esNuevo = idClienteEditando == null;

    if (esNuevo &&
        (usernameController.text.trim().isEmpty ||
            passwordController.text.trim().isEmpty)) {
      mostrarMensaje("Ingrese usuario y contraseña", Colors.orange);
      return;
    }

    final url = esNuevo
        ? "${ApiConfig.baseUrl}/clientes/crear_cliente.php"
        : "${ApiConfig.baseUrl}/clientes/editar_cliente.php";

    final Map<String, dynamic> body = {
      "idPersona": idClienteEditando,
      "nombres": nombresController.text.trim(),
      "apellidoPaterno": apellidoPaternoController.text.trim(),
      "apellidoMaterno": apellidoMaternoController.text.trim(),
      "documentoIdentidad": ciController.text.trim(),
      "telefono": telefonoController.text.trim(),
      "correo": correoController.text.trim(),
    };

    if (esNuevo) {
      body["username"] = usernameController.text.trim();
      body["password"] = passwordController.text.trim();
    }

    setState(() => guardando = true);

    try {
      final response = await http.post(
        Uri.parse(url),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(body),
      );

      final data = jsonDecode(response.body);

      setState(() => guardando = false);

      if (data["success"] == true) {
        Navigator.pop(context);
        limpiarFormulario();
        await cargarClientes();

        mostrarMensaje(
          esNuevo
              ? "Cliente registrado correctamente"
              : "Cliente actualizado correctamente",
          Colors.green,
        );
      } else {
        mostrarMensaje(
          data["error"] ?? data["message"] ?? "No se pudo guardar",
          Colors.red,
        );
      }
    } catch (e) {
      setState(() => guardando = false);
      mostrarMensaje("Error de conexión: $e", Colors.red);
    }
  }

  Future<void> eliminarCliente(int idPersona) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.warning, color: Colors.red),
            SizedBox(width: 10),
            Text("Eliminar cliente"),
          ],
        ),
        content: const Text("¿Está segura que desea eliminar este cliente?"),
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

    try {
      final response = await http.post(
        Uri.parse("${ApiConfig.baseUrl}/clientes/eliminar_cliente.php"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"idPersona": idPersona}),
      );

      final data = jsonDecode(response.body);

      if (data["success"] == true) {
        await cargarClientes();
        mostrarMensaje("Cliente eliminado correctamente", Colors.green);
      } else {
        mostrarMensaje(
          data["error"] ?? "No se pudo eliminar",
          Colors.red,
        );
      }
    } catch (e) {
      mostrarMensaje("Error de conexión: $e", Colors.red);
    }
  }

  void mostrarMensaje(String texto, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(texto),
        backgroundColor: color,
      ),
    );
  }

  void modalCliente({Map? cliente}) {
    limpiarFormulario();

    if (cliente != null) {
      idClienteEditando = int.parse(cliente["idPersona"].toString());
      nombresController.text = cliente["nombres"]?.toString() ?? "";
      apellidoPaternoController.text =
          cliente["apellidoPaterno"]?.toString() ?? "";
      apellidoMaternoController.text =
          cliente["apellidoMaterno"]?.toString() ?? "";
      ciController.text = cliente["documentoIdentidad"]?.toString() ?? "";
      telefonoController.text = cliente["telefono"]?.toString() ?? "";
      correoController.text = cliente["correo"]?.toString() ?? "";
    }

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Row(
          children: [
            Icon(
              cliente == null ? Icons.person_add : Icons.edit,
              color: Colors.orange,
            ),
            const SizedBox(width: 10),
            Text(cliente == null ? "Nuevo Cliente" : "Editar Cliente"),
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
                TextField(
                  controller: nombresController,
                  decoration: const InputDecoration(
                    labelText: "Nombres",
                    prefixIcon: Icon(Icons.person),
                  ),
                ),
                TextField(
                  controller: apellidoPaternoController,
                  decoration: const InputDecoration(
                    labelText: "Apellido paterno",
                    prefixIcon: Icon(Icons.badge),
                  ),
                ),
                TextField(
                  controller: apellidoMaternoController,
                  decoration: const InputDecoration(
                    labelText: "Apellido materno",
                    prefixIcon: Icon(Icons.badge_outlined),
                  ),
                ),
                TextField(
                  controller: ciController,
                  decoration: const InputDecoration(
                    labelText: "CI",
                    prefixIcon: Icon(Icons.credit_card),
                  ),
                ),
                TextField(
                  controller: telefonoController,
                  decoration: const InputDecoration(
                    labelText: "Teléfono",
                    prefixIcon: Icon(Icons.phone),
                  ),
                ),
                TextField(
                  controller: correoController,
                  decoration: const InputDecoration(
                    labelText: "Correo electrónico",
                    prefixIcon: Icon(Icons.email),
                    helperText:
                        "Este correo servirá para recuperar la contraseña.",
                  ),
                ),
                if (cliente == null) ...[
                  const SizedBox(height: 18),
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      "Datos de acceso",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: usernameController,
                    decoration: const InputDecoration(
                      labelText: "Usuario",
                      prefixIcon: Icon(Icons.account_circle),
                    ),
                  ),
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
            onPressed: guardando ? null : () => Navigator.pop(context),
            child: const Text("Cancelar"),
          ),
          ElevatedButton.icon(
            onPressed: guardando ? null : guardarCliente,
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
                  : cliente == null
                      ? "Guardar"
                      : "Actualizar",
            ),
          ),
        ],
      ),
    );
  }

  void modalDetalle(Map cliente) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.visibility, color: Colors.blue),
            SizedBox(width: 10),
            Text("Detalle del Cliente"),
          ],
        ),
        content: SizedBox(
          width: 520,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircleAvatar(
                radius: 38,
                backgroundColor: Color(0xffdbeafe),
                child: Icon(Icons.person, size: 42, color: Colors.blue),
              ),
              const SizedBox(height: 16),
              detalleItem(
                "Nombre completo",
                "${cliente["nombres"]} ${cliente["apellidoPaterno"]} ${cliente["apellidoMaterno"] ?? ""}",
              ),
              detalleItem(
                "CI",
                cliente["documentoIdentidad"]?.toString() ?? "No registrado",
              ),
              detalleItem(
                "Teléfono",
                cliente["telefono"]?.toString() ?? "No registrado",
              ),
              detalleItem(
                "Correo",
                cliente["correo"]?.toString().isEmpty == true
                    ? "No registrado"
                    : cliente["correo"]?.toString() ?? "No registrado",
              ),
              detalleItem(
                "Usuario",
                cliente["username"]?.toString() ?? "Sin usuario",
              ),
              detalleItem(
                "ID Cliente",
                cliente["idPersona"].toString(),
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
      padding: const EdgeInsets.only(bottom: 11),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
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

  Widget chipUsuario(String username) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.blue.withOpacity(0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        username.isEmpty ? "Sin usuario" : username,
        style: const TextStyle(
          color: Colors.blue,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget chipCorreo(String correo) {
    final registrado = correo.trim().isNotEmpty;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: registrado
            ? Colors.green.withOpacity(0.12)
            : Colors.orange.withOpacity(0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        registrado ? correo : "Sin correo",
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: registrado ? Colors.green : Colors.orange,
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

  Widget tablaClientes() {
    return DataTable(
      columnSpacing: 28,
      columns: const [
        DataColumn(label: Text("Cliente")),
        DataColumn(label: Text("CI")),
        DataColumn(label: Text("Teléfono")),
        DataColumn(label: Text("Correo")),
        DataColumn(label: Text("Usuario")),
        DataColumn(label: Text("Acciones")),
      ],
      rows: clientesFiltrados.map((cliente) {
        return DataRow(
          cells: [
            DataCell(
              SizedBox(
                width: 190,
                child: Text(
                  "${cliente["nombres"]} ${cliente["apellidoPaterno"]}",
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
            DataCell(Text(cliente["documentoIdentidad"]?.toString() ?? "")),
            DataCell(Text(cliente["telefono"]?.toString() ?? "")),
            DataCell(
              SizedBox(
                width: 210,
                child: chipCorreo(cliente["correo"]?.toString() ?? ""),
              ),
            ),
            DataCell(chipUsuario(cliente["username"]?.toString() ?? "")),
            DataCell(
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: "Ver detalle",
                    icon: const Icon(Icons.visibility, color: Colors.blue),
                    onPressed: () => modalDetalle(cliente),
                  ),
                  IconButton(
                    tooltip: "Editar",
                    icon: const Icon(Icons.edit, color: Colors.orange),
                    onPressed: () => modalCliente(cliente: cliente),
                  ),
                  IconButton(
                    tooltip: "Eliminar",
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () {
                      eliminarCliente(
                        int.parse(cliente["idPersona"].toString()),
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

  int clientesConCorreo() {
    return clientes.where((c) {
      return c["correo"] != null && c["correo"].toString().trim().isNotEmpty;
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
                        "Gestión de Clientes",
                        style: TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Spacer(),
                      ElevatedButton.icon(
                        onPressed: () => modalCliente(),
                        icon: const Icon(Icons.add),
                        label: const Text("Nuevo Cliente"),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      tarjetaResumen(
                        "Clientes registrados",
                        clientes.length.toString(),
                        Icons.people,
                        Colors.blue,
                      ),
                      const SizedBox(width: 14),
                      tarjetaResumen(
                        "Con correo",
                        clientesConCorreo().toString(),
                        Icons.email,
                        Colors.green,
                      ),
                      const SizedBox(width: 14),
                      tarjetaResumen(
                        "Resultado búsqueda",
                        clientesFiltrados.length.toString(),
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
                                  "Buscar por nombre, apellido, CI, teléfono, correo o usuario",
                              prefixIcon: Icon(Icons.search),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        ElevatedButton(
                          onPressed: buscarCliente,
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
                    child: clientesFiltrados.isEmpty
                        ? const Padding(
                            padding: EdgeInsets.all(40),
                            child: Center(
                              child: Text("No hay clientes registrados"),
                            ),
                          )
                        : SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: tablaClientes(),
                          ),
                  ),
                ],
              ),
            ),
    );
  }
}