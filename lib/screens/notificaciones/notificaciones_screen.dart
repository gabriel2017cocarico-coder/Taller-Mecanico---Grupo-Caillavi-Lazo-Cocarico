// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;
// import '../../config/api_config.dart';

// class NotificacionesScreen extends StatefulWidget {
//   const NotificacionesScreen({super.key});

//   @override
//   State<NotificacionesScreen> createState() => _NotificacionesScreenState();
// }

// class _NotificacionesScreenState extends State<NotificacionesScreen> {
//   List notificaciones = [];
//   List filtradas = [];
//   bool loading = true;

//   final buscarController = TextEditingController();

//   @override
//   void initState() {
//     super.initState();
//     cargarNotificaciones();
//   }

//   Future<void> cargarNotificaciones() async {
//     setState(() => loading = true);

//     final response = await http.get(
//       Uri.parse("${ApiConfig.baseUrl}/notificaciones/listar_notificaciones.php"),
//     );

//     final data = jsonDecode(response.body);

//     if (data is List) {
//       notificaciones = data;
//       filtradas = data;
//     }

//     setState(() => loading = false);
//   }

//   void buscar() {
//     final texto = buscarController.text.toLowerCase();

//     setState(() {
//       filtradas = notificaciones.where((n) {
//         return n["titulo"].toString().toLowerCase().contains(texto) ||
//             n["mensaje"].toString().toLowerCase().contains(texto) ||
//             n["tipo"].toString().toLowerCase().contains(texto);
//       }).toList();
//     });
//   }

//   void limpiar() {
//     buscarController.clear();
//     setState(() => filtradas = notificaciones);
//   }

//   Future<void> marcarLeido(int idNotificacion) async {
//     final response = await http.post(
//       Uri.parse("${ApiConfig.baseUrl}/notificaciones/marcar_leido.php"),
//       headers: {"Content-Type": "application/json"},
//       body: jsonEncode({"idNotificacion": idNotificacion}),
//     );

//     final data = jsonDecode(response.body);

//     if (data["success"] == true) {
//       await cargarNotificaciones();
//     }
//   }

//   Widget chipLeido(String leido) {
//     final esLeido = leido == "1";

//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
//       decoration: BoxDecoration(
//         color: esLeido ? Colors.green.withOpacity(0.15) : Colors.orange.withOpacity(0.15),
//         borderRadius: BorderRadius.circular(8),
//       ),
//       child: Text(
//         esLeido ? "Leído" : "Pendiente",
//         style: TextStyle(
//           color: esLeido ? Colors.green : Colors.orange,
//           fontWeight: FontWeight.bold,
//         ),
//       ),
//     );
//   }

//   Widget tabla() {
//     return DataTable(
//       columnSpacing: 35,
//       columns: const [
//         DataColumn(label: Text("Fecha")),
//         DataColumn(label: Text("Tipo")),
//         DataColumn(label: Text("Título")),
//         DataColumn(label: Text("Mensaje")),
//         DataColumn(label: Text("Estado")),
//         DataColumn(label: Text("Acciones")),
//       ],
//       rows: filtradas.map((n) {
//         return DataRow(
//           cells: [
//             DataCell(Text(n["fecha"].toString())),
//             DataCell(Text(n["tipo"].toString())),
//             DataCell(Text(n["titulo"].toString())),
//             DataCell(
//               SizedBox(
//                 width: 350,
//                 child: Text(
//                   n["mensaje"].toString(),
//                   overflow: TextOverflow.ellipsis,
//                 ),
//               ),
//             ),
//             DataCell(chipLeido(n["leido"].toString())),
//             DataCell(
//               IconButton(
//                 tooltip: "Marcar leído",
//                 icon: const Icon(Icons.check_circle, color: Colors.green),
//                 onPressed: () {
//                   marcarLeido(
//                     int.parse(n["idNotificacion"].toString()),
//                   );
//                 },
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

//                   const Text(
//                     "Centro de Notificaciones",
//                     style: TextStyle(
//                       fontSize: 28,
//                       fontWeight: FontWeight.bold,
//                     ),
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
//                               labelText: "Buscar notificación",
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
//                             child: Center(
//                               child: Text("No hay notificaciones registradas"),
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

class NotificacionesScreen extends StatefulWidget {
  const NotificacionesScreen({super.key});

  @override
  State<NotificacionesScreen> createState() => _NotificacionesScreenState();
}

class _NotificacionesScreenState extends State<NotificacionesScreen> {
  List notificaciones = [];
  List filtradas = [];
  List destinatarios = [];

  bool loading = true;
  bool enviando = false;

  int? idPersonaDestino;

  final buscarController = TextEditingController();
  final mensajeController = TextEditingController();

  @override
  void initState() {
    super.initState();
    cargarTodo();
  }

  Future<void> cargarTodo() async {
    setState(() => loading = true);
    await cargarNotificaciones();
    await cargarDestinatarios();
    setState(() => loading = false);
  }

  Future<void> cargarNotificaciones() async {
    try {
      final response = await http.get(
        Uri.parse("${ApiConfig.baseUrl}/notificaciones/listar_notificaciones.php"),
      );

      final data = jsonDecode(response.body);

      if (data is List) {
        notificaciones = data;
        filtradas = data;
      } else {
        notificaciones = [];
        filtradas = [];
      }
    } catch (e) {
      notificaciones = [];
      filtradas = [];
    }
  }

  Future<void> cargarDestinatarios() async {
    try {
      final response = await http.get(
        Uri.parse("${ApiConfig.baseUrl}/notificaciones/listar_destinatarios.php"),
      );

      final data = jsonDecode(response.body);

      if (data is List) {
        destinatarios = data;
      } else {
        destinatarios = [];
      }
    } catch (e) {
      destinatarios = [];
    }
  }

  void buscar() {
    final texto = buscarController.text.toLowerCase();

    setState(() {
      filtradas = notificaciones.where((n) {
        return n["mensaje"].toString().toLowerCase().contains(texto) ||
            n["fechaEnvio"].toString().toLowerCase().contains(texto) ||
            n["nombres"].toString().toLowerCase().contains(texto) ||
            n["apellidoPaterno"].toString().toLowerCase().contains(texto);
      }).toList();
    });
  }

  void limpiar() {
    buscarController.clear();
    setState(() => filtradas = notificaciones);
  }

  int noLeidas() {
    return notificaciones.where((n) {
      return n["leido"].toString() == "0" || n["leido"].toString() == "false";
    }).length;
  }

  Future<void> enviarNotificacion() async {
    if (enviando) return;

    if (idPersonaDestino == null || mensajeController.text.trim().isEmpty) {
      mostrarMensaje("Seleccione destinatario e ingrese mensaje", Colors.orange);
      return;
    }

    setState(() => enviando = true);

    try {
      final response = await http.post(
        Uri.parse("${ApiConfig.baseUrl}/notificaciones/crear_notificacion.php"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "idPersona": idPersonaDestino,
          "mensaje": mensajeController.text.trim(),
          "usuario": "admin",
        }),
      );

      final data = jsonDecode(response.body);

      setState(() => enviando = false);

      if (data["success"] == true) {
        Navigator.pop(context);
        idPersonaDestino = null;
        mensajeController.clear();
        await cargarTodo();

        mostrarMensaje("Notificación enviada correctamente", Colors.green);

        showDialog(
          context: context,
          builder: (_) => AlertDialog(
            title: const Row(
              children: [
                Icon(Icons.check_circle, color: Colors.green),
                SizedBox(width: 10),
                Text("Notificación enviada"),
              ],
            ),
            content: const Text(
              "La notificación fue registrada y enviada al destinatario seleccionado.",
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Aceptar"),
              ),
            ],
          ),
        );
      } else {
        mostrarMensaje(
          data["error"] ?? "No se pudo enviar",
          Colors.red,
        );
      }
    } catch (e) {
      setState(() => enviando = false);
      mostrarMensaje("Error de conexión: $e", Colors.red);
    }
  }

  Future<void> marcarLeida(int idNotificacion) async {
    await http.post(
      Uri.parse("${ApiConfig.baseUrl}/notificaciones/marcar_leida.php"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "idNotificacion": idNotificacion,
      }),
    );

    await cargarTodo();
  }

  void mostrarMensaje(String texto, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(texto),
        backgroundColor: color,
      ),
    );
  }

  void modalNuevaNotificacion() {
    idPersonaDestino = null;
    mensajeController.clear();

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (contextDialog, setStateDialog) {
          return AlertDialog(
            title: const Row(
              children: [
                Icon(Icons.notifications_active, color: Colors.orange),
                SizedBox(width: 10),
                Text("Enviar Notificación"),
              ],
            ),
            content: SizedBox(
              width: 560,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<int>(
                    value: idPersonaDestino,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: "Destinatario",
                      prefixIcon: Icon(Icons.person),
                    ),
                    items: destinatarios.map<DropdownMenuItem<int>>((p) {
                      return DropdownMenuItem(
                        value: int.parse(p["idPersona"].toString()),
                        child: Text(
                          "${p["nombres"]} ${p["apellidoPaterno"]} - ${p["roles"] ?? "Sin rol"}",
                          overflow: TextOverflow.ellipsis,
                        ),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setStateDialog(() => idPersonaDestino = value);
                    },
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: mensajeController,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      labelText: "Mensaje",
                      prefixIcon: Icon(Icons.message),
                      alignLabelWithHint: true,
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: enviando ? null : () => Navigator.pop(context),
                child: const Text("Cancelar"),
              ),
              ElevatedButton.icon(
                onPressed: enviando ? null : enviarNotificacion,
                icon: enviando
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.send),
                label: Text(enviando ? "Enviando..." : "Enviar"),
              ),
            ],
          );
        },
      ),
    );
  }

  void modalDetalle(Map n) {
    final leido = n["leido"].toString() == "1" ||
        n["leido"].toString() == "true";

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.notifications, color: Colors.blue),
            SizedBox(width: 10),
            Text("Detalle de Notificación"),
          ],
        ),
        content: SizedBox(
          width: 520,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              detalle("Destinatario",
                  "${n["nombres"]} ${n["apellidoPaterno"]}"),
              detalle("Fecha", n["fechaEnvio"]?.toString() ?? ""),
              detalle("Estado", leido ? "Leída" : "No leída"),
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xfff8fafc),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xffe2e8f0)),
                ),
                child: Text(n["mensaje"]?.toString() ?? ""),
              ),
            ],
          ),
        ),
        actions: [
          if (!leido)
            ElevatedButton(
              onPressed: () async {
                Navigator.pop(context);
                await marcarLeida(
                  int.parse(n["idNotificacion"].toString()),
                );
              },
              child: const Text("Marcar como leída"),
            ),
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
          Expanded(child: Text(valor)),
        ],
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

  Widget chipEstado(bool leido) {
    final color = leido ? Colors.green : Colors.orange;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: color.withOpacity(0.14),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        leido ? "Leída" : "Nueva",
        style: TextStyle(color: color, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget tabla() {
    return DataTable(
      columnSpacing: 28,
      columns: const [
        DataColumn(label: Text("Fecha")),
        DataColumn(label: Text("Destinatario")),
        DataColumn(label: Text("Mensaje")),
        DataColumn(label: Text("Estado")),
        DataColumn(label: Text("Acción")),
      ],
      rows: filtradas.map((n) {
        final leido = n["leido"].toString() == "1" ||
            n["leido"].toString() == "true";

        return DataRow(
          cells: [
            DataCell(Text(n["fechaEnvio"]?.toString() ?? "")),
            DataCell(
              SizedBox(
                width: 180,
                child: Text(
                  "${n["nombres"]} ${n["apellidoPaterno"]}",
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            DataCell(
              SizedBox(
                width: 450,
                child: Text(
                  n["mensaje"]?.toString() ?? "",
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: leido ? FontWeight.normal : FontWeight.bold,
                  ),
                ),
              ),
            ),
            DataCell(chipEstado(leido)),
            DataCell(
              IconButton(
                icon: const Icon(Icons.visibility, color: Colors.blue),
                onPressed: () => modalDetalle(n),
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
                        "Centro de Notificaciones",
                        style: TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Spacer(),
                      ElevatedButton.icon(
                        onPressed: modalNuevaNotificacion,
                        icon: const Icon(Icons.send),
                        label: const Text("Enviar Notificación"),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      tarjeta(
                        "Notificaciones",
                        notificaciones.length.toString(),
                        Icons.notifications,
                        Colors.blue,
                      ),
                      const SizedBox(width: 14),
                      tarjeta(
                        "No leídas",
                        noLeidas().toString(),
                        Icons.notifications_active,
                        Colors.orange,
                      ),
                      const SizedBox(width: 14),
                      tarjeta(
                        "Destinatarios",
                        destinatarios.length.toString(),
                        Icons.people,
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
                                  "Buscar por mensaje, fecha o destinatario",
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
                    child: filtradas.isEmpty
                        ? const Padding(
                            padding: EdgeInsets.all(40),
                            child: Center(
                              child: Text("No hay notificaciones registradas"),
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